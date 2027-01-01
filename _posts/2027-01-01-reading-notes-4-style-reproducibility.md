---
layout: post
title: "Reading Notes 4: Code Style and Reproducibility, the Google and tidyverse Guides"
date: 2027-01-01
tags: [R, reading notes, code style, reproducibility]
description: "What the Google and tidyverse style guides agree on, where they differ, and the project habits that make an R analysis rerunnable."
permalink: /posts/2027-01-01-reading-notes-4-style-reproducibility.html
---

The first three notes covered [language foundations](/posts/2027-01-01-reading-notes-1-language-foundations.html), the [data workflow](/posts/2027-01-01-reading-notes-2-data-workflow.html), and [visualisation and communication](/posts/2027-01-01-reading-notes-3-visualisation-communication.html). This final note is about the layer that makes all of it survive contact with time: code style and reproducibility. The two reference documents are the tidyverse style guide and Google's R style guide. Their relationship surprises many readers. The tidyverse guide originally drew on Google's earlier conventions, and Google's current public guide is in turn built on the tidyverse guide, documenting only the points where Google's internal practice differs. Reading them together therefore means reading one shared core plus a short list of deliberate divergences, not two competing philosophies.

## The shared core

Both guides agree on mechanics that make code scannable: arrow assignment, spaces around operators, lines within about eighty characters, two-space indentation, fully named non-obvious arguments (partial matching can silently rebind after a package update), logical values written in full, meaningful file names numbered in execution order, and packages loaded at the top of each file rather than inherited from an earlier script.

Pipelines and ggplot2 layers follow the same visual logic. Each step sits on its own line, indented consistently, so adding, removing, or reordering a step produces a clean, reviewable diff. That is the deeper purpose of style. Consistent formatting makes differences between versions show logic instead of layout, lets a reviewer spend attention on whether the analysis is right, and makes hand-edited lines stand out. Style is not decoration applied after the work. It is the interface through which the work is checked.

Naming shows why one convention must rule a project. The tidyverse guide recommends snake case, nouns for objects, verbs for functions, dots reserved for S3 methods. Google uses capitalised camel case for functions and a leading dot for private ones. This series uses lower camel case for objects, a house convention differing from both. None is inherently correct; mixing them is, because readers then wonder whether naming differences signal meaning differences. Document the choice and enforce it with tools.

The contrast is easier to see in code than in a picture. Before formatting, the analysis works once and resists every later edit:

```r
x=read.csv('data.csv')
y<-subset(x,cover>50)
plot(y$cover,y$height)
for(i in 1:nrow(y)){print(i)}
z = aggregate(cover~treatment,x,mean)
print(z)
write.csv(z,'out.csv')
# done
```

After formatting, the same steps are named, spaced, and piped one step per line:

```r

library(readr)
library(dplyr)
library(ggplot2)
library(magrittr)

plotData <- read_csv("data/quadrat-survey.csv")

highCover <- plotData %>%
  filter(cover > 50)

coverPlot <- ggplot(highCover, aes(x = cover, y = height)) +
  geom_point()

coverSummary <- plotData %>%
  group_by(treatment) %>%
  summarise(
    meanCover = mean(cover),
    .groups = "drop")

print(coverPlot)
print(coverSummary)
sessionInfo()
```

*Listing 1. Formatting as an interface: the same grouped summary written as cramped one-liners and as a spaced, one-step-per-line pipeline. The logic is identical; only the second version can be reviewed, diffed, and safely edited.*

## Where Google deliberately differs

Google's other divergences suit a huge shared codebase. External functions carry explicit namespaces, so origins are visible and same-named functions cannot be confused. Rightward assignment is avoided so definitions are searchable in one direction. Returns are explicit. `attach()` is banned because it makes lookup depend on invisible search-path state. Each rule trades brevity for unambiguous reading at scale; a small project may choose tidyverse defaults, provided the choice is conscious and recorded.

## Let tools enforce it

Formatting rules that depend on human vigilance decay. The styler package rewrites code to a chosen style automatically, and the lintr package reports problems that formatting alone cannot fix, such as unused objects, overly long names, or abbreviated logical values. The sensible pipeline is to preview formatting changes, apply them, inspect the diff, then run the linter and address what remains. Running these checks before code is shared, rather than after a reviewer complains, keeps review conversations about analysis. It also protects the analyst: a formatter that changes only whitespace and line breaks cannot change results, and verifying that claim on a first pass, with version control showing exactly what moved, builds the trust to automate it thereafter.

```r

library(dplyr)
library(magrittr)

summariseCover <- function(surveyData, minimumCover = 0) {
  surveyData %>%
    filter(cover >= minimumCover) %>%
    group_by(treatment) %>%
    summarise(
      meanCover = mean(cover),
      quadratCount = n(),
      .groups = "drop") %>%
    arrange(desc(meanCover))
}

set.seed(20270101)
exampleSurvey <- data.frame(
  treatment = rep(c("control", "fertilised"), each = 6),
  cover = round(runif(12, min = 30, max = 80)))

print(summariseCover(exampleSurvey, minimumCover = 40))
```

This small function shows the shared core in action: a verb-led name, a defaulted threshold argument, input passed explicitly rather than read from the global environment, one pipeline step per line, group counts reported beside means, and grouping dropped before the result escapes. It also shows the limit of style. Nothing about the formatting guarantees that filtering at forty percent cover is scientifically sensible. Style makes the decision visible; the analyst still has to defend it.

## Reproducibility is a project property

Reproducibility completes the picture, and it is mostly about refusing hidden state. A script or project, not a saved workspace, defines the analysis. Relative paths inside a project directory replace absolute paths that exist on one machine. Raw data are read but never overwritten, so every derived table can be regenerated. Random procedures set a seed, as the examples in this series do, so simulated data and resampling results repeat exactly. Package versions are recorded, through session information attached to outputs and, for longer-lived projects, a lockfile tool such as renv that can restore the exact library. The acceptance test is simple to state and worth performing: restart R with an empty environment, run the project from the top, and confirm that the same figures and numbers appear.

```r

library(magrittr)

projectFiles <- list.files(
  c("data-raw", "scripts", "output"),
  full.names = TRUE)
sessionRecord <- capture.output(sessionInfo())

print(projectFiles)
print(head(sessionRecord, n = 5))
```

A minimal project layout makes that pipeline concrete:

```text
quadrat-project/
├── data-raw/
│   └── quadrat-survey.csv   # read-only, never overwritten
├── scripts/
│   ├── 01-import.R          # explicit column types
│   ├── 02-tidy.R            # one row per quadrat
│   ├── 03-analysis.R        # model and effects
│   └── 04-figures.R         # ggplot2 layers
├── output/
│   ├── figures/
│   └── report.html          # numbers taken from objects
└── renv.lock                # package versions recorded
```

*Listing 2. A minimal reproducible project: raw data kept read-only, numbered scripts run in order, figures and reports regenerated into an output folder, and package versions recorded in a lockfile. No saved workspace, no hand-copied numbers.*

Asking for help follows the same discipline. A minimal reproducible example contains the smallest data and code that still show the problem, the full error message rather than its last line, and session information describing the environment. That package of evidence respects the helper's time and, just as often, reveals the answer during its own construction, because stripping an analysis down to the failing step usually exposes whether the cause is data shape, a masked function, or an assumption about types. Error messages written by the analyst deserve equal care: state what was expected, what was received, and where, so the next person can fix the input instead of guessing.

The four notes form one argument. Language foundations make behaviour predictable. A tidy workflow makes data shape explicit. Layered graphics and parameterised reports make conclusions readable and regenerable. Style and reproducibility make the whole thing checkable by someone else, months later, on another machine. None of these layers is optional polish. Together they are the difference between an analysis that happened once and an analysis that can be trusted.

## References

- Google. *Google's R Style Guide*. <https://google.github.io/styleguide/Rguide.html>
- Wickham, H., et al. *The tidyverse Style Guide*. <https://style.tidyverse.org/>
- Wickham, H., Çetinkaya-Rundel, M., & Grolemund, G. (2023). *R for Data Science* (2nd ed.). O'Reilly Media. Online edition: <https://r4ds.hadley.nz/>
