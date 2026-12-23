# Test of code/share.R on made-up files. MADE UP, FOR EXECUTION ONLY.
# Run from the top folder: Rscript test/run_test.R. Writes only passed or failed to test/RESULT.txt.
suppressPackageStartupMessages(library(haven))
tmp <- tempfile("test_"); dir.create(tmp)
res <- character()
say <- function(name, ok) res <<- c(res, paste0(if (isTRUE(ok)) "passed" else "failed", "  ", name))

# A file with planted weighted shares of all workers. Each cell has its number of people, and its weights add up to the
# planted share. Weights vary inside a cell, and the counts do not follow the shares, so an unweighted share is wrong.
cell <- function(n, share, H, A, C, J = 1, O = 2, D = 3) { w <- rep(c(0.5, 1, 1.5), length.out = n); data.frame(H, A, C, J, O, D, W = w / sum(w) * share) }
make <- function(wor, hop, suffix = "_W157") {
  # worried only, hopeful only, neither, no answer, not heard, no answer to AIWRKHEARD
  x <- rbind(cell(900, wor * 0.7, 1, 2, 1), cell(600, wor * 0.3, 2, 2, 1, J = 2), cell(2500, hop, 2, 1, 2, O = 1, D = 5),
             cell(508, 82.6 - wor - hop, 1, 2, 2, O = 3, D = 4), cell(30, 0.2, 2, 99, 99, O = 99, D = 99),
             cell(725, 17, 3, NA, NA, O = NA, D = NA), cell(10, 0.2, 99, NA, NA, O = NA, D = NA))
  # people outside the base, with heavy weights: they change every share if they are not left out
  x <- rbind(x, cell(100, 40, 1, 1, 1, J = 3), cell(22, 10, 3, NA, NA, J = 99, O = NA, D = NA))
  x$W <- x$W / mean(x$W)
  ref <- c("Refused" = 99)
  spss <- function(z, l, lab = NULL) labelled_spss(as.numeric(z), c(l, ref), na_values = 99, label = lab)
  feel <- function(z, w) spss(z, c("Yes" = 1, "No" = 2), paste0(w, ", made-up label text"))
  d <- data.frame(QKEY = seq_len(nrow(x)))
  d$JOBNUM <- spss(x$J, c("One" = 1, "Several, but one main" = 2, "Several, not one main" = 3))
  d$AIWRKHEARD <- spss(x$H, c("A lot" = 1, "A little" = 2, "Nothing at all" = 3))
  d$AIWRKFEEL_a <- feel(x$A, "Hopeful"); d$AIWRKFEEL_b <- feel(x$A, "Excited"); d$AIWRKFEEL_c <- feel(x$C, "Worried"); d$AIWRKFEEL_d <- feel(x$C, "Overwhelmed")
  d$AIWRKDONE1 <- spss(x$D, c("All" = 1, "Most" = 2, "Some" = 3, "Not much" = 4, "None" = 5, "Not sure" = 6))
  d$AIWRKOPPO <- spss(x$O, c("More" = 1, "Fewer" = 2, "Same" = 3, "Not sure" = 4))
  d$WEIGHT <- x$W
  names(d)[-1] <- paste0(names(d)[-1], suffix)
  d
}
run <- function(d, name, args = character(), zip = FALSE) {
  f <- file.path(tmp, paste0(name, "-MADE-UP.sav")); write_sav(d, f)
  if (zip) { z <- sub("sav$", "zip", f); old <- setwd(tmp); utils::zip(z, basename(f), flags = "-q"); setwd(old); f <- z }
  o <- file.path(tmp, paste0("out-", name))
  log <- suppressWarnings(system2("Rscript", c("code/share.R", shQuote(f), shQuote(o), args), stdout = TRUE, stderr = TRUE))
  list(ok = is.null(attr(log, "status")), log = paste(log, collapse = " "),
       t = if (file.exists(file.path(o, "table.tsv"))) read.delim(file.path(o, "table.tsv")),
       c = if (file.exists(file.path(o, "checks.txt"))) readLines(file.path(o, "checks.txt")))
}
val <- function(r, item, row, what = "computed") r$t[r$t$item == item & r$t$row == row, what]
near <- function(a, b) length(a) == 1 && abs(a - b) < 1e-6
W <- "worried, all workers"; H <- "hopeful, all workers"

a <- run(make(20, 50), "planted")
say("the script finishes on a .sav file", a$ok)
say("the two planted shares of all workers come back", near(val(a, W, "yes"), 20) && near(val(a, H, "yes"), 50))
say("the shares among those who had heard use the smaller base", near(val(a, "worried, those who had heard", "yes"), 100 * 20 / 82.8) && val(a, "worried, those who had heard", "yes", "n") == 4538)
say("the five rows of a feeling add up to 100", near(sum(a$t$computed[a$t$item == W]), 100))
say("the no answer code is kept apart from not asked", near(val(a, W, "no answer"), 0.2))
say("the unweighted share differs from the planted one", abs(val(a, W, "yes", "unweighted") - 20) > 1)
say("people without a primary job are left out of the base", val(a, W, "yes", "n") == 5273 && any(grepl("rows in the file: 5395; .*: 122", a$c)))
say("the share with some or more of the work done with AI comes back", near(val(a, "AIWRKDONE1, all workers", "all + most + some"), 20))
say("the share expecting fewer opportunities comes back", near(val(a, "AIWRKOPPO, all workers", "fewer"), 20))
say("shares far from the printed ones give MISS", grepl("verdict: MISS", a$log))
say("the output of a made-up file says so", any(grepl("MADE UP", a$c)))
say("the text of the questions is not written to the output", any(grepl("label names them: hopeful, excited, worried, overwhelmed", a$c)) && !any(grepl("made-up label text", a$c)))
b <- run(make(42.4 + 4, 35.8), "onlyone")
say("one share right and the other wrong is no match", b$ok && !grepl("verdict: MATCH", b$log))
b <- run(make(46.5, 35.8), "zipped", zip = TRUE)
say("the script finishes on a zip", b$ok && near(val(b, W, "yes"), 46.5))
h <- run(make(20, 50, suffix = ""), "nosuffix")
say("names without the wave's suffix are found", h$ok && near(val(h, W, "yes"), 20))
stops <- function(d, name, word) { r <- run(d, name); !r$ok && grepl(word, r$log) }
x <- make(20, 50); names(x)[names(x) == "WEIGHT_W157"] <- "WEIGHT_OTHER"
say("an unknown weight name stops the script and lists the columns", stops(x, "noweight", "WEIGHT_OTHER"))
say("the weight can then be named by hand", { r <- run(x, "named", "weight=WEIGHT_OTHER"); r$ok && near(val(r, W, "yes"), 20) })
x <- make(20, 50); x$AIWRKOPPO_W157 <- NULL; r <- run(x, "noside")
say("a missing side column skips its check and says so", r$ok && any(grepl("skipped.*oppo", r$c)) && near(val(r, W, "yes"), 20))
x <- make(20, 50); x$AIWRKFEEL_c_W157 <- NULL
say("a missing main column stops the script", stops(x, "nomain", "0 matches"))
x <- make(20, 50); x$AIWRKFEEL_c_W157 <- labelled_spss(as.numeric(x$AIWRKFEEL_c_W157), c("No" = 1, "Yes" = 2, "Refused" = 99), na_values = 99)
say("reversed codes stop the script", stops(x, "reversed", "is labelled"))
x <- make(20, 50); x[c("AIWRKFEEL_a_W157", "AIWRKFEEL_c_W157")] <- x[c("AIWRKFEEL_c_W157", "AIWRKFEEL_a_W157")]
say("items in another order than the questionnaire's stop the script", stops(x, "swapped", "but its label reads"))
x <- make(20, 50); x$AIWRKFEEL_c_W157[1] <- NA
say("a broken route stops the script", stops(x, "route", "not routed"))
# The worried and hopeful shares overlap in the survey (52 + 36 is above 83), so MATCH needs people who say both.
both <- function(wor, hop) {
  d <- make(20, 50); b <- d$JOBNUM_W157 %in% 1:2; w <- numeric(nrow(d))
  A <- as.numeric(d$AIWRKFEEL_a_W157); C <- as.numeric(d$AIWRKFEEL_c_W157); he <- as.numeric(d$AIWRKHEARD_W157)
  yy <- which(b & C %in% 1)[1:300]; A[yy] <- 1; d$AIWRKFEEL_a_W157[yy] <- 1
  put <- function(i, s) w[i] <<- s / length(i)
  o <- wor + hop - 82.6 + 3
  put(yy, o); put(which(b & C %in% 1 & A %in% 2), wor - o); put(which(b & A %in% 1 & C %in% 2), hop - o)
  put(which(b & A %in% 2 & C %in% 2), 3); put(which(b & A %in% 99), 0.2); put(which(b & he == 3), 17); put(which(b & he == 99), 0.2)
  put(which(!b), 30); d$WEIGHT_W157 <- w; d
}
r <- run(both(52.3, 35.6), "match")
say("two shares that round to the printed ones give MATCH", r$ok && grepl("verdict: MATCH", r$log))
r <- run(both(53, 35.6), "band")
say("a share in the 4 percent band with another rounding gives ASK", r$ok && grepl("ASK", r$log))
x <- both(52.3, 35.6); r <- run(x[-1, ], "base")
say("right shares on another base give ASK", r$ok && grepl("ASK", r$log))
writeLines(c("MADE UP, FOR EXECUTION ONLY: tests of code/share.R", res, sprintf("%d of %d passed", sum(grepl("^passed", res)), length(res))), "test/RESULT.txt")
cat(readLines("test/RESULT.txt"), sep = "\n")
