# From Coefficients to Plain Language: gtsummary and marginaleffects

2027-01-01 · R / statistical tables / marginal effects

Two parts of a paper consume the most manual effort: copying numbers cell by cell into baseline and effect tables, and translating coefficients into language a reader can understand. gtsummary handles the first; marginaleffects handles the second.

tbl_summary builds a baseline table by group, tbl_regression builds an effect table, and numbers in the text are pulled from the table object with inline_text. When the data change, the whole table is regenerated, so nothing is left inconsistent by hand copying. The automatic tests are only defaults: with a paired design, small expected counts, or quadrats nested within sites and the resulting pseudoreplication, the test must be changed to match the design.

A coefficient on its own cannot answer how many percentage points higher cover is after fertilisation. avg_comparisons makes a counterfactual comparison: the same set of quadrats is set to each treatment in turn and averaged, and the difference between those averages is the comparable treatment effect. Note that a by-group average is not the same as counterfactual standardisation; when the covariate distributions of two groups differ, the difference is mixed with confounding.

```r

library(dplyr)
library(gtsummary)
library(marginaleffects)

tableBaseline <- plotData %>%
  tbl_summary(by = treatment,
    include = c(elevation, slope, soilPh, cover)) %>%
  add_overall()

effectTreatment <- avg_comparisons(
  modelCover,
  variables = list(treatment = "pairwise"),
  re.form = NA)
```

Report effect sizes and intervals in the table, report the plain-language difference in the text, and state the estimand clearly, so that a reviewer's question can be answered.
