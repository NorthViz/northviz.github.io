---
layout: post
title: "Reading Notes 2: The Data Workflow in R for Data Science"
date: 2027-01-01
tags: [R, reading notes, data workflow, tidy data]
description: "Import, tidy, transform, and check: the R for Data Science workflow that turns raw field tables into analysis-ready data."
permalink: /posts/2027-01-01-reading-notes-2-data-workflow.html
---

The [language foundations](/posts/2027-01-01-reading-notes-1-language-foundations.html) explain how R behaves; *R for Data Science* explains how to organise work around that behaviour. Analysis is a workflow (import, tidy, transform, visualise, model, communicate), and failures propagate between stages. A column imported as text becomes a plotting problem; duplicated join keys become a doubled sample size. Treating each stage as a checkpoint with its own checks is what makes the final figure trustworthy.

## Tidy data is the hinge

Tidy data has three rules: each variable is a column, each observation a row, each cell one value. A spreadsheet with one row per site and one column per survey year is easy to read but awkward to analyse, because year is trapped in column names. Reshaped long, with explicit `surveyYear` and `cover` columns, filtering, grouping, and plotting change over time become ordinary operations. Tidiness is the shape in which verbs compose predictably.

![Tidy and messy versions of the same survey data](/assets/figures/reading-notes-2-1.svg)

*Figure 1. The same quadrat survey in two shapes. In the messy version, survey years are column names and treatments are repeated as row labels; in the tidy version, year, treatment, and cover are explicit variables, so grouping and plotting need no special cases.*

The reshaping verbs carry the load. `pivot_longer()` gathers value columns into rows, `pivot_wider()` spreads a variable back into columns, and both should be followed by a shape check: how many rows went in, how many came out, and does that match the design? A pivot that silently multiplies rows usually means the identifying columns do not uniquely identify an observation. Catching that at the tidying stage is far cheaper than discovering it in a model with suspiciously narrow confidence intervals.

```r

library(dplyr)
library(magrittr)
library(tidyr)

set.seed(20270101)
wideSurvey <- data.frame(
  siteId = c("S01", "S02", "S03", "S04"),
  treatment = c("control", "control", "fertilised", "fertilised"),
  cover2024 = c(41, 38, 52, 49),
  cover2025 = c(43, 40, 58, 55),
  cover2026 = c(44, 42, 63, 60))

tidySurvey <- wideSurvey %>%
  pivot_longer(
    cols = starts_with("cover"),
    names_to = "surveyYear",
    names_prefix = "cover",
    names_transform = as.integer,
    values_to = "cover")

print(tidySurvey)
print(dim(wideSurvey))
print(dim(tidySurvey))
```

The dimensions tell the story. Four rows and five columns become twelve rows and four columns: four sites observed in three years. The year is now an integer variable that can be filtered, modelled, or mapped to an axis, instead of text embedded in three column names. If the output had twenty-four rows, something would be wrong with the identifiers. Shape arithmetic like this is a cheap, powerful audit, and it belongs in the script as a printed check or an assertion rather than in the analyst's memory.

## Import is a decision, not a default

Import deserves the same discipline as modelling, because type guessing is a hypothesis about the data. A site identifier with leading zeros must stay character. A date written day-first must not be parsed month-first. Missing values encoded as `-999`, `n/a`, or empty strings must become real `NA` values before any mean is computed, not after a suspicious negative average appears. The remedy is consistent across formats: state column types explicitly where the format allows it, inspect what was actually read, and keep the raw file untouched so the import can be rerun from scratch.

Sources fail characteristically. Spreadsheets hide merged headers, units in a second header row, colour used as data, and totals below the observations. Databases reward filtering before collecting results into memory. Arrow and Parquet suit data too large for comfortable in-memory work. JSON needs its nesting inspected before unnesting, and web data adds provenance and permission questions. Each source is manageable once its failure mode is named.

## Transform with verbs, group with intent

Transformation is where the tidy shape pays off. Row verbs filter, arrange, and slice. Column verbs select, rename, relocate, and mutate. Grouped summaries collapse observations to the level the question asks about. Because each verb takes a data frame and returns a data frame, a pipeline reads as a sequence of decisions, and any step can be inspected by running the pipeline up to that point. That inspectability is the real productivity gain, more than brevity.

Grouping is a temporary state, not a restructuring of the data, and it must be ended deliberately. A grouped data frame that escapes into later code will quietly make subsequent mutations and summaries operate per group. Reporting the group size alongside every mean is equally important. A treatment mean based on forty quadrats and one based on three should not be presented with the same visual confidence, and the count is often the first clue that a join or filter removed more than intended.

```r

library(dplyr)
library(magrittr)

coverSummary <- tidySurvey %>%
  filter(surveyYear == 2026) %>%
  group_by(treatment) %>%
  summarise(
    meanCover = mean(cover),
    standardError = sd(cover) / sqrt(n()),
    quadratCount = n(),
    .groups = "drop") %>%
  arrange(desc(meanCover))

print(coverSummary)
```

The output is deliberately small: one row per treatment, with the mean, its standard error, and the number of quadrats behind it. Reading it takes seconds, and each column answers a different sceptical question. Is the effect large? How uncertain is it? How much data supports it? A summary that cannot answer all three is not ready to become a figure, which is the subject of [Reading Notes 3](/posts/2027-01-01-reading-notes-3-visualisation-communication.html).

![Grouped mean cover with standard error by treatment](/assets/figures/reading-notes-2-2.svg)

*Figure 2. The end of the import-tidy-transform pipeline: mean vegetation cover by treatment in the final survey year, with standard-error bars and quadrat counts carried through from the grouped summary.*

## Types, missing values, and joins

The transformation chapters are a repair manual for deviations from the tidy ideal. Logical vectors need explicit `NA` handling, because filtering drops unknown conditions silently. Strings and regular expressions extract identifiers from labels and should be tested on a sample first. Factor level order carries into plots and models, so set it by meaning or magnitude before visualising. Dates need a stated time zone and a check of parsed extremes, because a swapped day and month still looks valid.

Missing values come in two kinds. Explicit missingness is an `NA` cell; implicit missingness is a row that should exist but does not, such as a site absent from one survey year. Completing the full site-by-year grid exposes the implicit kind, while sentinel conversion and deliberate `na.rm` choices handle the explicit kind. Either way, report the pattern, because deleting incomplete rows changes the sample described.

Joins need strict row-count audits. Check key uniqueness in the lookup table before joining and row counts afterwards. An anti-join returns unmatched rows, quickly exposing misspelled site codes before they become missing values. Keys differing in type, trailing spaces, or case fail to match without error, so normalising keys is workflow, not cosmetics.

## Programming the workflow

Once a pipeline works for one file, generalise it: write a function when a transformation repeats, iterate over files or groups with the `map` family instead of copy-pasting, and collect failures so one bad file cannot stop a batch. A minimal reproducible example applies the same discipline to asking for help. The workflow is finished when someone else can rerun it from raw data to final table; [Reading Notes 4](/posts/2027-01-01-reading-notes-4-style-reproducibility.html) covers the habits that keep that true months later.

## References

- Wickham, H., Çetinkaya-Rundel, M., & Grolemund, G. (2023). *R for Data Science* (2nd ed.). O'Reilly Media. Online edition: <https://r4ds.hadley.nz/>
- Wickham, H. (2019). *Advanced R* (2nd ed.). CRC Press. Online edition: <https://adv-r.hadley.nz/>
