# GEO546 Exercise 2: Is spring arriving earlier?

In this lab you use USA National Phenology Network (USA-NPN) observations to test
whether a plant's spring events are shifting, and whether climate explains it. You
choose the species, place and years. GitHub Copilot helps with the code; the question,
the hypothesis and the interpretation are yours.

**You only edit one file: `e2-phenology.qmd`.**

## Get started (once per group)

1. **One member** clicks **Fork** (top right) > **Create fork**, in their own account.
   Forks of this repository are **public**: other groups can see your work, and that is
   fine, because every group asks a different question.
2. In the fork: **Settings** > **Collaborators** > **Add people**. Add your teammates
   (each accepts the email invitation).
3. Each member, in the fork (not the course repository): **Code** > **Codespaces** >
   **Create codespace on main**. It opens VS Code in your browser with R, Quarto and
   Copilot ready (a few minutes the first time). Each member has their own codespace.
4. Sign in to Copilot if asked (bottom right). Open Copilot Chat with the chat icon.

**Names:** because the fork is public, put your names only in the notebook's
`author:` line, and only if you are comfortable with that. A group name is fine.

**Working together:** two people editing the same file at once will clash. Take turns
"driving" during class, or commit and push before the next person starts.

## Optional: run it on your own computer

Codespaces is the simplest way and is what we use in class. If you'd rather work
offline or on your own machine, the same setup runs locally. It works on Mac (Apple
Silicon or Intel) and Windows (Intel, AMD or ARM).

**One-time setup (about 20 minutes, plus a ~2 GB download):**

1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and start it.
   - Windows: accept the WSL 2 option when the installer asks, then restart.
   - Mac: choose the Apple Silicon or Intel download to match your Mac
     (Apple menu > About This Mac).
2. Install [VS Code](https://code.visualstudio.com/).
3. In VS Code, install the **Dev Containers** extension (Extensions icon, search
   "Dev Containers", by Microsoft).
4. Install [Git](https://git-scm.com/downloads) if you don't have it
   (Mac: run `git --version` in Terminal and accept the prompt).

**Open the lab:**

1. In VS Code: Command Palette (Ctrl/Cmd + Shift + P) > **Dev Containers: Clone
   Repository in Container Volume...** > paste your repository's URL.
2. The first time, VS Code downloads the course image (a few minutes). After that it
   opens in seconds.
3. Sign in to GitHub when asked, so Copilot works.

Your work lives inside Docker until you commit and push, so **commit and sync at the end
of every session**, just as in Codespaces.

**If it won't start:** check that Docker Desktop is running (whale icon), then run
**Dev Containers: Rebuild Container**. If it still fails, use Codespaces instead.

## Each Friday

1. Open your codespace: **Code** > **Codespaces** > your codespace.
2. Open `e2-phenology.qmd` and work down the sections.
3. **Save to GitHub every session:** Source Control icon (left) > type a message >
   **Commit** > **Sync changes**. Codespaces are deleted after a period of inactivity,
   and anything not pushed to GitHub is lost with them. Teammates then get your changes
   with **Sync changes** in their own codespace.
4. Stop the codespace when done (it stops by itself after 30 minutes idle).

### Seeing your rendered notebook

After **Quarto: Render** (Ctrl/Cmd+Shift+K) makes `e2-phenology.html`:

- **Easiest:** right-click `e2-phenology.html` in the file list and choose **Show Preview**.
- **Or in a browser tab:** open the **Ports** tab (bottom panel), find **Quarto preview**
  (port 4200), and click the globe icon. If you see "Not Found", add `/e2-phenology.html`
  to the end of the address. To start the preview yourself, run
  `quarto preview e2-phenology.qmd` in the Terminal.

| Friday | Sections |
| --- | --- |
| 1 | Header (your choices), 1 Hypothesis, 2 Prediction |
| 2 | 3 Data, 4 Onset, 5 Trend, 6 Mechanism, start 7 |
| 3 | 7 Interpretation, 8 Sanity checks, 9 AI log, 10 Submit |

## Choosing your question

Edit the `params:` block at the top of `e2-phenology.qmd`. Species and phenophase IDs
are listed in `reference/species.csv`. Your question must differ from the worked example.

## Worked example

`example/e2-example-sugar-maple.html` is a finished analysis of one question: are
warmer springs shortening the maple sugar season? It combines USA-NPN bud break with
daily Daymet weather (`get_daymet()` in `R/helpers.R`), which you may also use. Open it in your browser to see what a complete lab looks like. It is
one good way through, not the answer: your question and analysis will differ.

## Rules for Copilot

- Use Copilot in the grey chunks marked **COPILOT CHUNK**. Ask in small steps and ask it
  to explain each line.
- Write sections 1, 2, 7, 8 and 9 yourselves.
- Record your prompts and one Copilot mistake (or check) in section 9.

### The two course agents

In the Copilot Chat panel, open the agent dropdown (it says **Agent** or **Ask** by
default) and pick one of these. Switch back afterwards.

| Agent | Use it | How often |
|---|---|---|
| **science** | Reviews your question, hypothesis, design, stats and interpretation. It will not write them for you. | Twice per group: after sections 1-2, and before you submit. |
| **code** | Finds and fixes errors and makes the notebook run top to bottom. It edits code for you. | When you are stuck on an error. |

Ask once, with everything in one message: for **science** type "Checkpoint 1" or
"Checkpoint 2"; for **code**, paste the error. Each agent ends with a
"For your AI log" line: paste it into section 9.

Your Copilot Student plan has a monthly allowance. One review per checkpoint per group
is plenty; please don't re-ask for small rewordings.

## Getting updates from your instructor

If you are told the course repository has been updated:

1. On your fork's page on GitHub, click **Sync fork** > **Update branch**.
2. In your codespace, Source Control > **Sync changes** to pull the update.
3. If the update changed anything in `.devcontainer/`, rebuild: Command Palette
   (Ctrl/Cmd+Shift+P) > **Codespaces: Rebuild Container**. Push your own work first.

## Submitting

1. Run section 10 of the notebook and fix anything marked `[fix]`.
2. Render (**Quarto: Render**, Ctrl/Cmd+Shift+K). This makes `e2-phenology.html`, a
   single self-contained file with all plots inside.
3. In the file list, right-click `e2-phenology.qmd` > **Download**, and the same for
   `e2-phenology.html`.
4. Upload both files to UBLearns, with the link to your fork
   (`https://github.com/<username>/geo546-e2-phenology`). One submission per group.
5. Commit and push so the fork matches what you submitted.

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
