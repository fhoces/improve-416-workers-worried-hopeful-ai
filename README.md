# Improvement of "U.S. Workers Are More Worried Than Hopeful About Future AI Use in the Workplace" (Lin and Parker)

Pew Research Center, report of 25 February 2025.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy: an R script, written by the census
project from the published questionnaire and table of results, that computes the shares of US workers who feel worried and hopeful about future AI
use at work from the survey file. It gives 51.61 and 35.79 percent, against the printed 52 and 36. Everything is in `improved/`. The repository
holds none of the authors' materials and no data. It is not a product of Pew Research Center.

## Where to get the original materials

- **The report**: https://www.pewresearch.org/social-trends/2025/02/25/u-s-workers-are-more-worried-than-hopeful-about-future-ai-use-in-the-workplace/.
  It links to the questionnaire, the table of results (the topline) and the method statement. We found no code. Section 2 of the report in this
  repository lists the places searched.
- **The survey file**: American Trends Panel Wave 157, https://www.pewresearch.org/dataset/american-trends-panel-wave-157/. It needs a free Pew
  Research Center account and acceptance of the terms of use.

## Running

R with the package haven. From `improved/`, with the downloaded zip in `inputs/`:

    Rscript code/share.R inputs/W157_Oct24.zip out   # the two shares, beside the printed ones
    Rscript test/run_test.R                          # made-up files, no download needed

Details are in [improved/README.md](improved/README.md).
