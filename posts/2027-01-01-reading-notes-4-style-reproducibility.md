# Reading Notes 4: Code Style and Reproducibility, the Google and tidyverse Guides

2027-01-01 · R / reading notes / code style

The Google R style guide and the tidyverse style guide agree on most points, because the Google guide is built on the tidyverse one. The shared core is simple: consistent naming, spaces around operators, short lines, one clear purpose per file, and formatting that a tool can enforce. Where they differ, the difference is usually a matter of house convention rather than correctness, which is precisely why a project should pick one convention and apply it everywhere.

Style is not decoration. Consistent formatting makes diffs readable, makes review focus on logic instead of layout, and makes it obvious when a line has been edited by hand. Formatters such as styler can apply the rules automatically, and linters such as lintr can flag what formatting alone cannot catch. Both should be run before code is shared, not after a reviewer complains.

Reproducibility completes the picture. Scripts and projects, rather than a saved workspace, define the state of an analysis; package versions are recorded with session information; and asking for help works best with a minimal reproducible example and the full error message. Code written this way can be rerun by someone else, on another machine, months later, and produce the same figure.

```r

library(magrittr)

sessionInfo()

coverSummary <- plotData %>%
  arrange(desc(meanCover))

print(coverSummary)
```

Style rules are cheap to adopt early and expensive to retrofit. The same is true of reproducibility.
