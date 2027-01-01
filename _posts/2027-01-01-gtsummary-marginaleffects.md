---
layout: post
title: "From Coefficients to Plain Language: gtsummary and marginaleffects"
date: 2027-01-01
tags: [R, statistical tables, marginal effects, mixed models, ecology]
description: "gtsummary builds reproducible baseline and regression tables while marginaleffects translates model coefficients into counterfactual differences, ratios, and slopes with intervals."
permalink: /posts/2027-01-01-gtsummary-marginaleffects.html
---

Two parts of writing up an ecological analysis consume a disproportionate share of the effort, and neither is the modelling. The first is tables: copying medians, counts, and confidence intervals cell by cell into a baseline table and an effect table, then redoing it when a data-cleaning decision changes one quadrat. The second is translation. A fitted model hands you coefficients — on a log scale, with interactions, relative to a reference level — while the reader, the reviewer, and honestly the author want to know something simpler: how much higher is cover under fertilisation, in percentage points, and how sure are we?

gtsummary and marginaleffects split these two jobs cleanly. gtsummary turns data frames and model objects into publication-ready tables that regenerate from source. marginaleffects turns a fitted model into predictions, counterfactual comparisons, and slopes on the scale of the response. Used together, table, text, and figure all come from the same objects and cannot drift apart.

## Baseline tables that regenerate

Suppose 90 quadrats across 10 sites receive one of three treatments — control, nitrogen, or nitrogen plus phosphorus — and we record elevation, slope, soil pH, and percentage cover. The baseline table should show how the treatment groups compare before anyone looks at the outcome model.

```r

library(dplyr)
library(gtsummary)
library(lme4)
library(marginaleffects)
library(ggplot2)

set.seed(2027)

plotData <- data.frame(
  site = rep(paste0("S", 1:10), each = 9),
  treatment = factor(
    rep(c("Control", "Nitrogen", "NitrogenPhosphorus"), 30),
    levels = c("Control", "Nitrogen", "NitrogenPhosphorus")),
  elevation = rnorm(90, 1450, 180),
  slope = rnorm(90, 12, 4),
  soilPh = rnorm(90, 5.8, 0.5))

siteEffect <- rnorm(10, 0, 4)
treatmentEffect <- c(Control = 0, Nitrogen = 9, NitrogenPhosphorus = 13)

plotData$cover <- 42 +
  treatmentEffect[as.character(plotData$treatment)] -
  0.012 * (plotData$elevation - 1450) +
  2.5 * (plotData$soilPh - 5.8) +
  siteEffect[as.integer(factor(plotData$site))] +
  rnorm(90, 0, 5)

tableBaseline <- plotData %>%
  tbl_summary(
    by = treatment,
    include = c(elevation, slope, soilPh, cover),
    label = list(
      elevation ~ "Elevation (m)",
      slope ~ "Slope (degrees)",
      soilPh ~ "Soil pH",
      cover ~ "Cover (%)")) %>%
  add_overall() %>%
  bold_labels()

print(tableBaseline)
```

<div class="table-wrap" markdown="1">

| Characteristic | Overall<span>N = 90</span> | Control<span>N = 30</span> | Nitrogen<span>N = 30</span> | Nitrogen + P<span>N = 30</span> |
| --- | --- | --- | --- | --- |
| Elevation (m) | 1,464 (1,315, 1,581) | 1,487 (1,282, 1,562) | 1,544 (1,370, 1,600) | 1,389 (1,252, 1,570) |
| Slope (degrees) | 11.5 (9.6, 14.1) | 11.7 (10.0, 14.0) | 11.4 (9.3, 14.7) | 11.4 (9.8, 14.0) |
| Soil pH | 5.80 (5.47, 6.03) | 5.87 (5.46, 6.09) | 5.70 (5.33, 5.93) | 5.86 (5.65, 6.03) |
| Cover (%) | 49 (44, 55) | 44 (39, 48) | 49 (45, 54) | 56 (51, 60) |

</div>

<p class="table-caption"><em>Table 1. Baseline characteristics by treatment: median (interquartile range), built with <code>tbl_summary()</code> and <code>add_overall()</code>.</em></p>

`tbl_summary()` infers variable types: continuous variables get a median with quartiles, categorical variables get counts and percentages, and missing values appear in their own row rather than vanishing. The `by` argument splits columns by treatment, `add_overall()` appends the pooled column, and labels come from the `label` argument or from labelled attributes if your data carry them. When the data change, rerunning the pipeline rebuilds the whole table; `inline_text()` can pull individual numbers from the table object into the manuscript text, so the sentence and the table are guaranteed to agree.

The trap is `add_p()`. It will happily choose a test per variable — Wilcoxon for continuous, Pearson chi-square for categorical — and print p-values with the test named in a footnote. Automatic is not the same as appropriate: small expected counts call for Fisher's exact test, paired designs for paired tests, and quadrats nested within sites carry pseudoreplication no per-variable test fixes. Baseline p-values are also substantively debatable, especially in randomised experiments; `add_difference()` with confidence intervals usually tells the reader more.

Two smaller pitfalls recur. Type inference can misread identifiers or years as continuous, so restrict with `include`, override with `type`, and read the finished table row by row. Conversion is one-way: after `as_gt()` or `as_flex_table()` for HTML, PNG, or Word export, the `add_*` functions no longer apply. Build first, convert last.

For the model itself, `tbl_regression()` does the analogous job — estimates, confidence intervals, reference rows for categorical predictors, and sensible footnotes — across lm, glm, Cox, and mixed models from lme4 or glmmTMB, with `exponentiate = TRUE` when an odds ratio or incidence rate ratio is the right scale. But a coefficient table still does not answer the plain-language question, particularly with interactions or non-linear links. That is the second package's job.

## Counterfactual comparisons instead of coefficients

Fit a mixed model for cover with a treatment-by-elevation interaction and a random intercept for site, then ask marginaleffects for the average treatment effect as a counterfactual comparison: every quadrat is predicted under each treatment in turn, holding its own elevation, soil, and site structure, and the averages are differenced.

```r

modelCover <- lmer(
  cover ~ treatment * elevation + soilPh + (1 | site),
  data = plotData)

effectTreatment <- avg_comparisons(
  modelCover,
  variables = list(treatment = "pairwise"),
  re.form = NA)

print(effectTreatment)

slopeElevation <- avg_slopes(
  modelCover,
  variables = "elevation",
  by = "treatment",
  re.form = NA)

print(slopeElevation)

effectPlot <- ggplot(
  effectTreatment,
  aes(x = estimate, y = contrast)) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  geom_errorbarh(aes(xmin = conf.low, xmax = conf.high), height = 0.15) +
  geom_point(size = 2.5) +
  labs(
    x = "Difference in cover (percentage points)",
    y = NULL) +
  theme_bw()

print(effectPlot)
```

![Forest plot of average counterfactual treatment effects on cover from avg_comparisons: nitrogen versus control, nitrogen-plus-phosphorus versus control, and nitrogen-plus-phosphorus versus nitrogen, each as a point estimate in percentage points with a 95 percent confidence interval.](/assets/figures/gtsummary-2.svg)

The output reads the way a results section should: nitrogen raises cover by roughly nine percentage points over control, adding phosphorus gains a few points more, each with an interval. Because the model contains an interaction, there is no single treatment coefficient that says this; the comparison averages over the actual elevation distribution of the quadrats. The companion call, `avg_slopes()`, reports the elevation slope within each treatment, which is the honest way to describe an interaction — two slopes with intervals, not a lone interaction p-value. `plot_predictions()` similarly draws predicted cover against elevation per treatment when a figure serves better than a table.

One distinction is worth burning into memory, because it is the easiest way to get a wrong number out of this package. `avg_predictions(model, by = "treatment")` averages predictions within the quadrats actually observed under each treatment. If fertilised quadrats happen to sit at lower elevation, that difference mixes the treatment effect with the elevation imbalance. `avg_comparisons()` instead standardises: the same full set of quadrats is set to each treatment counterfactually, so the contrast is comparable. This is g-computation logic, and the package documentation warns about the difference explicitly. It also differs from the emmeans convention of a balanced reference grid with covariates fixed at their means; both are defensible, but the paper must state which estimand was used.

## Caveats before you report

Three settings decide what your numbers mean, and all three should be written down. The `type` argument fixes the scale: for a logistic model, a difference on the response scale is a probability difference, while on the link scale it is a log-odds difference, and confusing them inflates or deflates the claim. For mixed models, `re.form = NA` gives population-level predictions for a typical new site, while `re.form = NULL` conditions on the observed sites' random effects; predictions can differ substantially, so state the choice. And prediction grids built with `datagrid()` must stay inside the observed covariate range — the function will extrapolate without complaint, and an effect at an elevation no quadrat experienced is fiction with a confidence interval.

Practical warnings: do not modify the data frame between fitting and calling marginaleffects, because the package retrieves the original data from the model object and silent misalignment is possible; pass `newdata` explicitly inside functions and loops. Decide on a Holm or false-discovery-rate adjustment before looking at which pairwise contrasts are significant. Where clustering is not in the model, use cluster-robust standard errors through `vcov` rather than errors that pretend quadrats are independent.

Neither package rescues a wrong model. gtsummary will format a misspecified GLMM beautifully, and marginaleffects will translate it into fluent, confident, wrong sentences. What they remove is the mechanical layer where transcription errors and coefficient misreadings breed. Report the baseline table, report the effect table, report the plain-language difference with its interval, and state the estimand — counterfactual average over the sampled quadrats, population-level over sites — so that when a reviewer asks "difference for whom, exactly?", the answer is already in the paper.

## References

- gtsummary on CRAN: <https://cran.r-project.org/package=gtsummary>
- marginaleffects on CRAN: <https://cran.r-project.org/package=marginaleffects>
- Sjoberg, D. D., Whiting, K., Curry, M., Lavery, J. A., & Larmarange, J. (2021). Reproducible summary tables with the gtsummary package. *The R Journal*, 13(1), 570–580. <https://doi.org/10.32614/RJ-2021-053>
- Arel-Bundock, V., Greifer, N., & Heiss, A. (2024). How to interpret statistical models using marginaleffects for R and Python. *Journal of Statistical Software*, 111(9), 1–32. <https://doi.org/10.18637/jss.v111.i09>
- marginaleffects documentation and book: <https://marginaleffects.com/>
