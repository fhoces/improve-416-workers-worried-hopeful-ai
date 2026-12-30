# Improvement report: U.S. Workers Are More Worried Than Hopeful About Future AI Use in the Workplace

| | |
|---|---|
| Study | U.S. Workers Are More Worried Than Hopeful About Future AI Use in the Workplace |
| Authors | Luona Lin and Kim Parker, Pew Research Center, 2025 |
| Version used | Report of 25 February 2025, https://www.pewresearch.org/social-trends/2025/02/25/u-s-workers-are-more-worried-than-hopeful-about-future-ai-use-in-the-workplace/, with its topline |
| Census score before | 3 of 6: code not published; the survey house publishes the table of results, and the survey file behind a free account |
| Census score after | 5 of 6: the calculation runs on the survey file and gives the published numbers; marks "our code", "the survey house's weights as shipped" |
| Date | 23 December 2026 |
| Done by | Claude Opus 5.6, under the census project's improvement protocol |
| Cost | 2.60 dollars at API list prices: 1.20 for the searches, the code and its checks and 1.40 for the second check and this repository |

## 1. Summary
Pew Research Center publishes the survey file and the table of results, and we found no code. This improvement adds a script that computes the two main numbers from the file: 51.61 percent of US workers feel worried about future AI use at work and 35.79 percent feel hopeful, against the printed 52 and 36, on the printed number of workers (5,273). The new score means that the calculation runs from the survey answers and gives the published numbers, with the survey house's own weights.

## 2. What the authors published
The article, the table of results (the topline), the questionnaire, the method statement and, behind a free account, the survey file. The download holds the data in two formats, a readme, a codebook, the questionnaire and a method statement, and no code. Searched on 23 December 2026: DataCite, which covers Harvard Dataverse, openICPSR, Zenodo and Dryad (nothing); GitHub, with the survey house's own account (nothing for this analysis); one web search (nothing). OSF, Hugging Face and Zenodo were searched on 18 November 2026 (nothing related).

## 3. What was improved
One script, `code/share.R`, written from the questionnaire and the table of results. It reads the file, keeps the workers with one job or a main job, checks that the codes and the order of the questions are as in the questionnaire, and computes the weighted shares of workers who feel worried and hopeful. Workers who had heard nothing of AI in the workplace were not asked. They count in the base, as in the published table. The script also computes 49 other printed shares: the other rows for these two feelings, the other two feelings, the number of jobs, having heard of AI at work, work done with AI and job opportunities.

## 4. How it was checked
| | Published | Here |
|---|---|---|
| Workers who feel worried, percent | 52 | 51.61 |
| Workers who feel hopeful, percent | 36 | 35.79 |
| Number of workers behind them | 5,273 | 5,273 |

- **The two main numbers match** under the rule set before the file was available: both shares round to the printed ones, on the printed number of workers.
- All 51 printed shares that the script computes agree at the printed rounding: 50 in the table of results, and the 16 percent of the report's text, which is the sum of three of its rows. Fifteen of the 51 are printed only as an asterisk, below half a percent. Two rows, on workers who had heard nothing and on those who did not say, come back in five tables, so the 51 hold 43 different shares. The two printed numbers of workers agree (5,273, and 4,538 who had heard of AI at work). `out/checks.txt` counts 12, one for each table.
- The rule catches some wrong calculations by the shares. Without the weights they are 53.57 and 37.83 percent. Among only the workers who were asked they are 62.45 and 43.30.
- It catches others only by the number of workers. With all 5,395 people in the file the shares are 51.61 and 35.57 percent. Without the workers who gave no answer they are 51.76 (of 5,254) and 35.93 (of 5,249). All of these round to 52 and 36.
- The rule does not catch a "no answer" counted as a yes. The shares are then 51.76 and 36.04 percent of the same 5,273 workers, and the rule passes. The script does not do this: it keeps "no answer" as its own row. The other printed shares support it: 51 of 51 agree with the script, and 48 of 51 with that mistake.
- The script passed 25 of 25 tests on made-up files.
- A second agent computed the two main numbers again in Python, from the other copy of the data in the download and before reading the script: 51.61 and 35.79 percent. It then computed the 51 shares the same way, and all 51 agree. It also computed 16 shares that the report prints and the script does not, on AI users, on the use of chatbots at work and on age groups. All 16 agree.

## 5. What it does not do
It does not build the weights. The survey house describes them in words and ships them ready-made in the file, which is why the score is 5 and not 6. It gives no margins of error, and it does not check the survey itself. The script does not compute the report's shares by age, income and other groups, or those on chatbots. The public file may differ a little from the one behind the report: its readme says that some values of a few respondents were exchanged to protect their privacy.

## 6. Choices the paper does not state
The base (workers with one job or a main job, with those who had heard nothing of AI at work or gave no answer) is printed in the table of results. The readme in the download confirms the rule on jobs. The name of the weight was open before the file was read: the readme names `WEIGHT_W157` as the one used for all reports of the survey house, and none of the other 151 columns of the file is a weight. The readme adds that special weights, made for unusual analyses, are given on request. It does not say that this report used one, and the shares agree without it. All choices are in `out/choices.tsv`.

## 7. How to get the data
American Trends Panel Wave 157, 7 to 13 October 2024: https://www.pewresearch.org/dataset/american-trends-panel-wave-157/. It needs a free Pew Research Center account and acceptance of the terms of use. The file used is `W157_Oct24.zip`, downloaded on 23 December 2026 (3,367,710 bytes; `inputs/SOURCES.tsv` has its checksum). The general terms of the website (https://www.pewresearch.org/about/terms-and-conditions/, section 13) say that files of the American Trends Panel have terms of their own. We did not find those terms. The repository therefore holds no data, only shares and numbers of people computed from the file. The general terms ask users of the other survey files to add the sentence below, and we add it here too.

“Pew Research Center bears no responsibility for the analyses or interpretations of the data presented here. The opinions expressed herein, including any implications for policy, are those of the author and not of Pew Research Center.”

## 8. How to run it
R 4.4.0 with the package haven 2.5.4, from the folder `improved/`:

    Rscript code/share.R inputs/W157_Oct24.zip out
    Rscript test/run_test.R

The first line needs the download. The second needs no data.

## 9. Files
There is no `original/` folder. In `improved/`: `code/share.R`; `out/table.tsv`, each computed share, with and without the weights, beside the printed one; `out/checks.txt`, the result against the rule; `out/choices.tsv`; `test/`, the test and its result; `inputs/SOURCES.tsv`, where the survey file comes from.

## Note of 29 December 2026: the 10 percent match rule

On 29 December 2026 the project lead changed the census project's match rule: a re-run number matches when it is within 10 percent of the printed number and in the same direction. The condition that it also round to the printed digits was dropped, and a printed bound is compared as the printed number. The rules for a match stated in this file are those in force when it was written (within 4 percent, and in some cases rounding to the printed digits). Under the new rule the level of this study, 5 of 6, does not change.
