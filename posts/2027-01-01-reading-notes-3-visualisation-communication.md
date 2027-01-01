# Reading Notes 3: Visualisation and Communication, from ggplot2 Layers to Reports

2027-01-01 · R / reading notes / visualisation

The visualisation chapters of R for Data Science and the applied chapters of R for the Rest of Us complement each other. The first explains the grammar: data, aesthetic mappings, geometric objects, scales, facets, and themes are separate layers that can be adjusted independently. The second shows what to do with that grammar in practice: custom themes, maps with geospatial data, effective tables, and reports that update when the data do.

Exploratory and communicative graphics have opposite defaults. Exploration favours many quick plots, default scales, and tolerance for clutter, because the reader is the analyst. Communication favours one claim per figure, titles that state the conclusion, axis labels with units, readable legends, and deliberate export size and resolution. Confusing the two modes is the most common reason a correct analysis produces an unreadable figure.

Parameterised reporting closes the loop. One Quarto or R Markdown template, rendered with different parameters for each site, group, or region, produces a consistent set of reports in which figures, tables, and numbers in the text all come from the same source. When the data are corrected, every output is regenerated rather than patched by hand.

```r

library(ggplot2)
library(magrittr)

coverPlot <- ggplot(plotData, aes(x = treatment, y = meanCover)) +
  geom_col(width = 0.6) +
  labs(
    title = "Mean cover is highest under the fertilised treatment",
    x = "Treatment",
    y = "Mean cover (%)") +
  theme_minimal(base_size = 12)

print(coverPlot)
```

Layers make a figure adjustable; a stated conclusion makes it readable; parameterised reports make it maintainable.
