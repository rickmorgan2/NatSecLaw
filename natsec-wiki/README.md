# U.S. National Security Legislation Wiki (version 2)

A Quarto website and study guide for congressional staff and interns: one wiki page per statute and per Supreme Court case, a twelve-unit curriculum, an interactive knowledge graph, a Who's who page, and a Sources page listing everything the wiki draws on. Every statute and case links to its official text.

Version 1 is archived unchanged in `../archive/natsec-wiki-v1/` and published under `v1/`.

## Run it locally

Requirements: R 4.1 or later and [Quarto](https://quarto.org) 1.4 or later. The copy of Quarto bundled with RStudio or Positron is enough; it does not need to be on your PATH. `R/deploy.R` finds Quarto and installs any missing R packages.

From this folder:

```bash
Rscript R/deploy.R open     # open in a browser, rebuilding first if a source changed
Rscript R/deploy.R          # render, then serve at http://localhost:4321 with live reload
Rscript R/deploy.R render   # build the static site into docs/
Rscript R/deploy.R serve    # serve the existing docs/ as static files, no rebuild
Rscript R/deploy.R zip      # render, then write natsec-wiki-site.zip for offline sharing
Rscript R/deploy.R publish "what changed"   # check, commit, publish, wait until live
```

From RStudio or Positron, `source("R/deploy.R")` runs the preview; set `options(deploy.mode = "render")` first for another mode. Set `QUARTO_PATH` to force a specific Quarto binary, or `WIKI_PORT` to change the port.

Stop `serve` before running `render`: on Windows the server holds `docs/` open and Quarto cannot replace it.

Full-text search needs a server, so it does not work when `docs/index.html` is opened straight from disk (for example from the zip). Everything else does. The site makes no network requests, so it works offline; links to official sources need a connection.

## Host it on GitHub Pages

On Windows you can also double-click `Open wiki.cmd` at the repo root, which runs the `open` mode.

The built site is not kept on main. `Rscript R/deploy.R publish` copies the `docs/` you built locally, including `docs/v1`, to the `gh-pages` branch, and the workflow `.github/workflows/pages.yml` at the repo root deploys that branch. No R runs on GitHub.

One-time setup: on github.com open the repository's Settings, then Pages, and under "Build and deployment" set Source to "GitHub Actions". The site is then live at `https://rickmorgan2.github.io/NatSecLaw/`. Pages on a private repository needs a paid GitHub plan; on a free account the repository must be public.

To update the site: edit files in `data/`, look at the result with `Rscript R/deploy.R open`, then run `Rscript R/deploy.R publish "what changed"` from main. It checks the build, commits your changes, publishes, and waits until the site is live. `--dry-run` shows what would change without committing or pushing. The workflow can also be started by hand from the Actions tab.

A GitHub Pages site is public even when it is built from a private repository, unless the account is on an Enterprise plan with private Pages. Keep the "independent reference" notices in place.

## How it is organized

| Path | What it is |
|---|---|
| `data/statutes/*.yml` | All statute content, one entry per statute, in files grouped by domain. Each entry has a `layer`. |
| `data/edges.csv` | The knowledge graph. One row per relationship. |
| `data/study/units.yml` | The study guide's units. |
| `data/reference_sources.csv`, `data/research_sources.csv` | General references, and sources consulted for this edition. |
| `R/helpers.R` | Data loading, vocabularies, layers, eras, colors, official link builders. |
| `R/build_pages.R` | Validates the data, writes the statute, member, and unit pages, the site data, and the manifests. Quarto runs it before every render. |
| `R/post_render.R` | Copies the archived version 1 into `docs/v1` after a full render. |
| `R/deploy.R` | Local runner: finds Quarto, installs packages, then opens, previews, renders, serves, checks, zips, or publishes the site. |
| `R/publish.R` | The `publish` mode: check, commit, copy the build to `gh-pages`, push, and wait for the deploy. |
| `assets/graph.js` | The knowledge graph's controls (domain focus, layered view, linked table). |
| `_includes/site.html` | Site-wide script: the "Current law only" switch, historic link marks, study progress. |
| `statutes/*.qmd`, `cases/*.qmd`, `study/units/*.qmd` | Generated pages. Do not edit by hand. |
| `parked/members/` | The Crow and Jacobs member lenses, off the site for now (D-017); see its README to restore them. |
| `study/index.qmd`, `study/flashcards.qmd`, `study/timeline.qmd`, `study/glossary.qmd` | Study guide pages. |
| `index.qmd`, `graph.qmd`, `title10-title50.qmd`, `orders-statements.qmd`, `sources.qmd`, `manifest.qmd`, `about.qmd` | Top-level pages. |
| `docs/` | Generated site, ignored by git. `publish` copies it to the `gh-pages` branch, which GitHub Pages serves. |
| `styles.scss` | Theme. Domain colors here must match `R/helpers.R`. |
| `CLAUDE_README.md` | Context file for working on the project in a Claude session. |

## Add or change content

All content lives in `data/`. The pages in `statutes/`, `cases/`, and `study/units/` are generated and should not be edited by hand.

1. Add or edit a statute in one of the files in `data/statutes/` (copy an existing entry to get the fields right, including `layer`), a case in `data/cases.yml`, or a Who's who entry in `data/institutions.yml`.
2. Add rows to `data/edges.csv` for a statute's connections. A program with a `funding` field needs a matching `funded_by` row.
3. Add the entry to a unit in `data/study/units.yml`.
4. Run `Rscript R/deploy.R check`. The build stops with a named error if an ID, domain, layer, status, relationship, or `[[wiki link]]` is not recognized, and the check then tests every internal link.
5. Look at the result with `Rscript R/deploy.R open`, then publish from main with `Rscript R/deploy.R publish "what changed"`.

A statute whose `status_note` ends with "Check current status." appears on the Laws in flux page.

## Accuracy

Summaries were drafted with Claude and reviewed on November 10, 2026. Recent status changes were checked against current reporting. The civilian harm entries were checked against the GovInfo text of the U.S. Code and bill numbers against GovInfo bill status records. Other citations and section numbers were not each checked against the primary text. Every source link was requested on November 10, 2026: GovInfo, House, and other links resolved; Congress.gov refuses automated requests, so its links follow its documented URL pattern but were not fetched. Verify before citing. Not legal advice.
