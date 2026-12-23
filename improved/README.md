# Shares of US workers worried and hopeful about future AI use in the workplace: code from the survey file to the printed numbers

Study: "U.S. Workers Are More Worried Than Hopeful About Future AI Use in the Workplace", Luona Lin and Kim Parker, Pew Research Center,
25 February 2025. The survey house publishes the table of results (the topline) and, behind a free account, the survey file. We found
no code.

**Run on the survey file on 23 December 2026: worried 51.61 percent, printed 52; hopeful 35.79, printed 36.** What was done and how it was checked: [../IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md).

## What is here
- `code/share.R`: reads the Wave 157 file (.zip or .sav) and computes the weighted shares of workers with one job or a main job who
  feel worried (AIWRKFEEL, item c) and hopeful (item a). It also computes the other printed shares for the four feelings, the number of
  jobs, having heard of AI at work, the work done with AI and the expected job opportunities.
- `test/run_test.R`: makes small files with known shares, marked as made up, and checks the script on them. `test/RESULT.txt` holds passed or failed only.
- `out/choices.tsv`: each choice the study does not settle.
- `out/table.tsv` and `out/checks.txt`: the results.
- `inputs/`: the place for the survey file, which is not in this repository. `inputs/SOURCES.tsv` says which file was used.

## The data
American Trends Panel Wave 157, 7 to 13 October 2024, https://www.pewresearch.org/dataset/american-trends-panel-wave-157/
Create a free Pew Research Center account, accept the terms of use, and press "Download Dataset".

## How to run
R 4.4.0 with the package haven 2.5.4, from this folder:

    Rscript code/share.R inputs/<the zip or .sav file> out
    Rscript test/run_test.R

The columns are looked for by the questionnaire's names, alone or with the suffix `_W157`. When a name is not found the script stops and lists
similar names. The weight and the number of jobs can then be given: `weight=NAME jobnum=NAME`.
The verdict in `out/checks.txt` looks at the two main numbers and their base only. A "no answer" counted as a yes would also pass: see section 4 of the report.
Results: `out/table.tsv` (computed beside printed) and `out/checks.txt` (the verdict).

“Pew Research Center bears no responsibility for the analyses or interpretations of the data presented here. The opinions expressed herein, including any implications for policy, are those of the author and not of Pew Research Center.”
