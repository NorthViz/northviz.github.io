# Reading Notes 1: Language Foundations, from Hands-On Programming with R to Advanced R

2027-01-01 · R / reading notes / language foundations

Two books approach the R language from opposite ends, and reading them together is more useful than reading either alone. Hands-On Programming with R builds intuition through small simulations: objects, vectors, lists, and data frames first, then subsetting, environments, programs, and loops. Advanced R then explains the machinery underneath the same ideas: names and values, copy-on-modify semantics, vector types, subsetting rules, functions, environments, and conditions.

The practical payoff is debugging. When a function returns something unexpected, the cause is usually one of a short list: a vector was recycled, a subset dropped a dimension, a factor carried unused levels, an argument was evaluated lazily in the wrong environment, or a generic function dispatched to a method the reader did not expect. S3 dispatch in particular explains why print and plot behave differently for different objects, and why that is a feature rather than magic.

Vectorisation belongs in the same lesson. Loops are not wrong, but in R the idiomatic unit of work is the whole vector, and functionals express iteration without bookkeeping. Performance work comes last: measure first, fix the algorithmic hot spot, and only then consider rewriting in C++.

```r

library(magrittr)

siteCover <- c(42, 57, 38, 61)
names(siteCover) <- c("north", "east", "south", "west")

highCover <- siteCover[siteCover > 50]

print(highCover)
```

Foundations are not a detour from applied work. They are what turns an error message from a wall into a signpost.
