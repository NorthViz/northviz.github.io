---
layout: post
title: "Community Composition as Star Plots: CompStellation and the Blind Spot of Ordination"
date: 2027-01-01
tags: [R, community ecology, ordination, ggplot2, vegan]
description: "CompStellation draws taxon relative abundances and multi-axis ordination centres as star plots, exposing group separation that a two-axis NMDS or PCoA plot can hide."
permalink: /posts/2027-01-01-compstellation.html
---

Ask an ecologist to show how community composition differs between treatments and you will usually get an ordination scatterplot: NMDS or PCoA, first two axes, points coloured by group. It is a good default and a quiet trap. The first two axes are chosen because they capture the most variation overall, not because they separate your groups. If the treatment signal sits mainly on the third or fourth axis, the two-axis plot shows an undifferentiated tangle, and the honest conclusion "no visible separation" is really "no separation in the two dimensions I happened to look at".

CompStellation, a ggplot2-based package built on phyloseq, attacks that blind spot with star plots (radar plots). It has two main views. `plot_taxa_star()` shows the relative abundance of the dominant taxa in each group, one spoke per taxon. `plot_ordi_star()` runs an ordination — Bray–Curtis PCoA by default — and plots each group's centre across the first several axes as spokes, so five axes can be read at once instead of two. Around those sit core-microbiome tools (`coreselect()`, `plot_core_matrix()`, `plot_concordant_core()`) and an experimental iris view that rings an ordination star with per-sample composition.

## A grassland quadrat example

Take a small simulated grassland experiment: 36 quadrats under control, nitrogen addition, and grazing, with cover counts for six common genera. Fertilisation favours fast grasses, grazing favours rosette species, and the control sits between. The data are a wide table — one row per quadrat, one column per taxon — which is the vegan-style layout most plant ecologists already have.

```r

library(CompStellation)
library(magrittr)

set.seed(2027)

treatmentLevels <- c("Control", "Nitrogen", "Grazed")
taxaNames <- c("Festuca", "Poa", "Carex", "Trifolium", "Plantago", "Achillea")
meanCover <- rbind(
  c(28, 18, 16, 10, 8, 9),
  c(16, 38, 8, 4, 5, 6),
  c(20, 12, 14, 12, 22, 10))

communityTable <- data.frame(
  sampleId = paste0("Q", 1:36),
  treatment = rep(treatmentLevels, each = 12),
  Festuca = rpois(36, rep(meanCover[, 1], each = 12)),
  Poa = rpois(36, rep(meanCover[, 2], each = 12)),
  Carex = rpois(36, rep(meanCover[, 3], each = 12)),
  Trifolium = rpois(36, rep(meanCover[, 4], each = 12)),
  Plantago = rpois(36, rep(meanCover[, 5], each = 12)),
  Achillea = rpois(36, rep(meanCover[, 6], each = 12)))

taxaPlot <- plot_taxa_star(
  physeq = communityTable,
  group_var = "treatment",
  samplecolumn = "sampleId",
  taxa_rank = "Species",
  taxa_names = taxaNames,
  error_bar = "SE")

print(taxaPlot)
```

A note on the two figures in this post: they were rendered with ggplot2 as faithful replicas of the CompStellation star layout, because the phyloseq dependency could not be installed on the build server. The code above is the package code to run locally; the data, group means, and spoke order are identical.

![Taxon star plots by treatment: one panel each for control, nitrogen, and grazed quadrats, with spokes for the relative abundance of Festuca, Poa, Carex, Trifolium, Plantago, and Achillea. The nitrogen panel extends furthest on the Poa spoke and the grazed panel on the Plantago spoke.](/assets/figures/compstellation-1.svg)

Note the input: `plot_taxa_star()` is the one function that accepts a wide data frame directly, with the grouping column named by `group_var` and the sample identifier by `samplecolumn`. Every other function expects a phyloseq object, which the next step handles. If `taxa_names` is omitted, the four most abundant taxa are chosen automatically (up to eight can be shown), with the remainder pooled into an "Other" spoke. Group values are the mean of per-sample relative abundances, which is not the same as the relative abundance of pooled counts — the former weights quadrats equally, and for quadrat data that is usually what you want. The error bars here are standard errors around that mean; `error_bar = "IQR"` instead shows the interquartile range around the median. Those describe different things, precision versus spread, and the plot title records which was used.

The reading is immediate: nitrogen quadrats are dominated by Poa at the expense of Carex and Trifolium, grazed quadrats shift towards Plantago, and the control is comparatively even. A stacked bar chart would show the same numbers, but the star layout puts each taxon on its own axis with a common radial scale, which makes "which taxa drive the difference between these two groups" a spoke-by-spoke comparison rather than a segment-height hunt.

## Seeing past the first two axes

For the ordination view, convert the wide table to phyloseq first, then plot group centres across five PCoA axes. I also run the matching PERMANOVA, for reasons explained below.

```r

communityObject <- vegan_to_phyloseq(
  df = communityTable,
  sample_col = "sampleId",
  taxa_rank = "Species")

ordiPlot <- plot_ordi_star(
  physeq = communityObject,
  group_var = "treatment",
  distance = "bray",
  n_axes = 5,
  view_type = "together")

print(ordiPlot)

communityMatrix <- communityTable[, taxaNames] %>% as.matrix()

testResult <- vegan::adonis2(
  communityMatrix ~ treatment,
  data = communityTable,
  method = "bray",
  permutations = 999)

print(testResult)
```

![Ordination star plot with all three treatments overlaid: each polygon is a treatment group's centre on the first five Bray-Curtis PCoA axes, one spoke per axis, showing separation spread across several axes rather than concentrated on the first two.](/assets/figures/compstellation-2.svg)

Each polygon is one group's centre; individual quadrats are not drawn, and no taxonomic information is carried. What the figure adds over the usual scatterplot is the shape of the separation. If two groups differ mainly on axis 1, their polygons pull apart on that spoke and overlap elsewhere. If the difference is spread over axes 2 to 5 — the case a two-axis plot would miss — several spokes separate at once. A precomputed ordination can be passed through `ord`, which is the route to take for Aitchison distances or CLR-transformed Euclidean ordinations when the data are compositional sequencing counts rather than cover values; Bray–Curtis, the default, does not account for compositionality.

## How to read these plots without fooling yourself

The package documentation is unusually frank about its own pitfalls, and they deserve repeating. The radial axis of the ordination star is offset: ordination scores are negative as well as positive, so every axis is shifted by a constant to make radii plottable. Radius is therefore not proportional to the score, and radii are not comparable between axes; read the tick labels, which show the original unshifted values. Polygon area depends on the order of the spokes, so a bigger-looking polygon means nothing — compare spoke by spoke only. The same caution applies to the taxon star, where the spokes are compositional: relative abundances sum to one, so a rise in Poa mechanically depresses every other spoke even if their absolute cover never changed. In the simulated data that is exactly what fertilisation does, and the figure alone cannot distinguish absolute decline from dilution.

Most importantly, these plots are descriptive. They do not test whether groups differ, which is why the code above pairs the ordination star with `vegan::adonis2()` on the same Bray–Curtis distances. Let the star plot reveal where the structure sits; let the test carry the claim. Two further cautions apply to the core-microbiome functions. Presence is judged on counts by default, so with uneven sequencing depth the "core" partly measures effort; rarefy first, or use relative abundance with a non-zero threshold. And in `coreselect()`, `percent_samples` accepts either a proportion or a percentage, with a bare `1` meaning 100 percent — pass `0.01` if you mean one percent.

## When not to use it

If your question is about individual samples — outliers, gradients, dispersion within groups — a star plot of group centres hides exactly what you need, and the ordinary ordination scatterplot remains the right tool. With many groups the overlaid polygons become spaghetti; the faceted `view_type = "separate"` helps, but beyond a handful of groups a table of centres or a constrained ordination will serve better. And if the first two axes already carry the separation cleanly, the star adds decoration, not information. The package also depends on phyloseq from Bioconductor, so installation is heavier than a pure CRAN package; the bundled `cassiopea_ps` jellyfish 16S dataset is a convenient way to try the functions before wiring up your own data.

Used where it fits, though, the division of labour is clean: taxon stars for "what is each group made of", ordination stars for "where do groups sit across all the axes that matter", and a permutation test for "is the difference real". The two-axis scatterplot keeps its job — it just stops being the only witness.

## References

- CompStellation on CRAN: <https://cran.r-project.org/package=CompStellation>
- vegan on CRAN: <https://cran.r-project.org/package=vegan>
- Anderson, M. J. (2001). A new method for non-parametric multivariate analysis of variance. *Austral Ecology*, 26(1), 32–46. <https://doi.org/10.1111/j.1442-9993.2001.01070.pp.x>
- McMurdie, P. J., & Holmes, S. (2013). phyloseq: an R package for reproducible interactive analysis and graphics of microbiome census data. *PLoS ONE*, 8(4), e61217. <https://doi.org/10.1371/journal.pone.0061217>
