# CLAUDE_README: U.S. National Security Legislation Wiki (version 2)

Paste or attach this file at the start of a Claude session to work on this project. It describes what the project is, how the data is structured, and the rules to follow when extending it.

## What this project is

A Quarto website, rendered with R, hosted locally or on GitHub Pages, that works as a wiki, study guide, and knowledge graph of U.S. national security statutes and the foreign policy laws they connect to. It has these parts:

- A wiki: one page per statute, each linked to its official text on GovInfo. Program authorities (FMF, IMET, and others) are statute entries with a funding section.
- Court cases: one page per Supreme Court decision, linked to the official opinion and to the statutes it decided.
- A Who's who page of committees, agencies, and courts, each linked to the laws behind it.
- A study guide: an authority stack (every statute placed in a layer), twelve ordered units with reading paths, case readings, key terms, Issues for Congress, and review questions, plus flashcards with spaced review, a timeline, and a glossary.
- A knowledge graph: typed, directed relationships between statutes, drawn with visNetwork, with topic focus, a layered view, and a table that follows the selection. Every graph computes its layout once and then holds still (D-027). Each statute page also draws its own graph of the law and its direct connections, with a link into the full graph.
- Member lenses for Rep. Jason Crow (CO-06) and Rep. Sara Jacobs (CA-51) are parked in `parked/members/` and off the site for now (D-017).
- A Sources page listing every source, with official government sources marked.
- A site-wide "Current law only" switch that hides repealed and superseded laws.

Version 1 (one anonymized member lens, Cornell links) is archived in `../archive/natsec-wiki-v1/`, local only, and is not published (D-037). Do not edit the archive.

The owner is a data scientist with a PhD in political science and a background in conflict and stability analysis.

## Audience and tone

The readers are congressional staff in personal and committee offices, members, and interns (D-010 in `../DECISIONS.md`). Use one register that serves both:

- Neutral and nonpartisan, in the manner of a Congressional Research Service product. Describe positions and attribute them; never argue one.
- Bottom line first: the first sentence of a summary says what the law does. Cases are the exception: they show the question before the Court, then the holding (D-018).
- Precise citations a staffer can draft from: section numbers, U.S. Code cites, public law numbers, Statutes at Large pages.
- Plain words and short sentences. Define terms of art on first use in the study guide; statute and case pages may assume the vocabulary but link to it where they can.
- Third person on statute and case pages; "you" only in study guide instructions.
- Practical hooks for staff where they exist: committees of jurisdiction, the usual legislative vehicle, reporting requirements, sunsets, and what to check before relying on a point.
- No references to a study group or friends; say "readers," "staff," or "interns."

## Architecture

All content is data. Pages are generated.

```
data/statutes/*.yml         content, one entry per statute (source of truth)
data/edges.csv              graph edges (source of truth)
parked/members/             member lenses, off the site for now (D-017); its README says how to restore them
data/study/units.yml        study units (source of truth)
data/cases.yml              Supreme Court cases (source of truth)
data/institutions.yml       Who's who entries (source of truth)
data/glossary.yml           glossary terms not tied to a unit, such as the NDAA terms (source of truth)
data/topics.yml             what each topic covers and the units that teach it, for the home page (source of truth)
data/changes.yml            later laws that enacted, amended, extended, restated, repealed, or superseded an entry (source of truth)
data/objections.yml         NDAA signing-statement objections and what happened next, for objections.qmd (source of truth; a pilot, D-032)
data/ndaa_acts.yml          the defense authorization acts that changes.yml cites: bill, public law, Stat, date, explanatory statement, and a one-sentence summary (highlights)
data/text_links.csv         readable text for laws whose official copy is a scan, and the page where a law begins inside a big act
data/usc_links.csv          where each part of a `usc` cite links: a section, or the whole chapter or subchapter for a range
                            or "et seq." cite. Written by R/usc_links.R; rows marked `hand` are kept (D-035)
data/reference_sources.csv  general sources
data/research_sources.csv   sources consulted for the current edition
R/helpers.R                 loaders, vocabularies, layers, eras, colors, official link builders, mini_graph()
R/build_pages.R             validates data; writes statutes/*.qmd, cases/*.qmd, study/units/*.qmd,
                            _includes/wiki-data.html, and the manifest and source CSVs
R/deploy.R                  local runner: Rscript R/deploy.R [open|preview|render|serve|zip|check|publish]
R/publish.R                 the publish mode: check, commit, copy the build to the gh-pages branch, push, wait for the deploy
R/check_site.R              `check` mode: internal links, and phone width and JS errors with chromote
R/usc_links.R               run by hand after adding or changing a `usc` cite: asks GovInfo where each section sits and
                            rewrites data/usc_links.csv. The build stops if the file does not match the cites
assets/graph.js             controller for the main graph (inlined by graph.qmd)
assets/statute-table.js     filters, sorting, and URL state for the statute list (inlined into statutes/index.qmd)
assets/statute-graph.js     draws each statute page's own graph from the JSON R/build_pages.R writes into the page
assets/vis/                 vis-network.min.js, vendored from the visNetwork R package, for the statute-page graphs
_includes/site.html         site-wide JS: current-law switch, historic link marks, reading progress
statutes/*.qmd              GENERATED, never edit; statutes/index.qmd is the filterable statute list
study/units/*.qmd           GENERATED from units.yml
cases/*.qmd                 GENERATED from cases.yml, including cases/index.qmd
data/manifest_*.csv, data/all_sources.csv   GENERATED (manifest_cases.csv lists the cases)
index.qmd (home: section cards and what each topic covers) graph.qmd ndaa.qmd ndaa-history.qmd objections.qmd in-flux.qmd title10-title50.qmd orders-statements.qmd whos-who.qmd sources.qmd manifest.qmd about.qmd   top-level pages
study/index.qmd flashcards.qmd timeline.qmd glossary.qmd                     study pages
docs/                       GENERATED site; ignored by git, published to the gh-pages branch by `deploy.R publish`
styles.scss                 theme; topic colors must match R/helpers.R
_quarto.yml                 project config; execute-dir is the project root, so every page can source R/helpers.R
```

To change content, edit YAML or CSV and render. To change behavior, edit the R, qmd, or JS files.

## Statute entry schema

```yaml
- id: wpr-1973                 # lowercase, hyphens, usually shortname-year; never change once set
  title: War Powers Resolution # full official or common title
  short: War Powers Resolution # graph label, about 25 characters or fewer
  year: 1973                   # year enacted (integer)
  enacted: "1973-11-07"        # optional ISO date, quoted
  topics: [use-of-force]      # one or more topic keys (below), lead topic first
  layer: framework             # one of the layer keys below
  public_law: "93-148"         # optional, "congress-number", quoted
  stat: "87 Stat. 555"         # optional Statutes at Large cite; first page of the law where possible
  fr: "46 Fed. Reg. 59941"     # executive orders only: the Federal Register cite, required for layer: order
  usc: "50 U.S.C. 1541-1550"   # optional U.S. Code cite as displayed
  usc_path: "50/1541"          # optional, title/section for the GovInfo U.S. Code link
  usc_titles: [10]             # optional, extra U.S. Code titles not visible in the usc cite
  status: in-force             # one of the status keys below
  status_note: >-              # one to three sentences on current legal status
    ...
  summary: >-                  # two to four sentences: what the law does. The first ~90 characters
    ...                        # become the card and tooltip text, so lead with substance.
  provisions:                  # three to six items, each a double-quoted string
    - "Sec. 3: ..."
  significance: >-             # why it matters and how it connects; use [[id]] links here
    ...
  tags: [war powers, reporting]
  checked: "2026-11-24"        # optional ISO date the entry was last checked; defaults to wiki_reviewed in R/helpers.R
  funding:                     # optional, for program authorities
    account: "Foreign Military Financing Program"
    where: "Title IV (International Security Assistance)"   # optional
    act: sfops-approps-annual  # optional wiki id of the appropriations act; needs a funded_by edge
    agency: "the State Department, which ..."               # written lowercase; the page capitalizes it
    committees: "authorizing, House Foreign Affairs and ...; appropriations, ..."
    note: "Optional sentence."
  signing:                     # optional: the President's signing statement, only where it speaks to
    text: "Signing the act on ..., President ... wrote that ..."   # something on this page; neutral, one or two sentences
    url: "https://www.govinfo.gov/content/pkg/DCPD-.../html/....htm"
  sources:                     # optional; official (.gov) sources first where they exist
    - label: "Publisher, 'Title' (date)"
      url: "https://..."
```

`[[id]]` wiki links work in `summary`, `significance`, and `provisions`. Do not give a program's yearly funding level, which goes stale with each appropriations act (D-011). Amounts written into the statute itself are fine: caps, thresholds, and sums a law appropriates directly, as the CHIPS and Science Act did (D-038).

Every statute needs at least one of `public_law`, `stat`, `usc`, or `usc_path` so that it gets an official link, or else official sources under `sources`.

## Layers

`layer` places a statute in the authority stack. The keys are editorial judgments, documented in `layer_desc` in `R/helpers.R`:

| key | meaning |
|---|---|
| `constitution` | The constitutional clauses. |
| `framework` | Standing laws that create institutions or general procedures other laws plug into (NSA 1947, WPR, NEA, IEEPA, FISA, FAA, AECA). |
| `authorizing` | Laws aimed at a particular conflict, country, program, or problem, usually working through a framework statute (AUMFs, country sanctions acts, program statutes, the NDAA and the two annual appropriations series). |
| `provision` | Single sections that grant a narrow authority, impose a condition, or require a report (127e, 2808, Leahy, the civilian harm sections, program authorities such as FMF and IMET, recurring appropriations provisions such as Sec. 7008). |
| `order` | Executive orders. A short list: only those that carry out a law here, or cover a subject no statute does. Never write that a law depends on an order; an order draws its power from the Constitution or a statute. A new order also goes in the table on `orders-statements.qmd`. Nine so far. They live in `data/statutes/11_executive_orders.yml` and use the statute schema with `fr` in place of `public_law` and `stat`; their pages say they are not statutes, and the counts on the site leave them out of "statutes". |
| `code` | The four U.S. Code title overview pages. |

## Official links

`R/helpers.R` builds them from citations; do not hand-write these URLs in statute entries.

Link each document once per page. On statute pages the bar under the title holds the lead topic, status, and layer badges, then the citations: "Enacted" (public law and Statutes at Large cite, one link to the enacted text) and "Codified" (the U.S. Code cite, each part linked to its section or chapter). Case pages link the opinion there the same way. Pages carry no Quarto `categories`, so no second row of chips. The Sources section says the official text is linked at the top and lists only the other sources. The site-wide Sources page still lists every official link.

- Public law text: `https://www.govinfo.gov/link/plaw/{congress}/public/{number}`, 104th Congress onward.
- Statutes at Large: `https://www.govinfo.gov/link/statute/{volume}/{page}`. GovInfo covers every volume from 1789. Volumes with a letter (70A) or hyphenated pages fall back to the volume page.
- U.S. Code: each part of a `usc` cite has its own link in `data/usc_links.csv` (D-035). A single section opens that section; a range ("50 U.S.C. 1541-1550") or an "et seq." cite opens the GovInfo page that holds the whole chapter, subchapter, or part, so the reader gets every section. After adding or changing a `usc` cite, run `Rscript R/usc_links.R`, then read the new rows: for "et seq." the script picks the chapter, which is sometimes too wide (set a `hand` row for a subchapter or one section) or wrong for a whole-title cite (point it at the title's contents). Open each new link and check its heading: a section number can lead to a renumbered stub (10 U.S.C. 251 did until December 15, 2026) and a wrong title number to an unrelated chapter. A statute with no row, or with `usc_path` and no `usc`, still links `https://www.govinfo.gov/link/uscode/{title}/{section}?link-type=html`. A bare title goes to the title's contents. GovInfo's Code runs a year or more behind, so a section from a recent law may not be there (the link service returns 400). Until it is, give the cite a `hand` row in `data/usc_links.csv` that links the House's Code, as `coins-2025` and `graham-sanctions-2026` do (`https://uscode.house.gov/us/usc/t50/chapter55-subchapterIV.html`); that site is in a temporary format, so recheck those links.
- Federal Register (executive orders): `https://www.govinfo.gov/link/fr/{volume}/{page}`, from `fr`.
- Readable text, beside the official copy. GovInfo's pre-1995 laws are scanned, and the bar marks them "Enacted (scan)". For a law since 1995 the build links GovInfo's web page (`content/pkg/PLAW-{c}publ{n}/html/...htm`) and jumps to the page where the law begins, using the page markers in that text (`#:~:text=Page%20139%20STAT.%201920`); change cards do the same. For older laws, `data/text_links.csv` lists a source: a House Legislative Counsel compilation of the act as amended (GovInfo `COMPS`, which is not an official edition), a whole chapter of the U.S. Code on GovInfo (`USCODE-2024-...`; update the year when a new edition is out), or a transcription at the National Archives or Wikisource. A row with only a `page` sets where a law begins inside a big act. With no source listed, the bar labels the Code link "Codified (readable text)". A pre-1995 law with neither a listed source nor a Code cite has only the scan; that includes most of the older changing laws added December 14, 2026 (D-034), for which no readable text has been listed yet.
- Dead pages: GovInfo's link service cannot open Statutes at Large volumes it has not posted (139 and 140 as of December 2026) or some pages inside Goldwater-Nichols. `stat_pdfs` in `R/helpers.R` sends those cites to the right page of a PDF. Add a row for each new law in an unposted volume, with the Stat page printed on page 1 of its PDF (a cover page shifts it by one, as in Pub. L. 119-60); drop rows once the volume is posted. Hand-written source URLs into an unposted volume must use the same PDF-page form, not `link/statute`. Rows for Pub. L. 119-75 and 119-103 were missing until December 14, 2026, which left every volume 140 link from those laws dead.
- Bills on member pages: `bill: {congress: 118, type: hr, number: 6517}` in an initiative builds a Congress.gov link. Types: hr, s, hres, sres, hjres, sjres, hconres, sconres.

- Court opinions: `https://www.govinfo.gov/content/pkg/USREPORTS-{volume}/pdf/USREPORTS-{volume}-{page}.pdf`, built from a `citation` like "343 U.S. 579". Decisions not yet in a bound volume (cited "607 U.S. ___") take the Supreme Court slip opinion URL in `opinion`.

Any URL on a .gov or .mil host counts as official on the Sources page. Congress.gov, uscode.house.gov, gao.gov, loc.gov, and several agency sites (defense.gov, dni.gov, nsa.gov, dsca.mil) refuse scripted requests, so automated link checks report 403 or 404 for them; check those by hand. supremecourt.gov answers only to a full browser user agent.

## Member lenses (parked)

The lenses are off the site (D-017); their files are in `parked/members/`, and the build skips member pages while `data/members/` is empty. The schema and rules below apply if they return.

Each file in `data/members/` has `slug`, `name`, `short`, `district`, `seat`, `party`, `as_of`, `background`, `profile_sources`, then `committees`, `initiatives`, and `equities` (district interests), and a `gaps` list. Every item has an `id`, a `short` label for the graph, a `statutes` list of wiki IDs, and a `source` with `label` and `url`. Committees also carry `name`, `role`, `jurisdiction`, and `code_titles`; initiatives carry `title`, `date`, `kind`, `summary`, and optionally `bill`. The build fails if a listed statute ID does not exist. Record items shared by both members use the same `id` in both files, which is how the comparison page finds them.

Rules:

1. Every claim about a member needs a public source in the same item. Prefer the member's official House site, Congress.gov, GovInfo, and the House Clerk; then established news outlets.
2. Describe, do not evaluate. No praise, criticism, or prediction. Use neutral wording for contested events and attribute characterizations to whoever made them, in quotation marks.
3. Do not invent bill numbers, vote counts, cosponsors, or outcomes. Verify bill numbers against GovInfo BILLSTATUS data (`https://www.govinfo.gov/bulkdata/BILLSTATUS/{congress}/{type}/BILLSTATUS-{congress}{type}{number}.xml`). If something was not verified, say so in the summary.
4. Search for current committee assignments and recent legislation before editing; these change with each Congress. Assignments for the 120th Congress were not yet announced on November 10, 2026.
5. Keep the notice that each lens is independent and not affiliated with the member's office.
6. Members are named in version 2 (the owner reversed the version 1 rule on November 10, 2026).

## Signing-statement objections

`data/objections.yml` feeds `objections.qmd` (D-032). Its header comment gives the fields. `statements` lists every section a statement names, grouped by the reason the statement gives; `followups` covers the few sections with a public record of what happened.

1. Quote the statement for its reasons. Read each section in the public law before saying what it requires, and work out deadlines from the law.
2. An objection is not a refusal, and not a cause. "No public record" is not "not done": the public reports portal leaves out reports to the Armed Services, Appropriations, Intelligence, and Foreign Affairs or Foreign Relations committees (Pub. L. 117-263, sec. 7242).
3. "Not carried out" needs an official source that says so. Give the administration's side too.
4. A statement that objects to part of a law with a page also gets a `signing` note there.
5. Use examples from both parties. Date every follow-up (`checked`), and recheck them with the watch list.

## Changes by later laws

`data/changes.yml` records what later laws did to each entry; `R/build_pages.R` shows the records on the changed law's page ("Changes by later laws"), on the changing law's page ("Changes it made to other laws"), and, for NDAAs, by act on `ndaa-history.qmd`, where each record is a card: what the law is, what changed, how it got in, and (worked out from the records) what has happened to it since. Each statute page's section opens with a line saying it lists the main changes, not every amendment, and linking GovInfo's U.S. Code, whose notes list them all (`changes_scope()`). Each record has `statute` (the changed entry), `by` (the changing law's wiki id; `ndaa-annual` for a defense authorization), `section`, `stat` (the Statutes at Large page where the section begins, which links to that page), `action` (`enacted`, `amended`, `extended`, `codified`, `restated`, `repealed`, `superseded`, `clarified`), and `what` (one or two sentences; `[[id]]` links work). An NDAA record also has `fy`, a key in `data/ndaa_acts.yml`, and `route` (`house`, `senate`, `both`, `final`) with a `route_note` saying what the explanatory statement records. A record may add `signing` and `signing_url`: one neutral sentence on what the President's signing statement said about that change, linked to GovInfo. Signing statements never get pages; a note about a whole act goes in the entry's own `signing` field.

A changing law with no page here is named in the record instead: `law` (its name, worded to follow "by the"), `public_law` if it has a number, and `date` (ISO) in place of `by`. The card prints the name and number and links the Statutes at Large page. The build stops if the law does have a page (a page for one of its sections, such as `pko-551`, does not count).

Rules, enforced by the build where they can be:

1. A superseded or repealed entry needs a `superseded` or `repealed` record naming the law that did it; the notice at the top of its page names that law.
2. A record must say what matters about the later law for this entry, not only the narrowest textual change. Lead with the main effect, then the sections. When the later law's main effect came through provisions that had moved elsewhere, say so: the defense organization provisions of the National Security Act moved into Title 10 in 1956 and 1962, so the Goldwater-Nichols record on that page explains the Title 10 rewrite before its two changes to the 1947 act. The text shows on both laws' pages, so name the acts rather than writing "this act". Avoid records that say only "revised the requirements"; read the section and say what it did.
3. Where an entry's status note or provisions say it was amended or extended by a later law, there should be a record for it, so the cards and the status note tell the same story.
4. If an entry was changed by a later law, describe the change and name the law in a record, and add that law as an entry if it is not one already (the owner's rule, D-024). Since December 14, 2026 every changing law has a page (D-034, reversing the named-only `law` records of D-030); use `by` for new records. NDAAs are covered by `ndaa-annual` and the acts in `ndaa_acts.yml`. The build lists public laws cited in entry text that are not entries; treat that list as a to-do list. Short-term extensions by continuing resolutions are recorded under the `continuing-resolutions` series page (D-034); other short-term extensions, such as stopgaps for Section 702, are recorded the same way under their own law.
5. Every record with a `by` needs an edge between it and `statute` in `edges.csv`, except a code title page that restated the law.
6. Verify each NDAA record against the act's GovInfo text (section and Stat page) and the explanatory statement's entry for the section (route). The statement is a conference report (CRPT) in some years and a Congressional Record insertion (CREC) in others; `ndaa_acts.yml` links each one.
7. Verify every other record too. The amendment notes in GovInfo's U.S. Code say what each law changed and cite its section and page; the law itself (GovInfo's public law text since 1995, the Statutes at Large PDF before, whose text `pdftotext` can read) confirms it. Read both before writing `what`. GovInfo's Code stops at the 2024 edition, so check newer acts directly.

## Court cases

Each entry in `data/cases.yml` has `id` (shortname-year), `name`, `short` (graph label, short enough not to collide in the layered view), `citation` ("343 U.S. 579", or "607 U.S. ___" with `opinion` set), `year`, `decided` (ISO date), `vote`, `topics` (lead first, as for statutes), `question` (a "Whether ..." clause, shown first on the case page, the cases index, unit cards, flashcards, the graph, and the timeline; D-018), `holding` (lead with the result), `significance`, optional `response` (how Congress responded) and `standing` (whether it is still good law), `wikipedia` (the English Wikipedia article, shown as secondary background reading), `statutes` (a list of `id` and `effect`, one sentence on what the case did to that statute), and `tags`. Verify the citation, date, vote, and holding against the opinion itself; quote dissents only as dissents.

## Who's who

Each entry in `data/institutions.yml` has `id` (the page anchor), `name`, `short`, `kind` (`committee`, `support`, `executive`, or `court`), `role` (one or two neutral sentences), `statutes` (laws in the wiki that create, empower, or oversee it; may be empty), and `source` (`label`, `url`), preferably the creating U.S. Code section on GovInfo or the body's official site. Statute pages list the entries that cite them under "Who's involved."

## Glossary and term popups

The glossary page, the term popups, and the flashcards read `load_glossary()`: unit key terms first, then `data/glossary.yml`. Every term has two texts. `definition` is one short sentence, 30 words at most (the build lists longer ones); the popups and the unit pages show it. `more` is two to four sentences on how the term works, with an example and why it matters; the glossary page and flashcards add it under the definition, and it may use `[[id]]` links. Give a link inside `more` its own text (`[[fms|fills it]]`) where the short name would read badly, such as inside parentheses. A term that two units list keeps its first definition (`merge_glossary()`). On statute, case, unit, study overview, NDAA, Title 10/50 and Who's who pages, `_includes/site.html` underlines the first use of each term (whole words, optional plural s, plus `aliases`) and shows its definition on hover, focus, or tap, linking to its anchor on the glossary page (`g-<slug>`). When a term appears twice, the first definition is used. Set `hover: false` on a term whose everyday sense would mislead (Authorization, Transfer, Finding, Obligation, Drawdown, Mark); it stays in the glossary. Links, headings, citation bars and definition lists are never marked.

## Study units

Each unit in `data/study/units.yml` has `id`, `number`, `title`, `question`, `overview` (two short paragraphs separated by a blank line: what the unit covers, then how the readings fit together), `objectives`, `core` (the reading path, in order), `notes` (a study note for each core reading, keyed by statute id: what to read in it and how it connects; the build stops if a note names a statute not in `core`), `further`, optional `cases` (case ids), optional `pages` (extra links, `href` relative to `study/units/`), `terms` (`term`, `definition`, `more`, optional `aliases` and `hover: false`; see Glossary and term popups), `questions` (`q`, `a`), and `issues` (Issues for Congress: `q`, `context`, and `sides`, two or more neutral statements of the main arguments, with no answer key). Overviews, notes, answers, contexts, and sides may use `[[id]]` links to statutes or cases. Notes and answers must be supported by the linked entries. A reading card shows the law's full summary, then its study note. The build lists any statute not in a unit; every statute should be in at least one.

## Hosting

`_quarto.yml` renders to `docs/`, which git ignores. The update cycle is: edit data, look at it with `Rscript R/deploy.R open`, then `Rscript R/deploy.R publish "what changed"` from main. Publish runs `check` (render, every internal link, key pages at phone width), commits the sources, copies the build to the `gh-pages` branch, pushes, and rewrites `natsec-wiki/.published`; that change on main starts `.github/workflows/pages.yml`, which deploys `gh-pages` (Source: GitHub Actions) and retries the deploy step once. A Pages site is public.

## Controlled vocabularies

Topic keys (D-026), in study-unit order: `foundations` (Constitution and the Code), `organization` (Defense organization), `use-of-force`, `purse`, `emergencies` (Emergency powers and sanctions), `intelligence`, `military-at-home`, `diplomacy-aid` (Diplomacy and foreign assistance), `arms-technology` (Arms transfers and nonproliferation), `economic-security` (Economic security and technology: the Defense Production Act, export controls, investment screening, the CHIPS laws, and the trade and tariff statutes; added December 15, 2026, D-038), `civilian-harm`. Each statute and case lists one or more, lead topic first. The lead is the subject of the law's main purpose, usually the unit where it is a core reading; add other topics where the law is also a core reading or substantially governs the subject. Most laws have none or one. The intelligence community's structure stays under `intelligence`, not `organization`.

Status keys: `in-force`, `partly-expired`, `lapsed`, `repealed`, `superseded`. The "Current law only" switch hides `repealed` and `superseded`.

Edge relations, read as "from RELATION to":

| relation | meaning |
|---|---|
| `amends` | from changed the text of to |
| `repeals` | from repealed to |
| `succeeds` | from took over the role of to |
| `relies_on` | from operates through authority in to |
| `constrains` | from limits how to may be used |
| `enacted_in` | from was passed as part of to |
| `part_of` | from is a section within the act to |
| `funded_by` | from's program is paid for by the appropriations act to |
| `related` | thematic or historical link, drawn undirected |
| `ruled_on` | a court case decided a question about the statute; built from `data/cases.yml`, never written in `edges.csv` |

`amends`, `relies_on`, `enacted_in`, `succeeds`, `part_of`, and `funded_by` are dependencies: they build each page's "Builds on" and "Built upon by" lists.

Adding a topic means editing `topic_labels`, `topic_short` (no commas), and `topic_colors` in `R/helpers.R` (check new colors with the data-viz palette validator), the `$topics` map and `$t-` color variables in `styles.scss`, `TOPIC_ORDER` and the legacy `?domain=` map in `assets/graph.js`, the legacy map in `assets/statute-table.js`, and `data/topics.yml`. Adding a status, layer, or relation means editing the vectors at the top of `R/helpers.R` and the tables in `about.qmd`; a layer also needs `LAYER_NAMES` in `assets/graph.js`, the case level in `graph.qmd`, and a `.stack-` color in `styles.scss`. A relation also needs a color in `relation_colors` that can be told apart from every other: the eight hues there pass the palette validator with `--pairs all`, court rulings are ink, and loose links are gray. `relation_key()` draws the legend's arrows for every graph, and `wikiGraphLines()` in `_includes/site.html` keeps graph lines about two pixels wide at any zoom, since thinner lines lose their color.

On the main graph a click picks a law and highlights what it connects to; Ctrl-click (or press and hold on a phone) adds another law's connections, but only if that law is already highlighted, so the picked laws (`state.picked` in `assets/graph.js`) always form one network.

## Generated markup gotchas

- Link to `graph.html?focus=<id>`, never `graph.qmd?focus=<id>`: Quarto does not convert a `.qmd` link that carries a query string.
- Raw HTML printed from a `results: asis` chunk gets wrapped in `<p>` by pandoc, which breaks flex and grid layouts. Wrap it in a fenced `{=html}` block, as `graph.qmd` does for its controls.

## Edges file

`data/edges.csv` has four columns: `from,to,relation,note`. The note is one sentence explaining the link, quoted. Both IDs must exist. Prefer the most specific relation; use `related` only when there is no legal dependency. Every statute should have at least one edge. Do not add edges from a statute to its code-title page; title membership is derived from the `usc` cite.

## Wiki links and generated markup

Inside statute `summary`, `significance`, and `provisions`; case `holding`, `significance`, `response`, and `standing`; and unit answers and Issues for Congress, write `[[id]]` to link to a statute or court case using its short name, or `[[id|custom text]]` to set the link text. The build stops if an id does not exist.

In generated tables and lists, a statute link marked `{.subj}` names the row's subject; the current-law switch hides that row when the statute is repealed or superseded. Elements with `data-statute="<id>"` are hidden the same way. Graphs built with `mini_graph()` or with `onRender(window.wikiWatchGraph)` hide historic nodes.

## Rules for accuracy

1. Never invent a citation, section number, date, or URL. If unsure, leave the optional field out and say so.
2. For anything that may have changed (sunsets, reauthorizations, repeals, court rulings, pending bills, program cuts), search for current status before writing, and record the source under `sources`.
3. State uncertainty in `status_note` in plain terms and end with "Check current status." when the law is in flux. That sentence is also what puts a statute on the Laws in flux page (`in-flux.qmd`).
4. Stay descriptive and neutral. Report what critics and supporters argue without taking a side.
5. Summaries are original prose. Do not paste statutory or article text.
6. Title 50 was renumbered in 2013. Use current section numbers.
7. Check provisions against the GovInfo U.S. Code text where possible; the source credit at the end of each section gives the public law, section, and Statutes at Large page.

## Writing style for entries

Plain declarative sentences. Lead with what the law does. No headings or markdown inside YAML strings other than wiki links. Avoid double quotes inside provision strings; use single quotes.

## Code conventions

The owner's R skill is high. Use the native pipe, namespace-qualified calls (`dplyr::mutate`), and concise line comments. Do not use en or em dashes as section breaks in code. Keep code simple.

## Typical requests and how to handle them

- "Add statute X": return a YAML entry (with `topics` and `layer`) for the file closest in subject, new rows for `edges.csv`, and the unit it belongs in. Check that every ID you reference exists in the inventory below.
- "Update the status of X": search first, then return the revised `status`, `status_note`, and `sources`.
- "Add a relationship": return the CSV row with a one-sentence note.
- "Add a member": member lenses are parked (D-017). To restore them, follow `parked/members/README.md`.
- "Add a program": add a `provision` entry for the authorizing section with a `funding` field, a `part_of` edge to its act, a `funded_by` edge to its appropriations series, and a place in a unit.
- "Add a case": add an entry to `data/cases.yml`, verified against the opinion; add it to a unit's `cases`; check that its `short` label fits the layered view.
- "Add a new page type or view": edit or add a `.qmd`; load data with `source("R/helpers.R")`, `load_statutes()`, `load_edges()`, `load_members()`, `load_units()`.

## Watch list as of December 15, 2026

The entries whose status notes end with "Check current status." are on the public Laws in flux page (`in-flux.qmd`); the 23 listed first were rechecked on December 9, 2026, and three entries added that day joined them. Recheck these first:

- `defense-approps-annual`, `sfops-approps-annual`, `sec8005-transfer`, `sec7008-coup`, `fmf`, `imet`, `pko-551`, `millennium-challenge-2003`, `continuing-resolutions`: fiscal year 2027 ran under Pub. L. 119-103 through December 11, 2026, and now under H.R. 1520, the Further Continuing Appropriations, Legislative Branch, Military Construction and Veterans Affairs, and Extensions Act, 2027, signed December 12, 2026, through March 19, 2027 (checked December 15 against the enrolled bill on GovInfo, `BILLS-119hr1520enr`, and its BILLSTATUS file). Its public law number was not on GovInfo on December 15 (laws were posted through 119-154); add the number, a Stat cite to its two change records, and a `stat_pdfs` row when it is.
- `dpa-1950`, `cisa-2015`: H.R. 1520, Division E, extended the DPA to September 30, 2027 (sec. 110) and CISA 2015 to March 19, 2027 (sec. 105); both checked against the enrolled bill and recorded in `changes.yml`. The fiscal 2027 defense bill (H.R. 11244) has its own DPA extension (sec. 10231).
- `ndaa-annual`: the FY2027 compromise is H.R. 11244, introduced December 8, 2026. The rule H. Res. 1691 failed December 10, 197 to 224 (BILLSTATUS); the Rules Committee reported H. Res. 1699 on December 14, and news reports say it failed December 15, 212 to 216 (not yet in BILLSTATUS). Neither chamber had passed the bill on December 15. It carries the Chip Security Act (Title CIII, Subtitle A), which would bear on `ecra-2018` and the CHIPS pages. When it is enacted, add the act to `data/ndaa_acts.yml` and its changes to wiki entries to `data/changes.yml` (with routes from its explanatory statement), update `ndaa-annual` and the fiscal 2027 section of `ndaa-history.qmd`, and update `usai-2016` (the Senate committee bill would authorize 750 million dollars for USAI).
- `fisa-amendments-2008`, `risaa-2024`, `fisa-1978`: Section 702 lapsed in mid-June 2026; no reauthorization enacted as of December 15. The House bill is H.R. 11245; its rule, H. Res. 1700, was reported December 14, and news reports say the December 15 vote was called off.
- `coins-2025` (added December 10, 2026): Treasury's proposed outbound investment rules were published October 26, 2026 (91 Fed. Reg. 67396) and comments closed December 7; no final rule as of December 10. The act calls for rules by about March 13, 2027. When they issue, update the status note and the Venezuela line in the provisions, and check whether GovInfo's Code has 50 U.S.C. 4581 to 4589 yet.
- The nine executive orders (`eo-12333`, `eo-13224`, `eo-13526`, `eo-13603`, `eo-13637`, `eo-13818`, `eo-13873`, `eo-14086`, `eo-14117`; all in force December 11, 2026): search the Federal Register for orders that amend or revoke them. Three rest on emergencies renewed each year: 13224 in September, 13818 in December, and 13873 (with 14117) in May. The emergency behind `eo-13818` runs to December 20, 2027 unless renewed.
- `objections.qmd` (added December 11, 2026): recheck every follow-up in `data/objections.yml`. The two "likely overdue" labels, and the Guantanamo, Europe, and South Korea entries, cite the fiscal 2027 compromise bill (its secs. 346, 1031 to 1034, 1056, 1222, and 1236), which was not law on December 11; update them when it passes or changes, and add its signing statement. In December 2026 the President threatened to withdraw troops from Europe and Asia if government funding lapsed (Stars and Stripes, December 9).
- `selective-service-1948`: automatic registration under Sec. 535 of Pub. L. 119-60 takes effect December 18, 2026 (checked against GovInfo). Confirm the final implementing rule.
- `wpr-1973`: H. Con. Res. 86 (Iran) adopted by both chambers June 23, 2026 (enrolled text on GovInfo); later joint resolutions failed in the Senate. Watch for how the executive branch responds and any further votes.
- `impoundment-1974`: second pocket rescission (about 810 million dollars) sent September 2026; GAO called it unlawful. Watch litigation.
- `alien-enemies-1798`: Fifth Circuit en banc dismissed as moot August 13, 2026; no later ruling found. Watch for a certiorari petition or a new invocation.
- `reserve-mobilization`: the government moved in February 2026 to dismiss Illinois's suit as moot. A report that the district court dismissed it in April 2026 was not confirmed.
- `farra-1998`: no final merits ruling on the USAID wind-down found.
- `civcas-policy-2018`, `cp-coe-2022`: the Inspector General report DOWIG-2026-084 (May 2026) could not be fetched (defense.gov refuses scripts); read it by hand and confirm the staffing figures. A Defense review of DoDI 3000.17 was due by December 2026; none found.
- `gfa-2019`: reauthorization bills H.R. 3005 and S. 2678 not enacted (not rechecked December 9).
- `learning-resources-2026`: tariff refund proceedings and the use of other tariff statutes, including Section 122 of the Trade Act of 1974 (not rechecked December 9).
- `parked/members/crow.yml` (parked): committee assignments for the 120th Congress; outcome of the July 22, 2026 House vote on the Iran resolution; sponsor role on the Space National Guard bill; bill numbers for the 2026 war powers resolutions.
- `parked/members/jacobs.yml` (parked): committee assignments for the 120th Congress; bill number for the Security Sector Governance Compacts Act; whether the Upholding Human Rights Abroad Act's Leahy vetting provision was enacted.

- `graham-sanctions-2026`, `russia-belarus-ntr-2022`, `fisa-reauth-2017` (added December 9, 2026): how the Russia sanctions and duties of the Graham act have been carried out; whether normal trade relations were restored for Russia or Belarus under Sec. 4 of the 2022 act; and the 2017 act's Section 702 changes, which lapsed with Title VII.

- `chips-2021`, `chips-science-2022`, `sec5949-chips-2022` (added December 15, 2026): the investment tax credit (26 U.S.C. 48D) closes to construction begun after December 31, 2026 unless extended (S. 5809, introduced November 19, 2026, not enacted); Commerce's incentive appropriations end with fiscal 2026; the FAR rule for Sec. 5949 was proposed February 17, 2026 (91 Fed. Reg. 7223) with no final rule; the ban takes effect December 23, 2027. Status facts on awards come from CRS R49031 (July 14, 2026), read on everycrsreport.com.
- `food-for-peace-1954` (added December 15, 2026): authority for new agreements runs through September 30, 2027 under the farm bill extension in H.R. 1520 (Division E, sec. 102; checked against the enrolled bill). The Agriculture Department runs Title II under a one-year interagency agreement of December 2025 (House Agriculture Committee paper); watch for the farm bill, which in the House version moves the program to USDA permanently, and for what follows the agreement.
- `graham-sanctions-2026`: Executive Order 14436 (October 16, 2026, 91 Fed. Reg. 66627) set the act's duties and waived them and most of its sanctions under Sec. 115. Watch for an end to the waiver.
- `selective-service-1948`: no proposed or final rule on automatic registration was in the Federal Register on December 15, 2026 (Federal Register API, agency selective-service-system).
- `pepfar-2003` (added December 14, 2026): time-limited requirements lapsed March 25, 2025; watch for a reauthorization.
- `build-act-2018` (added December 14, 2026): authorities run to December 31, 2031 under Sec. 8744 of the FY2026 NDAA.

Resolved December 9, 2026: `iran-sanctions-1996`, extended to December 31, 2031 by Sec. 201 of Pub. L. 119-111 (checked against GovInfo).

## Candidates not yet included

Laws that changed an entry but are not yet entries (rule 2 under "Changes by later laws"; the build prints the public-law part of this list on every render). Add each as an entry with a changes.yml record, or decide it stays a citation. Ten were added December 9, 2026 (the Global Magnitsky sunset repeal, the 2016 and 2026 Iran Sanctions Act extensions, the 2007 IEEPA penalties act, the Protect America Act, the 2012 and 2017 Section 702 reauthorizations, the Nuclear Non-Proliferation Act of 1978, and the 1920 and 1933 National Defense Act amendments). Eleven more were added December 10, 2026, each checked against GovInfo: the Non-Detention Act, Title 32 Sec. 502(f), the 1983 State Department authorization (War Powers expedited procedures and the National Endowment for Democracy), the 1985 Foreign Relations Authorization Act (emergencies end by joint resolution), the 1986 arms export joint resolution amendment, the Trade Act of 1974, the Foreign Sovereign Immunities Act, JASTA, CISADA, the CISA Act of 2018, and the Taiwan Enhanced Resilience Act. The COINS Act (`coins-2025`) was added later that day. Still open:

- None of the changing laws in `changes.yml` lacks a page: the five strongest were added December 11, 2026 and the other 68, with the 1921 resolution that repealed the Sedition Act, on December 14 (D-034). `nppa-1994` is one title of Pub. L. 103-236 (now also `fraa-1994`), so the build's check for laws that should use `by` skips that number.
- Laws named in prose that changed no entry and have no page, such as the War Crimes Act, the Foreign Service Act of 1946, the Ukraine Democracy Defense Lend-Lease Act of 2022, the Byrd Amendment (1971), the Clark Amendment, and the Statutory Pay-As-You-Go Act of 2010. Seven laws named in prose got pages on December 14 (D-034), including the Export Administration Act of 1979. The FY2011 NDAA (Pub. L. 111-383), cited on `orders-statements.qmd`, belongs in `ndaa_acts.yml` rather than on a page of its own.
- 31 laws showed no recorded change when last counted (December 10, 2026); a few, such as `caatsa-2017`, `cisada-2010`, and `millennium-challenge-2003`, have later amendments worth recording.
- Pub. L. 87-651 (1962), which moved the Defense Department organization provisions from the National Security Act into Title 10, is cited in the `nsa-1947` record that uses the Title 10 page as the changing law. It can stay a citation.
- FY2026 NDAA sections that bear on `goldwater-nichols-1986`, with no record yet: sec. 911 (removal of members of the Joint Chiefs and combatant commanders) and sec. 916 (limit on consolidating geographic combatant commands). Read both before recording them.
- The continuing resolution signed December 12, 2026: when GovInfo posts it, add its number and text to `continuing-resolutions`, records for its DPA and CISA 2015 extensions, and a `stat_pdfs` row. Earlier stopgaps that extended the DPA and CISA 2015 (2025 and early 2026) have no records yet.
- Cited for context, not changes: Pub. L. 119-28 (Rescissions Act of 2025), the appropriations acts Pub. L. 81-434, 87-329, and 97-377, and Pub. L. 86-149 (1959, the start of annual authorization). The Revised Statutes of 1874 and the Criminal Code of 1909 are mentioned as steps in restating the neutrality laws.

Court cases: Trump v. Hawaii (2018; needs an Immigration and Nationality Act entry), Trump v. Illinois (2025, emergency docket), Department of the Navy v. Egan (1988), New York Times Co. v. United States (1971), Haig v. Agee (1981), Ex parte Quirin (1942), Korematsu v. United States (1944). Executive orders not yet included: 14105 (outbound investment), left out because the COINS Act is taking over its program and `coins-2025` covers it; 11858 (CFIUS; status not checked); and the 2026 arms transfer order (14383), covered on `eo-13637`. The Federal Register's API (federalregister.gov/api/v1) answers scripts, and its `disposition_notes` field says what revoked or amended an order. DoDI 3000.17 remains a citation. Signing statements on the other NDAAs have not been checked.

Statutes:
Electronic Communications Privacy Act; Intelligence Identities Protection Act; 10 U.S.C. 130f (sensitive military operations notice; enacted by the FY2014 NDAA, which needs adding to `ndaa_acts.yml` with its explanatory statement first); the irregular warfare authority that began as Section 1202 of the FY2018 NDAA; Neutrality Acts of the 1930s; Arms Control and Disarmament Act; Titles 6 and 18 overview pages; Hong Kong and Uyghur human rights acts; North Korea and Venezuela sanctions statutes; African Growth and Opportunity Act.

## Current inventory

Use these IDs exactly. Regenerate this section from the data when entries change.

### Constitution and the Code (`foundations`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `constitution-war-powers` | U.S. Constitution: War and Foreign Affairs Powers | 1788 | constitution | in-force | use-of-force, military-at-home, purse |  |
| `title22-usc` | Title 22, U.S. Code: Foreign Relations and Intercourse | 1926 | code | in-force | diplomacy-aid | 22 |
| `title50-usc` | Title 50, U.S. Code: War and National Defense | 1926 | code | in-force | intelligence, emergencies | 50 |
| `title18-1948` | Act of June 25, 1948, Enacting Title 18, U.S. Code | 1948 | framework | in-force | intelligence | 18 |
| `title10-usc` | Title 10, U.S. Code: Armed Forces | 1956 | code | in-force | organization, use-of-force, military-at-home | 10 |
| `title32-usc` | Title 32, U.S. Code: National Guard | 1956 | code | in-force | military-at-home | 32 |

### Defense organization (`organization`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `nsa-1947` | National Security Act of 1947 | 1947 | framework | in-force | intelligence | 50 |
| `selective-service-1948` | Military Selective Service Act | 1948 | framework | partly-expired |  | 50 |
| `nsa-amendments-1949` | National Security Act Amendments of 1949 | 1949 | framework | in-force |  | 10 |
| `ucmj-1950` | Uniform Code of Military Justice | 1950 | framework | in-force | civilian-harm | 10 |
| `dod-reorg-1958` | Department of Defense Reorganization Act of 1958 | 1958 | framework | in-force |  | 10 |
| `ndaa-annual` | National Defense Authorization Act (annual series) | 1961 | authorizing | in-force | purse | 10, 50 |
| `goldwater-nichols-1986` | Goldwater-Nichols Department of Defense Reorganization Act of 1986 | 1986 | framework | in-force |  | 10 |
| `nunn-cohen-1986` | Nunn-Cohen Amendment | 1986 | framework | in-force |  | 10 |
| `cg-auth-2025` | Coast Guard Authorization Act of 2025 | 2025 | authorizing | in-force |  | 14 |

### Use of force (`use-of-force`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `declarations-of-war` | Declarations of War (1812-1942) | 1812 | authorizing | in-force | foundations |  |
| `unpa-1945` | United Nations Participation Act of 1945 | 1945 | framework | in-force | diplomacy-aid, emergencies | 22 |
| `unpa-amendments-1949` | Act of October 10, 1949 (United Nations Participation Act amendments) | 1949 | provision | in-force | diplomacy-aid | 22 |
| `tonkin-1964` | Gulf of Tonkin Resolution | 1964 | authorizing | repealed |  |  |
| `fms-amendments-1971` | An Act to Amend the Foreign Military Sales Act (1971) | 1971 | provision | in-force | arms-technology, purse | 22 |
| `non-detention-1971` | Non-Detention Act | 1971 | provision | in-force | emergencies | 18 |
| `wpr-1973` | War Powers Resolution | 1973 | framework | in-force |  | 50 |
| `aumf-gulf-1991` | Authorization for Use of Military Force Against Iraq Resolution (1991) | 1991 | authorizing | repealed |  | 50 |
| `aumf-2001` | Authorization for Use of Military Force (2001) | 2001 | authorizing | in-force |  | 50 |
| `aumf-iraq-2002` | Authorization for Use of Military Force Against Iraq Resolution of 2002 | 2002 | authorizing | repealed |  | 50 |
| `sec127e-2004` | Support of Special Operations to Combat Terrorism (10 U.S.C. 127e) | 2004 | provision | in-force | intelligence | 10 |
| `dta-2005` | Detainee Treatment Act of 2005 | 2005 | provision | in-force | civilian-harm | 10, 42 |
| `mil-commissions-2006` | Military Commissions Act of 2006 | 2006 | authorizing | in-force |  | 10 |
| `sec394-cyber-2018` | Military Cyber Operations Authority (10 U.S.C. 394-395) | 2018 | provision | in-force | intelligence | 10 |

### The power of the purse (`purse`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `antideficiency` | Antideficiency Act | 1905 | framework | in-force |  | 31 |
| `deficiency-1906` | Urgent Deficiency Appropriation Act of February 27, 1906 | 1906 | authorizing | lapsed |  |  |
| `defense-approps-annual` | Department of Defense Appropriations Act (annual series) | 1949 | authorizing | in-force |  | 10 |
| `general-approps-1951` | General Appropriation Act, 1951 | 1950 | authorizing | lapsed |  | 31 |
| `sfops-approps-annual` | State, Foreign Operations, and Related Programs Appropriations Act (annual series) | 1961 | authorizing | in-force | diplomacy-aid | 22 |
| `case-church-1973` | Case-Church Amendment and the 1973 Indochina Funding Cutoff | 1973 | provision | lapsed | use-of-force |  |
| `impoundment-1974` | Impoundment Control Act of 1974 | 1974 | framework | in-force |  | 2 |
| `title31-1982` | Act of September 13, 1982, Enacting Title 31, U.S. Code | 1982 | framework | in-force |  | 31 |
| `boland-1982` | Boland Amendments | 1982 | provision | lapsed | intelligence | 50 |
| `gramm-rudman-1987` | Balanced Budget and Emergency Deficit Control Reaffirmation Act of 1987 | 1987 | authorizing | partly-expired |  | 2 |
| `obra-1990` | Omnibus Budget Reconciliation Act of 1990 | 1990 | authorizing | partly-expired |  | 31 |
| `line-item-veto-1996` | Line Item Veto Act | 1996 | authorizing | lapsed |  | 2 |
| `consolidated-approps-2005` | Consolidated Appropriations Act, 2005 | 2004 | authorizing | in-force |  | 31 |
| `gefta-2019` | Government Employee Fair Treatment Act of 2019 | 2019 | provision | in-force |  | 31 |
| `reconciliation-2025` | 2025 Budget Reconciliation Act (One Big Beautiful Bill Act) | 2025 | authorizing | in-force | economic-security |  |
| `continuing-resolutions` | Continuing Appropriations Acts (continuing resolutions) | 2026 | authorizing | in-force |  |  |
| `sec7008-coup` | Coup Restriction (State-Foreign Operations Appropriations, Sec. 7008) | 2026 | provision | in-force | diplomacy-aid | 22 |
| `sec8005-transfer` | General Transfer Authority (Defense Appropriations Act, Sec. 8005) | 2026 | provision | in-force |  | 10 |

### Emergency powers and sanctions (`emergencies`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `alien-enemies-1798` | Alien Enemies Act of 1798 | 1798 | framework | in-force | foundations, use-of-force | 50 |
| `twea-1917` | Trading with the Enemy Act of 1917 | 1917 | framework | in-force |  | 50 |
| `alien-enemies-1918` | Act of April 16, 1918 (Alien Enemies Act extended to women) | 1918 | provision | in-force | use-of-force | 50 |
| `war-end-1921` | Joint Resolution of March 3, 1921, Ending Wartime Laws | 1921 | provision | lapsed | intelligence |  |
| `emergency-banking-1933` | Emergency Banking Act of 1933 | 1933 | authorizing | in-force |  | 50 |
| `nea-1976` | National Emergencies Act | 1976 | framework | in-force | use-of-force | 50 |
| `rhodesian-chrome-1977` | Act of March 18, 1977 (Rhodesian chrome) | 1977 | provision | lapsed | diplomacy-aid | 22 |
| `ieepa-1977` | International Emergency Economic Powers Act | 1977 | framework | in-force |  | 50 |
| `sec2808-milcon-1982` | Emergency Military Construction Authority (10 U.S.C. 2808) | 1982 | provision | in-force | purse, organization | 10 |
| `aedpa-1996` | Antiterrorism and Effective Death Penalty Act of 1996 | 1996 | authorizing | in-force |  | 8, 18 |
| `helms-burton-1996` | Cuban Liberty and Democratic Solidarity (LIBERTAD) Act of 1996 | 1996 | authorizing | in-force |  | 22 |
| `iran-sanctions-1996` | Iran Sanctions Act of 1996 | 1996 | authorizing | in-force |  | 50 |
| `eo-13224` | Executive Order 13224, Blocking Property and Prohibiting Transactions With Persons Who Commit, Threaten To Commit, or Support Terrorism | 2001 | order | in-force |  |  |
| `ifsa-2006` | Iran Freedom Support Act | 2006 | authorizing | in-force |  | 50 |
| `ieepa-enhancement-2007` | International Emergency Economic Powers Enhancement Act | 2007 | provision | in-force |  | 50 |
| `cisada-2010` | Comprehensive Iran Sanctions, Accountability, and Divestment Act of 2010 | 2010 | authorizing | in-force |  | 22 |
| `itrshra-2012` | Iran Threat Reduction and Syria Human Rights Act of 2012 | 2012 | authorizing | in-force |  | 22 |
| `magnitsky-2012` | Russia and Moldova Jackson-Vanik Repeal and Sergei Magnitsky Rule of Law Accountability Act of 2012 | 2012 | authorizing | in-force | civilian-harm | 22 |
| `inara-2015` | Iran Nuclear Agreement Review Act of 2015 | 2015 | authorizing | in-force | arms-technology | 42 |
| `glomag-2016` | Global Magnitsky Human Rights Accountability Act | 2016 | authorizing | in-force |  | 22 |
| `isa-extension-2016` | Iran Sanctions Extension Act | 2016 | provision | superseded |  | 50 |
| `caatsa-2017` | Countering America's Adversaries Through Sanctions Act | 2017 | authorizing | in-force |  | 22 |
| `eo-13818` | Executive Order 13818, Blocking the Property of Persons Involved in Serious Human Rights Abuse or Corruption | 2017 | order | in-force |  |  |
| `caesar-2019` | Caesar Syria Civilian Protection Act of 2019 | 2019 | authorizing | repealed |  | 22 |
| `russia-belarus-ntr-2022` | Suspending Normal Trade Relations with Russia and Belarus Act | 2022 | authorizing | in-force | economic-security |  |
| `graham-sanctions-2026` | Lindsey O. Graham Sanctioning Russia and Iran Act of 2026 | 2026 | authorizing | in-force |  | 22 |

### Intelligence and surveillance (`intelligence`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `espionage-1917` | Espionage Act of 1917 | 1917 | framework | in-force |  | 18 |
| `sedition-1918` | Sedition Act of 1918 | 1918 | provision | repealed |  |  |
| `fara-1938` | Foreign Agents Registration Act of 1938 | 1938 | framework | in-force | diplomacy-aid | 22 |
| `fara-amendments-1942` | Act of April 29, 1942 (Foreign Agents Registration Act amendments) | 1942 | provision | in-force | diplomacy-aid | 22 |
| `cia-act-1949` | Central Intelligence Agency Act of 1949 | 1949 | framework | in-force | purse | 50 |
| `comint-1950` | Act of May 13, 1950 (communications intelligence disclosure) | 1950 | provision | in-force |  | 18 |
| `internal-security-1950` | Internal Security Act of 1950 | 1950 | authorizing | partly-expired | emergencies | 50 |
| `title18-amendments-1951` | Act of October 31, 1951 (amendments to the U.S. Code) | 1951 | provision | in-force |  | 18 |
| `espionage-sabotage-1954` | Espionage and Sabotage Act of 1954 | 1954 | authorizing | in-force |  | 18 |
| `espionage-abroad-1961` | Act of October 4, 1961 (espionage laws extended abroad) | 1961 | provision | in-force |  | 18 |
| `fara-amendments-1966` | Act of July 4, 1966 (Foreign Agents Registration Act amendments) | 1966 | provision | in-force | diplomacy-aid | 22 |
| `hughes-ryan-1974` | Hughes-Ryan Amendment | 1974 | provision | superseded |  | 22 |
| `fisa-1978` | Foreign Intelligence Surveillance Act of 1978 | 1978 | framework | partly-expired |  | 50 |
| `cipa-1980` | Classified Information Procedures Act | 1980 | framework | in-force |  | 18 |
| `intel-oversight-1980` | Intelligence Oversight Act of 1980 | 1980 | framework | in-force |  | 50 |
| `eo-12333` | Executive Order 12333, United States Intelligence Activities | 1981 | order | in-force |  |  |
| `iaa-1990` | Intelligence Authorization Act, Fiscal Year 1990 | 1989 | authorizing | in-force |  | 50 |
| `iaa-1991` | Intelligence Authorization Act, Fiscal Year 1991 | 1991 | framework | in-force |  | 50 |
| `crime-act-1994` | Violent Crime Control and Law Enforcement Act of 1994 | 1994 | authorizing | partly-expired | emergencies | 18 |
| `lda-1995` | Lobbying Disclosure Act of 1995 | 1995 | authorizing | in-force | diplomacy-aid | 2 |
| `iaa-1997` | Intelligence Authorization Act for Fiscal Year 1997 | 1996 | authorizing | in-force |  | 50 |
| `iaa-2001` | Intelligence Authorization Act for Fiscal Year 2001 | 2000 | authorizing | in-force |  | 50 |
| `patriot-2001` | USA PATRIOT Act | 2001 | authorizing | partly-expired | emergencies | 18, 31, 50 |
| `hsa-2002` | Homeland Security Act of 2002 | 2002 | framework | in-force |  | 6 |
| `irtpa-2004` | Intelligence Reform and Terrorism Prevention Act of 2004 | 2004 | framework | in-force |  | 50 |
| `hloga-2007` | Honest Leadership and Open Government Act of 2007 | 2007 | authorizing | in-force | diplomacy-aid | 22 |
| `911-act-2007` | Implementing Recommendations of the 9/11 Commission Act of 2007 | 2007 | authorizing | in-force |  | 6 |
| `paa-2007` | Protect America Act of 2007 | 2007 | authorizing | superseded |  | 50 |
| `fisa-amendments-2008` | FISA Amendments Act of 2008 | 2008 | authorizing | lapsed |  | 50 |
| `eo-13526` | Executive Order 13526, Classified National Security Information | 2009 | order | in-force |  |  |
| `iaa-2010` | Intelligence Authorization Act for Fiscal Year 2010 | 2010 | authorizing | in-force |  | 50 |
| `fisa-reauth-2012` | FISA Amendments Act Reauthorization Act of 2012 | 2012 | provision | superseded |  |  |
| `iaa-2014` | Intelligence Authorization Act for Fiscal Year 2014 | 2014 | authorizing | in-force |  | 50 |
| `cisa-2015` | Cybersecurity Information Sharing Act of 2015 | 2015 | authorizing | partly-expired |  | 6 |
| `usa-freedom-2015` | USA FREEDOM Act of 2015 | 2015 | authorizing | partly-expired |  | 50 |
| `cisa-act-2018` | Cybersecurity and Infrastructure Security Agency Act of 2018 | 2018 | authorizing | in-force |  | 6 |
| `fisa-reauth-2017` | FISA Amendments Reauthorization Act of 2017 | 2018 | authorizing | partly-expired |  |  |
| `havana-2021` | Helping American Victims Afflicted by Neurological Attacks (HAVANA) Act of 2021 | 2021 | provision | in-force | diplomacy-aid | 50 |
| `eo-14086` | Executive Order 14086, Enhancing Safeguards for United States Signals Intelligence Activities | 2022 | order | in-force |  |  |
| `risaa-2024` | Reforming Intelligence and Securing America Act | 2024 | authorizing | lapsed |  | 50 |
| `iaa-2026` | Intelligence Authorization Act for Fiscal Year 2026 | 2025 | authorizing | in-force |  | 50 |

### The military at home (`military-at-home`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `militia-acts-1792` | Militia Acts of 1792 | 1792 | framework | superseded | foundations | 10 |
| `militia-act-1795` | Militia Act of 1795 | 1795 | framework | superseded |  |  |
| `insurrection-1807` | Insurrection Act | 1807 | framework | in-force |  | 10 |
| `posse-comitatus-1878` | Posse Comitatus Act | 1878 | framework | in-force |  | 10, 18 |
| `dick-act-1903` | Militia Act of 1903 (Dick Act) | 1903 | framework | superseded | organization | 32 |
| `national-defense-act-1916` | National Defense Act of 1916 | 1916 | framework | superseded | organization | 10, 32 |
| `nda-amendments-1920` | National Defense Act Amendments of 1920 | 1920 | framework | superseded | organization |  |
| `nda-amendments-1933` | National Defense Act Amendments of 1933 | 1933 | framework | superseded | organization |  |
| `reserve-mobilization` | Reserve and National Guard Mobilization Authorities | 1952 | framework | in-force | organization, use-of-force | 10 |
| `sec502f-guard` | National Guard Duty at Federal Request (32 U.S.C. 502(f)) | 1956 | provision | in-force | organization | 32 |
| `sec284-counterdrug-1990` | Defense Support for Counterdrug Activities (10 U.S.C. 284) | 1990 | provision | in-force |  | 10 |

### Diplomacy and foreign assistance (`diplomacy-aid`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `neutrality-1794` | Neutrality Act of 1794 | 1794 | framework | in-force | foundations | 18 |
| `logan-1799` | Logan Act | 1799 | provision | in-force | foundations | 18 |
| `neutrality-perm-1800` | Act of April 24, 1800 (Neutrality Act made permanent) | 1800 | provision | lapsed | foundations |  |
| `neutrality-1818` | Neutrality Act of 1818 | 1818 | framework | in-force | foundations | 18 |
| `smith-mundt-1948` | U.S. Information and Educational Exchange Act of 1948 (Smith-Mundt) | 1948 | framework | in-force |  | 22 |
| `mutual-security-1951` | Mutual Security Act of 1951 | 1951 | authorizing | superseded | arms-technology |  |
| `food-for-peace-1954` | Food for Peace Act (Agricultural Trade Development and Assistance Act of 1954) | 1954 | framework | in-force |  | 7 |
| `msa-1954` | Mutual Security Act of 1954 | 1954 | authorizing | superseded | arms-technology |  |
| `state-basic-1956` | State Department Basic Authorities Act of 1956 | 1956 | framework | in-force |  | 22 |
| `faa-1961` | Foreign Assistance Act of 1961 | 1961 | framework | in-force | arms-technology | 22 |
| `case-zablocki-1972` | Case-Zablocki Act | 1972 | provision | in-force | use-of-force | 1 |
| `fraa-1972` | Foreign Relations Authorization Act of 1972 | 1972 | authorizing | in-force |  | 22 |
| `faa-1973` | Foreign Assistance Act of 1973 | 1973 | authorizing | in-force |  | 22 |
| `faa-1974` | Foreign Assistance Act of 1974 | 1974 | authorizing | in-force | intelligence | 22 |
| `idfaa-1975` | International Development and Food Assistance Act of 1975 | 1975 | authorizing | in-force | civilian-harm | 22 |
| `fsia-1976` | Foreign Sovereign Immunities Act of 1976 | 1976 | framework | in-force | emergencies | 28 |
| `imet` | International Military Education and Training (Foreign Assistance Act, Sec. 541) | 1976 | provision | in-force |  | 22 |
| `isa-1978` | International Security Assistance Act of 1978 | 1978 | authorizing | in-force | arms-technology, civilian-harm | 22 |
| `pko-551` | Peacekeeping Operations (Foreign Assistance Act, Sec. 551) | 1978 | provision | in-force |  | 22 |
| `fsa-1980` | Foreign Service Act of 1980 | 1980 | framework | in-force |  | 22 |
| `foreign-missions-1982` | Foreign Missions Act (Department of State Authorization Act, Fiscal Years 1982 and 1983, Title II) | 1982 | authorizing | in-force | intelligence | 22 |
| `state-auth-1983` | Department of State Authorization Act, Fiscal Years 1984 and 1985 | 1983 | authorizing | in-force | use-of-force | 22, 50 |
| `combat-terrorism-1984` | 1984 Act to Combat International Terrorism | 1984 | authorizing | in-force | emergencies | 18, 22 |
| `fraa-1985` | Foreign Relations Authorization Act, Fiscal Years 1986 and 1987 | 1985 | authorizing | in-force | emergencies | 50 |
| `fers-1986` | Federal Employees' Retirement System Act of 1986 | 1986 | authorizing | in-force |  | 22 |
| `foreign-ops-approps-1990` | Foreign Operations, Export Financing, and Related Programs Appropriations Act, 1990 | 1989 | authorizing | in-force | purse | 22 |
| `foreign-ops-approps-1991` | Foreign Operations, Export Financing, and Related Programs Appropriations Act, 1991 | 1990 | authorizing | in-force | purse | 22 |
| `friendship-1993` | Act for Reform in Emerging New Democracies and Support and Help for Improved Partnership with Russia, Ukraine, and Other New Independent States (FRIENDSHIP Act) | 1993 | authorizing | in-force | intelligence |  |
| `fraa-1994` | Foreign Relations Authorization Act, Fiscal Years 1994 and 1995 | 1994 | authorizing | in-force | arms-technology | 22 |
| `foreign-ops-approps-1997` | Foreign Operations, Export Financing, and Related Programs Appropriations Act, 1997 | 1996 | authorizing | partly-expired | civilian-harm | 22 |
| `leahy-laws` | Leahy Laws | 1996 | provision | in-force | civilian-harm, arms-technology | 10, 22 |
| `foreign-ops-approps-1998` | Foreign Operations, Export Financing, and Related Programs Appropriations Act, 1998 | 1997 | authorizing | lapsed | civilian-harm |  |
| `farra-1998` | Foreign Affairs Reform and Restructuring Act of 1998 | 1998 | framework | in-force |  | 22 |
| `fraa-2000` | Admiral James W. Nance and Meg Donovan Foreign Relations Authorization Act, Fiscal Years 2000 and 2001 | 1999 | authorizing | in-force | arms-technology | 22 |
| `fraa-2003` | Foreign Relations Authorization Act, Fiscal Year 2003 | 2002 | authorizing | in-force | arms-technology | 22 |
| `pepfar-2003` | United States Leadership Against HIV/AIDS, Tuberculosis, and Malaria Act of 2003 | 2003 | authorizing | partly-expired |  | 22 |
| `millennium-challenge-2003` | Millennium Challenge Act of 2003 | 2004 | authorizing | in-force |  | 22 |
| `consolidated-approps-2008` | Consolidated Appropriations Act, 2008 | 2007 | authorizing | in-force | civilian-harm | 22 |
| `consolidated-approps-2012` | Consolidated Appropriations Act, 2012 | 2011 | authorizing | in-force | civilian-harm | 22 |
| `state-authorities-2017` | Department of State Authorities Act, Fiscal Year 2017 | 2016 | authorizing | in-force |  | 22 |
| `jasta-2016` | Justice Against Sponsors of Terrorism Act | 2016 | provision | in-force |  | 18, 28 |
| `seccoop-2016` | Security Cooperation Reform (FY2017 NDAA, Title 10 Chapter 16) | 2016 | framework | in-force | arms-technology | 10 |
| `wps-2017` | Women, Peace, and Security Act of 2017 | 2017 | authorizing | in-force | civilian-harm | 22 |
| `build-act-2018` | Better Utilization of Investments Leading to Development (BUILD) Act of 2018 | 2018 | authorizing | in-force |  | 22 |
| `wiesel-2018` | Elie Wiesel Genocide and Atrocities Prevention Act of 2018 | 2019 | authorizing | in-force | civilian-harm | 22 |
| `gfa-2019` | Global Fragility Act of 2019 | 2019 | authorizing | partly-expired |  | 22 |
| `consolidated-approps-2022` | Consolidated Appropriations Act, 2022 | 2022 | authorizing | in-force | civilian-harm | 22 |
| `state-auth-2026` | Department of State Authorization Act for Fiscal Year 2026 | 2025 | authorizing | in-force |  | 22 |

### Arms transfers and nonproliferation (`arms-technology`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `lend-lease-1941` | Lend-Lease Act | 1941 | authorizing | superseded | diplomacy-aid |  |
| `mdaa-1949` | Mutual Defense Assistance Act of 1949 | 1949 | authorizing | superseded | diplomacy-aid |  |
| `aea-1954` | Atomic Energy Act of 1954 | 1954 | framework | in-force |  | 42 |
| `pda-506` | Presidential Drawdown Authority (Foreign Assistance Act, Sec. 506) | 1961 | provision | in-force | diplomacy-aid | 22 |
| `fmf` | Foreign Military Financing (Arms Export Control Act, Sec. 23) | 1968 | provision | in-force | diplomacy-aid | 22 |
| `fms` | Foreign Military Sales (Arms Export Control Act, Secs. 21-22) | 1968 | provision | in-force |  | 22 |
| `aeca-1976` | Arms Export Control Act | 1976 | framework | in-force | civilian-harm | 22 |
| `symington-glenn` | Symington and Glenn Amendments | 1976 | provision | in-force | diplomacy-aid | 22 |
| `isa-1977` | International Security Assistance Act of 1977 | 1977 | authorizing | in-force | diplomacy-aid | 22 |
| `nnpa-1978` | Nuclear Non-Proliferation Act of 1978 | 1978 | framework | in-force |  | 22, 42 |
| `isa-1979` | International Security Assistance Act of 1979 | 1979 | authorizing | in-force | diplomacy-aid | 22 |
| `tra-1979` | Taiwan Relations Act | 1979 | authorizing | in-force | diplomacy-aid | 22 |
| `isdca-1981` | International Security and Development Cooperation Act of 1981 | 1981 | authorizing | in-force | diplomacy-aid | 22 |
| `isdca-1985` | International Security and Development Cooperation Act of 1985 | 1985 | authorizing | in-force | diplomacy-aid | 22 |
| `aeca-amendments-1986` | An Act to Amend the Arms Export Control Act (1986) | 1986 | provision | in-force |  | 22 |
| `eda-516` | Excess Defense Articles (Foreign Assistance Act, Sec. 516) | 1986 | provision | in-force | diplomacy-aid | 22 |
| `antiterrorism-arms-1989` | Anti-Terrorism and Arms Export Amendments Act of 1989 | 1989 | authorizing | in-force | emergencies | 22 |
| `cbw-1991` | Chemical and Biological Weapons Control and Warfare Elimination Act of 1991 | 1991 | authorizing | in-force | emergencies | 22 |
| `nunn-lugar-1991` | Soviet Nuclear Threat Reduction Act of 1991 (Nunn-Lugar) | 1991 | authorizing | in-force | diplomacy-aid | 22, 50 |
| `nppa-1994` | Nuclear Proliferation Prevention Act of 1994 | 1994 | authorizing | in-force |  | 22 |
| `security-assistance-1996` | An Act to Amend the Foreign Assistance Act of 1961 and the Arms Export Control Act (1996) | 1996 | authorizing | in-force | diplomacy-aid | 22 |
| `defense-approps-2000` | Department of Defense Appropriations Act, 2000 | 1999 | authorizing | in-force | purse | 22 |
| `security-assistance-2000` | Security Assistance Act of 2000 | 2000 | authorizing | in-force | diplomacy-aid | 22 |
| `energy-policy-2005` | Energy Policy Act of 2005 | 2005 | authorizing | in-force |  | 42 |
| `hyde-india-2006` | Henry J. Hyde United States-India Peaceful Atomic Energy Cooperation Act of 2006 | 2006 | authorizing | in-force | diplomacy-aid | 22 |
| `naval-vessel-2008` | Naval Vessel Transfer Act of 2008 | 2008 | authorizing | in-force |  | 22 |
| `security-cooperation-2010` | Security Cooperation Act of 2010 | 2010 | authorizing | in-force |  | 22 |
| `eo-13637` | Executive Order 13637, Administration of Reformed Export Controls | 2013 | order | in-force |  |  |
| `naval-vessel-2013` | Naval Vessel Transfer Act of 2013 | 2014 | authorizing | in-force |  | 22 |
| `usai-2016` | Ukraine Security Assistance Initiative (FY2016 NDAA, Sec. 1250) | 2015 | provision | in-force | diplomacy-aid | 10 |
| `tera-2022` | Taiwan Enhanced Resilience Act | 2022 | authorizing | in-force | diplomacy-aid | 22 |

### Economic security and technology (`economic-security`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `dpa-1950` | Defense Production Act of 1950 | 1950 | framework | partly-expired | emergencies, organization | 50 |
| `sec232-1962` | Trade Expansion Act of 1962, Section 232 | 1962 | provision | in-force | emergencies | 19 |
| `trade-act-1974` | Trade Act of 1974 | 1975 | framework | in-force | emergencies | 19 |
| `eaa-1979` | Export Administration Act of 1979 | 1979 | framework | partly-expired | arms-technology, emergencies | 50 |
| `trade-agreements-1979` | Trade Agreements Act of 1979 | 1979 | authorizing | in-force |  | 19 |
| `eaaa-1985` | Export Administration Amendments Act of 1985 | 1985 | authorizing | partly-expired | arms-technology | 42 |
| `omnibus-trade-1988` | Omnibus Trade and Competitiveness Act of 1988 | 1988 | authorizing | partly-expired | emergencies | 19 |
| `customs-trade-1990` | Customs and Trade Act of 1990 | 1990 | authorizing | in-force |  | 19 |
| `uraa-1994` | Uruguay Round Agreements Act | 1994 | authorizing | in-force |  | 19 |
| `eo-13603` | Executive Order 13603, National Defense Resources Preparedness | 2012 | order | in-force | emergencies, organization |  |
| `ecra-2018` | Export Control Reform Act of 2018 | 2018 | framework | in-force | arms-technology | 50 |
| `firrma-2018` | Foreign Investment Risk Review Modernization Act of 2018 | 2018 | framework | in-force |  | 50 |
| `eo-13873` | Executive Order 13873, Securing the Information and Communications Technology and Services Supply Chain | 2019 | order | in-force | emergencies |  |
| `chips-2021` | CHIPS for America Act (FY2021 NDAA, Title XCIX) | 2021 | framework | in-force |  | 15 |
| `chips-science-2022` | CHIPS and Science Act | 2022 | authorizing | in-force |  | 15, 26 |
| `sec5949-chips-2022` | Prohibition on Certain Semiconductor Products and Services (FY2023 NDAA, Sec. 5949) | 2022 | provision | in-force |  | 41 |
| `building-chips-2024` | Building Chips in America Act of 2023 | 2024 | authorizing | in-force |  | 15 |
| `eo-14117` | Executive Order 14117, Preventing Access to Americans' Bulk Sensitive Personal Data and United States Government-Related Data by Countries of Concern | 2024 | order | in-force | emergencies |  |
| `coins-2025` | Comprehensive Outbound Investment National Security Act of 2025 | 2025 | framework | in-force |  | 50 |

### Civilian harm and protection (`civilian-harm`)

| id | title | year | layer | status | other topics | code titles |
|---|---|---|---|---|---|---|
| `foreign-claims-1942` | Foreign Claims Act | 1942 | provision | in-force |  | 10 |
| `civcas-report-2017` | Annual Report on Civilian Casualties (FY2018 NDAA Sec. 1057) | 2017 | provision | in-force |  | 10 |
| `civcas-policy-2018` | Civilian Casualty Policy (FY2019 NDAA Sec. 936) | 2018 | provision | in-force |  | 10 |
| `ex-gratia-2019` | Ex Gratia Payments for Civilian Harm (FY2020 NDAA Sec. 1213) | 2019 | provision | in-force |  | 10 |
| `cp-coe-2022` | Civilian Protection Center of Excellence (10 U.S.C. 184) | 2022 | provision | in-force |  | 10 |

### Supreme Court cases (`data/cases.yml`)

| id | name | citation | year | topics | statutes |
|---|---|---|---|---|---|
| `curtiss-wright-1936` | United States v. Curtiss-Wright Export Corp. | 299 U.S. 304 | 1936 | foundations, diplomacy-aid | constitution-war-powers |
| `youngstown-1952` | Youngstown Sheet & Tube Co. v. Sawyer | 343 U.S. 579 | 1952 | foundations, emergencies | constitution-war-powers, dpa-1950, selective-service-1948 |
| `train-v-ny-1975` | Train v. City of New York | 420 U.S. 35 | 1975 | purse | impoundment-1974 |
| `dames-moore-1981` | Dames & Moore v. Regan | 453 U.S. 654 | 1981 | emergencies | ieepa-1977 |
| `chadha-1983` | Immigration and Naturalization Service v. Chadha | 462 U.S. 919 | 1983 | foundations, use-of-force, emergencies, arms-technology | wpr-1973, nea-1976, aeca-1976 |
| `hamdi-2004` | Hamdi v. Rumsfeld | 542 U.S. 507 | 2004 | use-of-force | aumf-2001, non-detention-1971 |
| `hamdan-2006` | Hamdan v. Rumsfeld | 548 U.S. 557 | 2006 | use-of-force | ucmj-1950, dta-2005 |
| `boumediene-2008` | Boumediene v. Bush | 553 U.S. 723 | 2008 | use-of-force | mil-commissions-2006, dta-2005 |
| `hlp-2010` | Holder v. Humanitarian Law Project | 561 U.S. 1 | 2010 | emergencies | aedpa-1996 |
| `clapper-2013` | Clapper v. Amnesty International USA | 568 U.S. 398 | 2013 | intelligence | fisa-amendments-2008 |
| `zivotofsky-2015` | Zivotofsky v. Kerry | 576 U.S. 1 | 2015 | foundations, diplomacy-aid | constitution-war-powers, fraa-2003 |
| `learning-resources-2026` | Learning Resources, Inc. v. Trump | 607 U.S. ___ | 2026 | emergencies, economic-security | ieepa-1977 |

Totals: 219 statutes, 9 executive orders, 466 edges, 12 court cases, 28 Who's who entries, 286 change records (89 from 21 NDAAs, 197 from other laws), 83 study notes.
