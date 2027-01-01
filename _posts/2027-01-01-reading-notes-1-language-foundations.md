---
layout: post
title: "Reading Notes 1: Language Foundations, from Hands-On Programming with R to Advanced R"
date: 2027-01-01
tags: [R, reading notes, language foundations]
description: "Vectors, subsetting, copy-on-modify semantics, environments, and S3 dispatch: the language foundations that make R code predictable."
permalink: /posts/2027-01-01-reading-notes-1-language-foundations.html
---

This is the first of four reading notes, followed by the [data workflow](/posts/2027-01-01-reading-notes-2-data-workflow.html), [visualisation and communication](/posts/2027-01-01-reading-notes-3-visualisation-communication.html), and [code style and reproducibility](/posts/2027-01-01-reading-notes-4-style-reproducibility.html). Most confusing R behaviour comes from a few language rules acting as designed: recycling, dimension dropping, copy-on-modify semantics, lazy evaluation, and S3 dispatch. *Hands-On Programming with R* builds intuition through simulations; *Advanced R* explains the machinery underneath.

## Vectors first, scalars second

R has no separate scalar type in everyday use. A single number is a numeric vector of length one, and arithmetic is vectorised by default. Adding a constant to a vector adds it to every element; comparing a vector with a threshold returns a logical vector of the same length. This is why whole-column operations feel natural in R, and why loops are often unnecessary. The unit of work is the vector, not the element.

The companion rule is recycling: in an operation between vectors of different lengths, the shorter is repeated to match the longer. Recycling a single value is intended, and repeating three calibration offsets across twelve quadrats can be intended too. It becomes a bug when lengths are arithmetically compatible but scientifically unrelated, or when a length warning is ignored. Make intentional recycling visible with `rep()`, and check lengths before combining measurements.

```r

library(magrittr)

set.seed(20270101)
quadratCover <- round(runif(12, min = 20, max = 85))
blockOffset <- c(-2, 0, 3)
adjustedCover <- quadratCover + rep(blockOffset, times = 4)
highCover <- adjustedCover[adjustedCover > 60]

print(adjustedCover)
print(highCover)
print(length(highCover))
```

Read the output in parts. `adjustedCover` still has twelve values because the offset was repeated deliberately. `highCover` is shorter because a logical index keeps only `TRUE` positions, so its length is data-dependent. That distinction prevents a silent error: filtering observations for a summary, then binding the filtered vector back onto the unfiltered table as if no rows had been removed.

![Vector recycling and vectorisation in a quadrat cover example](/assets/figures/reading-notes-1-1.svg)

*Figure 1. Vectorised arithmetic and deliberate recycling: a three-value block offset is repeated across twelve quadrats, then a logical index selects high-cover values. The shorter result is a feature of filtering, not a missing-data accident.*

## Names, values, and copy-on-modify

*Advanced R* starts from a distinction that sounds abstract until it saves an analysis: a name is a binding to a value, not a box that owns a private copy. After `coverCopy <- quadratCover`, both names refer to the same object. R does not copy immediately. It copies when one of the bindings is modified, so changing `coverCopy[1]` leaves `quadratCover` untouched. This copy-on-modify behaviour gives R the safety of value semantics without paying for a copy at every assignment.

This matters for memory, reasoning, and exceptions. Large matrices and model objects can be assigned and passed to functions without duplication until modified. A function that changes its local copy does not rewrite the caller's data, so results must be returned and assigned; many "my change did not stick" problems are this rule working correctly. Environments and R6 objects, by contrast, have reference semantics and do change in place. Knowing the default makes the exception recognisable.

```r

library(magrittr)

siteCover <- c(north = 42, east = 57, south = 38, west = 61)
revisedCover <- siteCover
revisedCover["east"] <- 55

print(siteCover)
print(revisedCover)
print(identical(siteCover, revisedCover))
```

Here `siteCover` still reports 57 for the east site after the revision, while `revisedCover` reports 55. The two objects were shared until the moment of modification. In a field-data workflow, that behaviour supports a clean pattern: keep the imported measurements under one name, derive corrected versions under new names, and let the script show the provenance of every change. Overwriting the raw object destroys that audit trail even when the arithmetic is right.

## Subsetting is a language of its own

Subsetting takes many forms: positive integers keep positions, negative integers exclude them, logical vectors keep `TRUE` positions, character vectors match names, and an empty index keeps everything. For data frames the comma matters. `surveyData[1]` selects the first column as a data frame, `surveyData[1, ]` the first row, while `surveyData[[1]]` and `surveyData$cover` extract the column as a vector. Single brackets preserve structure; double brackets extract contents.

Dimension dropping is the sharpest edge. `surveyData[, "cover"]` returns a vector by default, convenient at the console but hazardous in a pipeline expecting a table; `drop = FALSE` keeps the data frame shape. Logical indexing has its own trap: an `NA` in the index produces an `NA` result rather than quietly dropping the unknown case. That is honest, since unknown is not `FALSE`, but missing measurements must then be handled explicitly.

![Copy-on-modify and subsetting dimensions](/assets/figures/reading-notes-1-2.svg)

*Figure 2. Two foundation rules in one view: modifying a copied binding leaves the original unchanged, and single-bracket, double-bracket, and drop-controlled subsets return different shapes from the same table.*

Attributes explain objects that look like separate types. A matrix is a vector with a `dim` attribute, filled column by column. A factor is integer codes plus `levels`, so `as.numeric()` on a factor returns codes, not displayed values. A date is a numeric count with a class. Checking `typeof()`, `class()`, and `attributes()` together identifies an object faster than trusting its printed form.

## Functions, environments, and lazy evaluation

A function combines formal arguments, a body, and its defining environment. When called, it runs in a new environment whose parent is where it was defined, not where it was called: lexical scoping. This enables closures, but also a classic bug: a helper that secretly uses a global object works in one session and fails in a fresh one. Pass inputs as arguments and test in a clean session.

Arguments are promises, evaluated when first used, in the caller's environment, then cached. Lazy evaluation allows defaults derived from the data and lets functions skip unneeded arguments. It also means errors in unused arguments may never surface, and a date-based default is evaluated at call time. Explicit arguments and early input checks make the behaviour work for the analyst.

S3 dispatch completes the picture. Objects carry a class attribute, generic functions such as `print()`, `summary()`, and `plot()` look for a method named for that class, and the first matching method runs. That is why a fitted model, a data frame, and a date print differently without any of them being magic. When output looks strange, the productive questions are concrete: what is the class, which method was dispatched, and what structure does that method assume? `methods()` and the class attribute answer those questions directly.

## Performance, in the right order

Vectorisation is also the first performance tool: whole-vector operations hand looping to compiled code, while growing an object by repeated concatenation copies it again and again. Loops remain legitimate for simulation and sequential state; preallocate results, move invariant work outside, and use functionals such as the `map` family for independent iterations. Measure first, fix the algorithmic hot spot, and consider compiled code only after profiling.

The practical checklist from these two books is short. Inspect structure before trusting printout. Make recycling intentional. Keep raw and derived objects under different names. Decide whether a subset should preserve shape or extract contents. Pass function inputs explicitly and rerun in a fresh session. Ask which S3 method ran. Those habits are the foundation for the workflow in [Reading Notes 2](/posts/2027-01-01-reading-notes-2-data-workflow.html), where the same rules reappear inside import, tidying, and transformation.

## References

- Grolemund, G. (2014). *Hands-On Programming with R*. O'Reilly Media. Online edition: <https://rstudio-education.github.io/hopr/>
- Wickham, H. (2019). *Advanced R* (2nd ed.). CRC Press. Online edition: <https://adv-r.hadley.nz/>
