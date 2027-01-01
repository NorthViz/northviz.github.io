# Reading Notes 2: The Data Workflow in R for Data Science

2027-01-01 · R / reading notes / data workflow

R for Data Science is organised around a workflow rather than a catalogue of functions: import, tidy, transform, visualise, model, and communicate. The order matters. Most plotting problems are actually data-shape problems, and most modelling surprises are actually import problems, such as a column read as text, a date parsed in the wrong order, or missing values encoded as strings.

Tidy data is the hinge of the workflow: one observation per row, one variable per column, one value per cell. Once data are in that shape, transformation verbs compose predictably in a pipeline, joins have explicit keys, and grouping is a temporary state rather than a permanent restructuring. The transformation chapters, covering logical vectors, numbers, strings, regular expressions, factors, dates and times, missing values, and joins, are best read as a toolbox for repairing the specific ways real data deviate from the tidy ideal.

Import deserves the same discipline. Spreadsheets, databases, Arrow files, hierarchical data, and web pages each fail in characteristic ways, and the remedy is always the same: state column types explicitly, check what was actually read, and keep the raw file untouched so the import can be rerun.

```r

library(dplyr)
library(magrittr)
library(readr)

plotData <- read_csv(
  "data/quadrat-survey.csv",
  col_types = cols(
    siteId = col_character(),
    surveyDate = col_date(format = "%Y-%m-%d"),
    cover = col_double())) %>%
  filter(!is.na(cover)) %>%
  group_by(treatment) %>%
  summarise(
    meanCover = mean(cover),
    quadratCount = n(),
    .groups = "drop")

print(plotData)
```

A workflow that can be rerun from raw data to final figure is worth more than any single clever function call.
