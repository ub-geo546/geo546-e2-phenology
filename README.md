# GEO546 Exercise 2: Is spring arriving earlier?

In this lab you use USA National Phenology Network (USA-NPN) observations to test
whether a plant's spring events are shifting, and whether climate explains it. You
choose the species, place and years. GitHub Copilot helps with the code; the question,
the hypothesis and the interpretation are yours.

**You only edit one file: `e2-phenology.qmd`.**

## Get started (once)

1. Click **Use this template** (top right) > **Create a new repository**. Make it
   **Private** in your own account. Name it e.g. `e2-phenology-yourgroup`.
2. In your new repository, click **Code** > **Codespaces** > **Create codespace on main**.
   It opens VS Code in your browser with R, Quarto and Copilot ready (about a minute).
3. Sign in to Copilot if asked (bottom right). Open Copilot Chat with the chat icon.
4. Add your instructor as a collaborator: **Settings** > **Collaborators**.

## Each Friday

1. Open your codespace: **Code** > **Codespaces** > your codespace.
2. Open `e2-phenology.qmd` and work down the sections.
3. Save and commit your work at the end of class: Source Control icon (left) >
   type a message > **Commit** > **Sync changes**.
4. Stop the codespace when done (it stops by itself after 30 minutes idle).

| Friday | Sections |
| --- | --- |
| 1 | Header (your choices), 1 Hypothesis, 2 Prediction |
| 2 | 3 Data, 4 Onset, 5 Trend, 6 Mechanism, start 7 |
| 3 | 7 Interpretation, 8 Sanity checks, 9 AI log, 10 Submit |

## Choosing your question

Edit the `params:` block at the top of `e2-phenology.qmd`. Species and phenophase IDs
are listed in `reference/species.csv`. Your question must differ from the worked example.

## Worked example

`example/e2-example-sugar-maple.html` is a finished analysis of one question (sugar
maple leaf-out). Open it in your browser to see what a complete lab looks like. It is
one good way through, not the answer: your question and analysis will differ.

## Rules for Copilot

- Use Copilot in the grey chunks marked **COPILOT CHUNK**. Ask in small steps and ask it
  to explain each line.
- Write sections 1, 2, 7, 8 and 9 yourselves.
- Record your prompts and one Copilot mistake (or check) in section 9.

## If something goes wrong

- **The download fails or is very slow:** try fewer years or states. In class, set
  `offline: true` in the header to keep working with the example data, then switch back.
- **"Fill in your hypothesis":** that is on purpose. Finish section 1 first.
- **Anything else:** ask Copilot Chat to explain the error message, then ask us.

## Files

| Path | What it is |
| --- | --- |
| `e2-phenology.qmd` | **Your notebook. The only file you edit.** |
| `example/` | The worked example |
| `reference/species.csv` | Species and phenophase IDs |
| `R/helpers.R` | Functions the notebook uses (read-only) |
| `data/cache/` | Your downloads, saved so re-running is fast |
| `data/example/` | Saved example data for offline use |
| `.devcontainer/`, `.github/`, `tools/` | Setup for the codespace and the instructor |
