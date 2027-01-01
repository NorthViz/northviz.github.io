# Community Composition as Star Plots: CompStellation and the Blind Spot of Ordination

2027-01-01 · R / community ecology / ordination

Reading only the first two axes of an NMDS or PCoA ordination is a habit, and it is also a blind spot. If the separation between groups falls on the third or fourth axis, the two-axis plot shows nothing but a tangle.

The ordination star plot in CompStellation spreads each group centroid across several axes as spokes, so multiple axes can be read at once. The taxon star plot instead shows the relative-abundance composition of the dominant taxa in each group, and a wide table can be passed in directly.

Three rules govern how these plots should be read. The radial axes are shifted, so radius is not proportional to the score; read the raw values from the tick marks. Polygon area changes with the order of the spokes, so compare spoke by spoke only. And the plot is descriptive: any claim about differences between groups should be paired with a test such as adonis2.

```r

library(CompStellation)
library(magrittr)

taxaPlot <- plot_taxa_star(
  communityTable,
  group = "treatment")

print(taxaPlot)
```

A plant community quadrat table can go through the usual vegan-style wide-table route. Let the star plot reveal the structure and the test support the conclusion; do not confuse the two jobs.
