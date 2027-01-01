---
layout: post
title: "Reading Notes 3: Visualisation and Communication, from ggplot2 Layers to Reports"
date: 2027-01-01
tags: [R, reading notes, visualisation, ggplot2, communication]
description: "The ggplot2 grammar of layers, the difference between exploratory and communicative graphics, and parameterised reports that stay in sync with data."
permalink: /posts/2027-01-01-reading-notes-3-visualisation-communication.html
---

Once data are tidy, as in [Reading Notes 2](/posts/2027-01-01-reading-notes-2-data-workflow.html), visualisation becomes a question of grammar and intent. *R for Data Science* explains the ggplot2 grammar; *R for the Rest of Us* shows it in practice through themes, maps, tables, and updating reports. A figure is built from independent layers, each adjusted for a statable reason, so when a plot looks wrong the responsible layer is usually identifiable.

## The grammar: data, mappings, geoms, scales

Every ggplot2 figure starts with data and aesthetic mappings: which variable goes to the horizontal axis, which to the vertical, which to colour, size, or shape. Geometric objects then decide how those mappings are drawn, as points, lines, bars, or tiles. Scales control how data values become positions, colours, and sizes, including axis breaks, transformations, and palettes. Facets split one figure into small multiples. Coordinate systems and themes finish the structure. Because the layers are separate, changing the colour scale does not disturb the data, and swapping points for columns does not require rebuilding the axes.

The commonest confusion sits in the mapping layer. A value inside the aesthetic mapping is tied to data and earns a legend; a fixed geom parameter is a constant appearance choice. Colouring points by treatment is a mapping; making all points dark green is a setting. A second confusion is statistical: bar geoms count rows by default, so summarised data need a column geom that takes heights as given.

```r

library(ggplot2)
library(magrittr)

set.seed(20270101)
plotData <- data.frame(
  rainfall = round(runif(40, min = 420, max = 980)),
  treatment = rep(c("control", "fertilised"), each = 20))
plotData$cover <- round(
  18 + 0.045 * plotData$rainfall +
    ifelse(plotData$treatment == "fertilised", 9, 0) +
    rnorm(40, mean = 0, sd = 4))

coverPlot <- ggplot(
    plotData,
    aes(
      x = rainfall,
      y = cover,
      colour = treatment)) +
  geom_point(size = 2.4, alpha = 0.8) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.9) +
  labs(
    title = "Cover rises with rainfall, and fertilised plots sit higher",
    x = "Annual rainfall (mm)",
    y = "Vegetation cover (%)",
    colour = "Treatment") +
  theme_minimal(base_size = 12)

print(coverPlot)
```

Read the code as the figure assembles. The mapping declares variables once, so points and smooths agree on axes and grouping. Points show observations; the smooth states the trend to compare. Labels carry units, and the theme changes nothing about the data. Unreadable colours mean changing only the scale; a misleading trend means changing only the smooth. That independence is the grammar's practical value.

![A ggplot2 figure built layer by layer](/assets/figures/reading-notes-3-1.svg)

*Figure 1. One figure assembled in four steps: mapped points, a trend layer, labelled axes with units, and a finished theme. Each panel changes one layer, which is how ggplot2 figures are debugged and refined.*

## Exploration and communication are different jobs

Exploratory graphics serve the analyst: speed, many small plots, default scales, tolerance for clutter, all aimed at noticing distributions, outliers, and gaps. Communication graphics serve a reader who missed the analysis: one claim per figure, a conclusion title, units on axes, direct labels, deliberate export size. Confusing the modes is why correct analyses produce unreadable figures: a diagnostic plot is pasted into a report and asked to persuade.

The conversion between modes is mechanical enough to checklist. Order categories by meaning or magnitude rather than alphabetically. Choose scales that show the relevant range without exaggerating differences, and say so when an axis does not start at zero for a bar chart, where length encodes value. Use colour to distinguish groups, with a palette that remains distinguishable for colour-blind readers and in greyscale printing, and never let colour be the only carrier of a distinction that shape or labelling could reinforce. Annotate the one or two points the text discusses. Then export at the size the figure will actually be read, because font sizes chosen in a large preview window shrink into illegibility in a two-column layout.

![Exploratory and communicative versions of the same data](/assets/figures/reading-notes-3-2.svg)

*Figure 2. The same treatment comparison in exploratory form, with default labels and unordered categories, and in communicative form, with a conclusion title, ordered groups, units, and uncertainty shown.*

## Themes, tables, and maps

A custom theme turns these decisions into an asset. Encapsulating font sizes, gridlines, legend position, and title alignment in a theme function means every figure in a project shares a visual identity, and a change in house style is one edit rather than forty. The same logic applies to colour: a named palette vector, mapped consistently to treatments or land-cover classes across every figure, prevents the quiet error in which blue means control in one panel and fertilised in the next. Themes should be tuned at export size, since text that looks balanced in an interactive window often is not balanced in the saved file.

Tables are visualisation too: remove redundant rules, align numbers, keep precision honest, and title the conclusion. Building a table from the same summary that feeds the figure guarantees agreement. Maps add one obligation: layers in different coordinate reference systems must be transformed to a common one before drawing, or boundaries and points silently misalign. Rates usually belong on choropleths, since raw counts mostly map sampling density.

## Reports that regenerate

Parameterised reporting closes the loop between analysis and communication. A single Quarto or R Markdown template declares parameters such as site, treatment, or year; rendering it once per parameter value produces a consistent set of reports in which figures, tables, and numbers embedded in the text all come from the same source. When data are corrected, every output is regenerated rather than patched by hand, so a corrected value cannot survive in one paragraph while being fixed in a table. Inline code that inserts computed numbers into sentences is the smallest version of the same idea, and it eliminates the most embarrassing class of report error: text and figure disagreeing.

```r

library(magrittr)

reportParams <- data.frame(
  siteId = c("S01", "S02", "S03", "S04"),
  stringsAsFactors = FALSE)
reportParams$outputFile <- paste0(
  "report-",
  reportParams$siteId,
  ".html")

print(reportParams)
```

In a full pipeline, each row of a parameter table like this drives one render of the template, with the site identifier passed in and the output filename derived from it so reports cannot overwrite each other. The template is debugged once, with one parameter set, then trusted across all of them. Slides, websites, and dashboards are variations on the same single-source principle: one analysis, several renderings, no hand-copied numbers.

The habits worth keeping are few. Build figures layer by layer and name the layer responsible for each problem. Decide whether a plot is for exploration or communication before polishing it. Let titles state conclusions and labels carry units. Encapsulate themes and palettes so consistency is automatic. Generate reports from parameters instead of editing copies. The final note, on [code style and reproducibility](/posts/2027-01-01-reading-notes-4-style-reproducibility.html), covers the project discipline that keeps all of this rerunnable.

## References

- Wickham, H., Çetinkaya-Rundel, M., & Grolemund, G. (2023). *R for Data Science* (2nd ed.). O'Reilly Media. Online edition: <https://r4ds.hadley.nz/>
- Keyes, D. (2024). *R for the Rest of Us: A Statistics-Free Introduction*. No Starch Press. Online edition: <https://book.rfortherestofus.com/>
- Wickham, H. (2016). *ggplot2: Elegant Graphics for Data Analysis* (2nd ed.). Springer. Online edition: <https://ggplot2-book.org/>
