# Share of US workers who feel worried, and who feel hopeful, about future AI use at work, from the Wave 157 file of the
# American Trends Panel. Written for the census project from the published questionnaire and topline. No code of the survey
# house was found.
#
#   Rscript code/share.R <W157 .zip or .sav> <output folder> [weight=NAME] [jobnum=NAME]
#
# Writes <output folder>/table.tsv (each computed share beside the printed one) and <output folder>/checks.txt.
# Needs the R package haven. Base for the main numbers: every worker with one job or a primary job, including those never
# asked AIWRKFEEL because they had heard nothing of AI in the workplace, and those with no answer (topline, page 5).

suppressPackageStartupMessages(library(haven))
WAVE <- "W157"
arg  <- commandArgs(trailingOnly = TRUE)
opt  <- grep("^(weight|jobnum)=", arg, value = TRUE)
arg  <- setdiff(arg, opt)
if (length(arg) != 2) stop("usage: Rscript code/share.R <zip or sav> <output folder> [weight=NAME] [jobnum=NAME]")
get_opt <- function(k) { v <- sub("^[a-z]+=", "", grep(paste0("^", k, "="), opt, value = TRUE)); if (length(v)) v[1] else NULL }
input <- normalizePath(arg[1], mustWork = TRUE)
outdir <- arg[2]
dir.create(outdir, showWarnings = FALSE, recursive = TRUE)

# 1. The data file. A zip is opened in a new empty folder and must hold exactly one .sav file.
sav <- input
if (grepl("\\.zip$", input, ignore.case = TRUE)) {
  box <- tempfile("w157_"); dir.create(box)
  inside <- unzip(input, list = TRUE)$Name
  one <- grep("\\.sav$", inside, value = TRUE, ignore.case = TRUE)
  one <- one[!grepl("^__MACOSX|/\\._", one)]
  if (length(one) != 1) stop("the zip holds ", length(one), " .sav files: ", paste(inside, collapse = "; "))
  sav <- unzip(input, files = one, exdir = box, junkpaths = TRUE)
}
# user_na = TRUE keeps the "no answer" code. Without it a code declared missing in SPSS looks like "not asked".
d <- read_sav(sav, user_na = TRUE)

# 2. The columns. A name is the questionnaire's name, alone or with the wave's suffix. No guess: one match or stop.
# A column that only the side checks need may be absent: the check is then skipped and named in checks.txt.
find_col <- function(base, given = NULL, side = FALSE) {
  if (!is.null(given)) { if (!given %in% names(d)) stop("no column ", given); return(given) }
  hit <- grep(paste0("^(", base, ")(_", WAVE, ")?$"), names(d), value = TRUE, ignore.case = TRUE)
  if (length(hit) == 0 && side) return(NA)
  if (length(hit) != 1) {
    near <- grep("AIWRK|JOBNUM|WEIGHT|WGT", names(d), value = TRUE, ignore.case = TRUE)
    stop("column ", base, ": ", length(hit), " matches. Columns with a similar name: ", paste(near, collapse = ", "))
  }
  hit
}
col <- c(weight = find_col("WEIGHT", get_opt("weight")), jobnum = find_col("JOBNUM", get_opt("jobnum")), heard = find_col("AIWRKHEARD"),
         hopeful = find_col("AIWRKFEEL_?a"), worried = find_col("AIWRKFEEL_?c"),
         excited = find_col("AIWRKFEEL_?b", side = TRUE), overwhelmed = find_col("AIWRKFEEL_?d", side = TRUE),
         done = find_col("AIWRKDONE1", side = TRUE), oppo = find_col("AIWRKOPPO", side = TRUE))
plain <- function(x) { attr(x, "na_values") <- NULL; attr(x, "na_range") <- NULL; as.numeric(unclass(x)) }
v <- lapply(setNames(names(col), names(col)), function(k) if (is.na(col[[k]])) NULL else plain(d[[col[[k]]]]))
feelings <- c("hopeful", "excited", "worried", "overwhelmed")

# 3. The codes must mean what the questionnaire says, and an item's own label must not name another feeling.
label_of <- function(k, code) { l <- attr(d[[col[[k]]]], "labels"); if (is.null(l)) NA else names(l)[match(code, l)] }
need <- list(c("jobnum", 1, "^one"), c("jobnum", 2, "\\bbut\\b"), c("jobnum", 3, "\\bnot\\b"),
             c("heard", 1, "a lot"), c("heard", 2, "a little"), c("heard", 3, "nothing"),
             c("done", 1, "^all"), c("done", 3, "^some"), c("oppo", 1, "more"), c("oppo", 2, "fewer"))
for (f in feelings) need <- c(need, list(c(f, 1, "^yes"), c(f, 2, "^no")))
for (n in need) {
  if (is.na(col[[n[1]]])) next
  got <- label_of(n[1], as.numeric(n[2]))
  if (is.na(got) || !grepl(n[3], got, ignore.case = TRUE)) stop("code ", n[2], " of ", col[[n[1]]], " is labelled '", got, "'")
}
item_label <- sapply(feelings, function(f) { l <- if (is.na(col[[f]])) NULL else attr(d[[col[[f]]]], "label"); if (is.null(l)) "" else l })
for (f in feelings) {
  named <- feelings[sapply(feelings, grepl, x = item_label[[f]], ignore.case = TRUE)]
  if (length(named) && !f %in% named) stop(col[[f]], " should be '", f, "' but its label reads '", item_label[[f]], "'")
}

# 4. The base: one job, or several with one considered primary. The file may hold every employed respondent.
base <- v$jobnum %in% 1:2
if (anyNA(v$weight[base]) || any(v$weight[base] < 0)) stop("the weight has missing or negative values")
heard <- v$heard %in% 1:2

# 5. Routing: AIWRKFEEL answered by those who had heard a lot or a little, and by no one else.
for (f in c("hopeful", "worried")) {
  bad <- c(sum(base & !is.na(v[[f]]) & !heard), sum(base & is.na(v[[f]]) & heard))
  if (any(bad > 0)) stop(col[[f]], " is not routed as the questionnaire says: ", bad[1], " answers from people not asked, ", bad[2], " blanks among people asked")
}

# 6. The shares, in the topline's rows. Codes 98 and 99 and any other code are "no answer".
rows <- function(q, names_of) ifelse(v$heard %in% 3, "not heard", ifelse(!heard, "no answer to AIWRKHEARD",
        ifelse(q %in% seq_along(names_of), names_of[q], "no answer")))
rows_of <- function(q, names_of) { r <- names_of[ifelse(q %in% seq_along(names_of), q, NA)]; ifelse(is.na(r), "no answer", r) }
out <- NULL
add <- function(item, r, b, printed, n_printed) {
  for (k in names(printed)) {
    in_row <- r %in% strsplit(k, " + ", fixed = TRUE)[[1]]
    share <- 100 * sum(v$weight[b & in_row]) / sum(v$weight[b])
    p <- printed[[k]]
    ok <- if (p == "*") share < 0.5 else floor(share + 0.5 + 1e-9) == as.numeric(p)
    out <<- rbind(out, data.frame(item = item, row = k, n = sum(b), n_printed = n_printed, computed = share,
      unweighted = 100 * mean(in_row[b]), printed = p, share_agrees = ok, n_agrees = sum(b) == n_printed))
  }
}
yn <- c("yes", "no")
all_printed <- list(worried = c("52", "31"), hopeful = c("36", "47"), excited = c("29", "53"), overwhelmed = c("33", "50"))
heard_printed <- list(worried = c("62", "37"), hopeful = c("43", "56"), excited = c("36", "64"), overwhelmed = c("40", "60"))
for (f in names(all_printed)) if (!is.null(v[[f]]))
  add(paste0(f, ", all workers"), rows(v[[f]], yn), base, c(yes = all_printed[[f]][1], no = all_printed[[f]][2], "no answer" = "*",
      "not heard" = "17", "no answer to AIWRKHEARD" = "*"), 5273)
for (f in names(heard_printed)) if (!is.null(v[[f]]))
  add(paste0(f, ", those who had heard"), rows(v[[f]], yn), base & heard, c(yes = heard_printed[[f]][1], no = heard_printed[[f]][2], "no answer" = "*"), 4538)
add("JOBNUM", rows_of(v$jobnum, c("one", "one is primary")), base, c(one = "83", "one is primary" = "17"), 5273)
add("AIWRKHEARD", rows_of(v$heard, c("a lot", "a little", "nothing at all")), base, c("a lot" = "26", "a little" = "57", "nothing at all" = "17", "no answer" = "*"), 5273)
if (!is.null(v$done)) add("AIWRKDONE1, all workers", rows(v$done, c("all", "most", "some", "not much", "none", "not sure")), base,
  c(all = "1", most = "1", some = "14", "not much" = "24", none = "40", "not sure" = "3", "no answer" = "*", "all + most + some" = "16"), 5273)
if (!is.null(v$oppo)) add("AIWRKOPPO, all workers", rows(v$oppo, c("more", "fewer", "no difference", "not sure")), base,
  c(more = "6", fewer = "32", "no difference" = "31", "not sure" = "13", "no answer" = "*"), 5273)
write.table(out, file.path(outdir, "table.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

# 7. The verdict on the two main numbers, by the plan's rule: both at the printed rounding, on the printed base.
m <- out[match(c("worried, all workers", "hopeful, all workers"), out$item), ]
band <- all(abs(m$computed / as.numeric(m$printed) - 1) <= 0.04)
verdict <- if (all(m$share_agrees) && all(m$n_agrees)) "MATCH" else if (band) "INSIDE 4 PERCENT, BUT A ROUNDED SHARE OR THE BASE DIFFERS: ASK" else "MISS"
bases <- unique(out[c("item", "n_agrees")])
made_up <- grepl("MADE-UP", basename(input))
other_w <- setdiff(grep("WEIGHT|WGT", names(d), value = TRUE, ignore.case = TRUE), col[["weight"]])
writeLines(c(if (made_up) "MADE UP, FOR EXECUTION ONLY",
  paste("input:", basename(input)), paste("columns:", paste(names(col), col, sep = "=", collapse = ", ")),
  if (anyNA(col)) paste("side checks skipped, column absent:", paste(names(col)[is.na(col)], collapse = ", ")),
  # the question's own text is not written out: it belongs to the survey house
  paste("feelings whose column label names them:", paste(names(item_label)[mapply(grepl, names(item_label), item_label, ignore.case = TRUE)], collapse = ", ")),
  paste("other columns that look like a weight:", if (length(other_w)) paste(other_w, collapse = ", ") else "none"),
  sprintf("rows in the file: %d; left out, no single primary job or no answer on it: %d", nrow(d), sum(!base)),
  sprintf("main number, worried: %.2f percent of workers (n = %d); printed 52 (n = 5273)", m$computed[1], m$n[1]),
  sprintf("main number, hopeful: %.2f percent of workers (n = %d); printed 36 (n = 5273)", m$computed[2], m$n[2]),
  paste("verdict:", verdict),
  sprintf("all printed shares: %d of %d agree at the printed rounding", sum(out$share_agrees), nrow(out)),
  sprintf("printed bases: %d of %d agree", sum(bases$n_agrees), nrow(bases))),
  file.path(outdir, "checks.txt"))
cat("verdict:", verdict, "\n")
