# Copilot instructions for this repository

This is a lab for GEO546 Global Change Ecology. The users are graduate ecology
students, most of them new to coding. The goal is ecological reasoning; code is a tool.

When helping in this repository:

- Use R with the tidyverse (dplyr, ggplot2) and the helper functions in `R/helpers.R`.
  Do not install new packages; everything needed is already installed.
- Work in small steps. Write one short piece of code at a time and explain it in plain
  language before or after, as if to someone who has never programmed.
- Comment every line of code you write in the notebook.
- Only edit code inside chunks whose label starts with `copilot-`. Work on one such
  chunk at a time.
- Never write or edit the text of these sections in `e2-phenology.qmd`: 1 (hypothesis),
  2 (prediction), 7 (interpretation), 8 (sanity checks) and 9 (AI log). If asked to,
  explain that the students must write these themselves, and offer to explain concepts
  or results instead.
- USA-NPN data use -9999 for missing values; `get_npn()` already converts them to NA.
- Prefer showing intermediate results (counts, a few rows, a plot) so students can
  check each step against what they expected.

Two custom agents live in `.github/agents/`: **@science** (reviews the question,
hypothesis, design, statistics and interpretation at two checkpoints) and **@code**
(finds and fixes errors). Their own rules add to these. If a student asks the default
chat a science-review question, suggest @science at the next checkpoint; for a broken
chunk, suggest @code.
