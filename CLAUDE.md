# CLAUDE.md

What's true now about this repo. History is in `LOG.md`; decisions are in `DECISIONS.md`.

## Layout

| Path | What it is |
|---|---|
| `natsec-wiki/` | The national security legislation wiki and study guide (version 2). Quarto site built with R. |
| `natsec-wiki/CLAUDE_README.md` | Wiki schema, vocabularies, accuracy rules, watch list and statute inventory. **Read it before editing wiki data.** |
| `natsec-wiki/docs/` | The generated site, built locally and ignored by git. `publish` copies it to the `gh-pages` branch, which GitHub Pages serves. Never edit by hand. |
| `Open wiki.cmd` | Double-click to open the wiki locally: rebuilds if any source changed, then serves it and opens the browser. |
| `.site/` | Local git worktree of the `gh-pages` branch, written by `publish`. Ignored; never edit by hand. |
| `natsec-wiki/.published` | Publish record written by `publish`; a change to it on main starts the Pages workflow. |
| `.github/workflows/pages.yml` | Deploys the `gh-pages` branch to https://rickmorgan2.github.io/NatSecLaw/ when `natsec-wiki/.published` changes on main (D-001). |
| `LOG.md`, `DECISIONS.md` | Session log (newest first) and decision record. Written by the `close-up-shop` skill. |
| `.claude/skills/close-up-shop/` | End-of-session skill: `/close-up-shop`. |
| `natsec-wiki/parked/members/` | The Crow and Jacobs member lenses, off the site for now (D-017); its README says how to restore them. |
| `natsec-wiki/parked/reports/` | A "Required reports" page for the fiscal 2026 NDAA, built but not yet on the site (D-033); its README says how to restore it. |
| `CO-06/`, `archive/` | Local only, gitignored (D-008). `archive/natsec-wiki-v1/` is version 1, frozen; do not edit. |

## Run and publish

From `natsec-wiki/`:

- `Rscript R/deploy.R open` (or double-click `Open wiki.cmd` at the repo root) opens the wiki in a browser, rebuilding first if a source changed. `Rscript R/deploy.R` previews with live reload; `render` builds `docs/`; `check` renders and then tests every internal link and, with chromote, key pages at phone width; `serve` serves `docs/` at http://localhost:4321; `zip` writes a shareable zip.
- To publish: `Rscript R/deploy.R publish "what changed"` from main. It runs `check`, commits any source changes with the message, copies the build to the `gh-pages` branch (through a worktree at `.site/`), pushes, records the publish in `natsec-wiki/.published`, and waits until the site is live. `--dry-run` builds and stops. No R runs in CI. Publish's commit message is one line; to give the source commit a body or a co-author line, commit first, then run `publish` with no message.

## Working rules

- Commit or push only when the owner asks.
- Edit the sources of truth (`data/`, `R/`, `assets/`, `_includes/`, the top-level `.qmd` files), never the generated `statutes/`, `cases/`, `study/units/` or `docs/`.
- Never put the owner's email or other personal details in requests to outside services.
- A law this wiki shares with the foreign affairs wiki (`../foreign-affairs-wiki/`) has a full entry in each; a fix to its facts is made in both (D-022).
- End a work session with `/close-up-shop`.

## Gotchas

- On Windows, `serve` and `preview` hold `docs/` open, so stop them before `render` or `publish` (os error 32). `open` serves a temporary copy and does not block. A render that hits the lock has already deleted most of `docs/`, so the local site is blank until the next good render.
- A full render clears `docs/` before rebuilding it, so a render that fails partway leaves `docs/` incomplete. `publish` runs `check` first and stops if it fails.
- Version 1 is no longer published (D-037). It stays in `../archive/natsec-wiki-v1/`, local only; the next `publish` removes `v1/` from the live site.
- Congress.gov, gao.gov, loc.gov, and several agency sites refuse scripted requests (403); check those links by hand. The Federal Register API (`federalregister.gov/api/v1`) answers scripts, and so, as of December 2026, does uscode.house.gov, whose Code is newer than GovInfo's. That site is in a "temporary format": a section is at `uscode.house.gov/us/usc/t50/s1541/` and a chapter's contents at `us/usc/t50/chapter33.html`; the old `view.xhtml` links return 404. GovInfo answers scripts and hosts the U.S. Code, the Statutes at Large, public laws, and the bound U.S. Reports, so verify against it.
- On Windows, `Rscript -e` breaks when the code contains `|`; put test code in a file.
- After adding or changing a statute's `usc` cite, run `Rscript R/usc_links.R` from `natsec-wiki/` (it calls GovInfo), then open each new link in `data/usc_links.csv` and read its heading; the build stops if the file is stale (D-035). A link that redirects is not proof it lands on the right text.
- To confirm a bill's floor action or an enacted bill's text before GovInfo assigns a public law number, read `govinfo.gov/bulkdata/BILLSTATUS/119/hr/BILLSTATUS-119hr1520.xml` and `content/pkg/BILLS-119hr1520enr/html/BILLS-119hr1520enr.htm`. A full render takes about six minutes; do not edit sources while one runs.
- Quarto is not on the Git Bash PATH; `R/deploy.R` finds Positron's copy. To render one page for a quick look, run `"/c/Program Files/Positron/resources/app/quarto/bin/quarto.exe" render <file>` from `natsec-wiki/`.
- NDAA explanatory statements on GovInfo: a conference report is a `CRPT` package (HTML at `content/pkg/CRPT-<n>hrpt<m>/html/...`); a statement printed in the Congressional Record is a `CREC` granule. To find one, list the day's granules in `govinfo.gov/metadata/pkg/CREC-<date>/mods.xml`; material "published in Book II" is in the `pt2` granules. `govinfo.gov/link/statute/<vol>/<page>` opens a law at the page where a section begins.
- `check` tests only internal links. A Statutes at Large cite in a volume GovInfo hasn't posted (139 and 140 as of December 2026) needs a `stat_pdfs` row in `R/helpers.R`, or its link is dead; test GovInfo links with a separate script (HEAD request, 400 means dead).
- To test on a phone, use chromote device emulation, as the `check` mode does; desktop Chrome's window can't be made narrower than about 500px.
- For other browser tests, serve `docs/` from a separate process (`python -m http.server 4377 --bind 127.0.0.1 --directory docs`); servr running in the same R process as chromote stalls it. chromote's screenshot by selector can capture the wrong part of a long page; capture by page coordinates instead. For a graph, make the window tall enough and capture only what shows: capturing beyond the window blanks the vis.js canvas.
- The deploy step sometimes fails with "No artifacts named github-pages"; the workflow waits a minute and tries once more. If both fail, re-run the job from the Actions tab or publish again.
- `gh` is not installed. Read Actions run status from the public API: `curl -s "https://api.github.com/repos/rickmorgan2/NatSecLaw/actions/runs?per_page=3"`.
