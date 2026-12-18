# Decisions

One entry per decision, newest at the bottom. Status is one of Accepted, Proposed, Open or Superseded. Entries D-001 to D-008 were recorded after the fact on 2026-11-24 from the 2026-11-10 session.

---

## D-001: Share the wiki as a public GitHub Pages site

- **Date:** 2026-11-10
- **Status:** Accepted. Live at https://rickmorgan2.github.io/NatSecLaw/ (the repository was named house-knowledge until November 24, 2026). The publishing mechanism changed on 2026-12-10 (D-025): the built site is no longer committed on main; it is published from the `gh-pages` branch.
- **Context:** The owner's friends will not install R or run code. Options offered were a public Pages link, a private host, or a zip of the built site; the owner chose the public link.
- **Decision:** Commit the built site in `natsec-wiki/docs/`. `.github/workflows/pages.yml` uploads that folder with `upload-pages-artifact` and deploys it. No R or Quarto runs in CI. Pages source is set to "GitHub Actions".
- **Consequences:** The site and repo are public. Every content change needs a local render before the commit. The root `.gitignore` no longer ignores `docs/`.

## D-002: Version 2 lives at natsec-wiki/; version 1 is archived

- **Date:** 2026-11-10
- **Status:** Accepted. Changed on 2026-12-15 by D-037: version 1 stays archived but is no longer published.
- **Context:** The owner asked for a new version and for the current one to be archived.
- **Decision:** Move the wiki from `CO-06/natsec-wiki/` to `natsec-wiki/` at the repo root. Freeze version 1 in `archive/natsec-wiki-v1/`, with its built site, and publish it under `v1/` by copying it in `R/post_render.R`.
- **Consequences:** Version 1 is never edited. See D-008 for why the archive is now local only.

## D-003: Members are named; Crow and Jacobs lenses share one site

- **Date:** 2026-11-10
- **Status:** Paused by D-017; the lenses are off the site.
- **Context:** Version 1 identified its one member by district only. The owner asked to restore Rep. Jason Crow's name and to add a version for Rep. Sara Jacobs.
- **Decision:** Name members. Each lens is a data file (`data/members/<slug>.yml`) rendered by one shared page (`members/_lens.qmd`), plus a comparison page, inside the same site, rather than a separate site per member.
- **Consequences:** One set of statute data serves both lenses. Shared record items use the same `id` in both files. Every claim about a member needs a public source; lenses stay descriptive and say they are not affiliated with the member's office.

## D-004: Link to official sources

- **Date:** 2026-11-10
- **Status:** Accepted.
- **Context:** The owner asked that everything link to the original official source, with a page listing every source.
- **Decision:** Build links from citations in `R/helpers.R`: GovInfo for public laws, the Statutes at Large and the U.S. Code; Congress.gov for bills. Drop Cornell LII as the primary link. A Sources page lists every link and marks .gov and .mil hosts as official.
- **Consequences:** Statute entries carry citations, not URLs. Congress.gov links cannot be machine-checked (403 to scripts).

## D-005: Organize the study guide by an authority hierarchy

- **Date:** 2026-11-10
- **Status:** Accepted and implemented. The layer given to each statute is an editorial judgment the owner has not reviewed one by one.
- **Context:** The owner asked whether there is a hierarchy and how the wiki could work as a study guide for them and their friends.
- **Decision:** Three hierarchies: authority (five layers: constitution, framework, authorizing, provision, code), codification (U.S. Code titles), and time (eras). Every statute gets a `layer`. The study guide has 11 ordered units with reading paths, terms and review questions, plus flashcards, a timeline and a glossary. Progress is saved in each reader's browser.
- **Consequences:** New statutes need a `layer` and a unit. Layer definitions live in `layer_desc` in `R/helpers.R`.

## D-006: Civilian harm is its own domain and study unit

- **Date:** 2026-11-10
- **Status:** Accepted.
 The domain became the Civilian harm and protection topic under D-026.
- **Context:** The owner asked to include civilian harm reduction.
- **Decision:** Add the `civilian-protection` domain with five statutes (Foreign Claims Act; FY2018 NDAA Sec. 1057; FY2019 Sec. 936; FY2020 Sec. 1213; 10 U.S.C. 184), Unit 11, and both members' civilian harm records.
- **Consequences:** Civilian harm is a standing priority for new content and for the watch list.

## D-007: A site-wide "Current law only" switch

- **Date:** 2026-11-10
- **Status:** Accepted.
- **Context:** The owner asked for a toggle that removes repealed or superseded laws.
- **Decision:** One switch in the navbar, remembered in the browser, hides statutes with status `repealed` or `superseded` from lists, tables, graphs and flashcards, and marks links to them with a dagger. `partly-expired` and `lapsed` stay visible.
- **Consequences:** Generated tables mark the row's subject link `{.subj}`, and other elements use `data-statute`, so the switch can find them.

## D-008: CO-06/ and archive/ are local only

- **Date:** 2026-11-10
- **Status:** Accepted. Done in d7b2464.
- **Context:** The owner asked to gitignore both folders.
- **Decision:** Gitignore `CO-06/`, `archive/` and the leftover `natsec-wiki/R/local_deploy.R`, and stop tracking them. They remain in git history.
- **Consequences:** Version 1 stays on the site because `natsec-wiki/docs/v1/` is committed. A full render on a machine without `archive/` skips the copy, so `v1/` could drop from the site.

## D-009: Keep a session log and decision record

- **Date:** 2026-11-24
- **Status:** Accepted. Committed in 5b76350.
- **Context:** The owner brought over a `close-up-shop` skill from another project and asked for log and decision files here.
- **Decision:** `LOG.md` (newest first) and `DECISIONS.md` at the repo root, a short root `CLAUDE.md` for what's true now, and `.claude/skills/close-up-shop/` to write them at the end of a session. Wiki-specific current state stays in `natsec-wiki/CLAUDE_README.md`.
- **Consequences:** Sessions end with `/close-up-shop`. Commit messages can stay short, because the reasons go in the log.

## D-010: Audience is congressional staff, members, and interns

- **Date:** 2026-11-24
- **Status:** Accepted. Implemented in 8f9d9dd and published November 24, 2026. Tone rules are in `natsec-wiki/CLAUDE_README.md` ("Audience and tone").
- **Context:** The wiki was written as a study guide for the owner and friends. The owner set a new audience: congressional staff in personal and committee offices, members, and interns.
- **Decision:** One register for both: neutral and nonpartisan in the manner of a Congressional Research Service product, bottom line first, precise citations for drafting, terms of art defined on first use in the study guide. Statute and case pages are written for staff; the study guide is written so an intern can follow it.
- **Consequences:** Framing pages (home, study guide, about) are rewritten for an office setting. Replaces the earlier "expert entries, non-specialist study guide" guidance.

## D-011: Programs are provision entries with a funding field; no dollar figures

- **Date:** 2026-11-24
- **Status:** Accepted. Implemented in 8f9d9dd and published November 24, 2026. Narrowed on 2026-12-15 by D-038: the bar is on yearly funding levels, not on amounts a statute itself sets or appropriates.
- **Context:** IMET and FMF were missing, and the Title 10 versus Title 22 contrast had no concrete programs. Options were a separate program page type or entries for the sections that authorize each program.
- **Decision:** Add programs as `provision` entries for their authorizing sections (FMF, IMET, Foreign Military Sales, presidential drawdown, Excess Defense Articles, Peacekeeping Operations, the Ukraine Security Assistance Initiative), each with a `funding` field naming the account, the appropriations act, the administering agency, and the committees. No dollar amounts. New relations `part_of` and `funded_by`.
- **Consequences:** The authority stack runs from the Constitution down to the section that funds and runs a program, without becoming a budget tracker.

## D-012: Appropriations are covered as law, in a new purse domain and unit

- **Date:** 2026-11-24
- **Status:** Accepted. Implemented in 8f9d9dd and published November 24, 2026.
 The domain became The power of the purse topic under D-026.
- **Context:** Appropriations appeared only as the vehicle for other laws; the power of the purse had no home.
- **Decision:** A new domain and study unit for appropriations and the power of the purse, placed after war powers: annual Defense and State-Foreign Operations appropriations series entries, recurring provisions (the coup restriction, general transfer authority), historic funding limits (Case-Church, Boland), and fiscal law (Impoundment Control Act, Antideficiency Act).
- **Consequences:** Units after war powers are renumbered. Member items that rely on funding limits link here.

## D-013: Court cases are a new page type

- **Date:** 2026-11-24
- **Status:** Accepted. Implemented in 8f9d9dd and published November 24, 2026. Each case also links to its Wikipedia article as secondary background, at the owner's request.
- **Context:** Entries cite cases in prose (Chadha, Hamdan, Trump v. Illinois) with nothing to link to, and Youngstown frames the whole subject.
- **Decision:** A `data/cases.yml` file and generated case pages, each linked to the statutes it interpreted and to the official opinion. Start with about ten Supreme Court cases.
- **Consequences:** Statute pages list related cases; `[[id]]` links work for cases; the graph can show cases.

## D-014: A Who's who page

- **Date:** 2026-11-24
- **Status:** Accepted. Implemented in 8f9d9dd. Built with 28 entries; the FFRDC entry was added and then dropped at the owner's request on 2026-11-24.
- **Context:** Readers new to the field meet many agencies and committees by acronym.
- **Decision:** A data-driven page of committees, agencies, and courts, each linked to the laws that create, empower, or oversee it.
- **Consequences:** FFRDCs are not covered anywhere in the wiki.

## D-015: Study and quality tools

- **Date:** 2026-11-24
- **Status:** Accepted. Implemented in 8f9d9dd and published November 24, 2026.
- **Decision:** Spaced-repetition flashcards; two or three "Issues for Congress" prompts per unit, giving the main arguments on each side; a print layout; a `check` mode in `R/deploy.R` (internal links, data validation, phone widths); and a last-checked date on each statute page.

## D-016: No case studies for now

- **Date:** 2026-11-24
- **Status:** Accepted. Revisit later.
- **Context:** Walkthroughs of real events (the 2019 border wall, emergency arms sales, a sanctions program) were proposed.
- **Decision:** The owner declined them for now.

## D-017: Member lenses off the site for now

- **Date:** 2026-11-24
- **Status:** Accepted. Committed in 07faecc and 725feb6; published November 24, 2026.
- **Context:** After retargeting the wiki to congressional staff and interns (D-010), the owner asked to drop the member lenses for now.
- **Decision:** Take the Crow and Jacobs lenses, their comparison page, and every link to them off the site. Keep their data and page templates in `natsec-wiki/parked/members/` with restore instructions, rather than deleting them. Statute entries that cite a member's office as a source for a fact keep that citation.
- **Consequences:** No Members menu, member pages, or "Member lenses" lines on statute pages. The build skips member pages while `data/members/` is empty. The lens watch list items are parked with the files.

## D-018: Court cases lead with the question before the Court

- **Date:** 2026-12-09
- **Status:** Accepted. Implemented in `R/build_pages.R`, `study/flashcards.qmd`, `study/timeline.qmd`, `graph.qmd`, and `styles.scss`; committed in 6138fa6.
- **Context:** The owner asked that every case show the question before the Court, not just the holding. Each case already had a `question` field, but the case page put it after the holding, and the cases index, unit cards, flashcards, graph, and timeline showed the holding alone.
- **Decision:** Show the question first and the holding second wherever a case appears, the order of a case brief. This is an exception to the "bottom line first" rule in D-010 for cases only.
- **Consequences:** Every case entry needs a `question` written as a neutral "Whether ..." clause. The cases index gains a "Question before the Court" column. Case flashcards show the question on the front and the holding on the back.

## D-019: A page on the NDAA process

- **Date:** 2026-12-09
- **Status:** Accepted. `natsec-wiki/ndaa.qmd`, a top-level "NDAA" navbar tab; committed in 6138fa6. Extended by D-024: the recent-acts table and the list of entries that began in an NDAA are now generated from `data/ndaa_acts.yml` and `data/changes.yml`, and the page gained route definitions, a tracing guide, and an index of what each act changed. Split on 2026-12-10 into "How the NDAA works" (`ndaa.qmd`) and "What each NDAA changed" (`ndaa-history.qmd`), under an NDAA menu; committed in 9deaadd.
- **Context:** The owner asked for a tab on the NDAA: how the drafts are made, how and what gets added and through what mechanisms, and how the bill becomes law.
- **Decision:** One hand-written page, not a new data type. It covers authorization and appropriation, ten stages from the budget request to after enactment, a table of channels for getting provisions in, the anatomy of the act, bills that ride along, and recent acts. Structural facts are checked against the FY2026 act (Pub. L. 119-60) and Title 10 on GovInfo. Practices that vary from year to year (deadlines, request portals, subcommittee names) are described generally rather than named.
- **Consequences:** The Recent acts table and the fiscal 2027 paragraph must be updated each cycle, with `ndaa-annual`. The page lists the statute entries whose titles name an NDAA automatically.

## D-020: License the content CC BY 4.0 and the code MIT

- **Date:** 2026-12-09
- **Status:** Accepted. `LICENSE`, `LICENSE-content.md`, the site footer, an About page section, and the README; committed in 0c3db44.
 On December 10, 2026 the owner removed the reuse sentence and the suggested citation from the About page; the licenses are unchanged.
- **Context:** The public repo had no license, so by default nothing in it could be reused. The owner asked which license to use. The options compared were CC BY, BY-SA, BY-NC, BY-ND and CC0 for the text, and MIT, Apache 2.0 and GPL for the code.
- **Decision:** CC BY 4.0 for the written content and its arrangement, including the data files; MIT for the R, JavaScript, SCSS, configuration and workflow. The copyright holder is Rick Morgan. U.S. government works are noted as public domain and outside both licenses.
- **Consequences:** Anyone may reuse or adapt the text, commercially or not, with credit. The About page gives a suggested citation. Bundled libraries in `docs/site_libs/` keep their own licenses.

## D-021: Home page as a guide to the site; statutes get their own filterable list

- **Date:** 2026-12-09
- **Status:** Accepted; committed in 04084d0. Replaces the "How it works" menu and domain dropdown committed in 4e62907.
 Domains on the home page and in the statute list became topics under D-026 (`?topic=`; old `?domain=` links still work).
- **Context:** The home page was the statute table, with domain chips, then a domain dropdown, above it. The owner found the chips clunky, wanted "what the guide covers" to be the home page with its content linked, wanted the NDAA tab back on the top bar, and asked for a more functional site.
- **Decision:**
  - The home page (`index.qmd`) opens with what the guide covers, then six cards: Statutes, Court cases, The NDAA, Study guide, Who's who, and Laws in flux. Below them, one block per domain from `data/domains.yml` gives a summary with links to its key laws, its filtered statute list, the units that teach it, and its cases.
  - The statute list moves to a generated `statutes/index.qmd`. It is a plain HTML table with search, Domain, Layer, Status, and U.S. Code title menus, sortable columns, each law's bottom line, and the filters kept in the URL (`?domain=`, `?layer=`, `?status=`, `?title=`, `?q=`). It replaces the Quarto listing and its 30-entry Categories sidebar.
  - A new page, `in-flux.qmd`, lists every statute whose status note ends "Check current status.", grouped by domain.
  - Navbar: Statutes, Court cases, NDAA, Study guide, Reference, About. Reference holds Who's who, Title 10 and Title 50, Laws in flux, Glossary, Knowledge graph, and Sources.
  - Each statute page's "Where it sits" gains a Domain line linking to its domain on the home page and to the filtered list.
- **Consequences:** The statute list is generated and validated with the rest of the build; a bad id in `domains.yml` stops it. Category badges on statute pages no longer link to a listing. Old links to `index.html#category=...` land on the home page unfiltered.

## D-022: Foreign affairs and assistance get their own wiki

- **Date:** 2026-12-09
- **Status:** Accepted; carried out. Built from a copy of this engine in its own repository, rickmorgan2/foreign-affairs-wiki (its D-001), and live since 2026-12-14 at https://rickmorgan2.github.io/foreign-affairs-wiki/. On 2026-12-10 the owner asked to keep the foreign affairs and assistance entries already in this wiki, so nothing moved out. On 2026-12-11 the owner chose full entries in both wikis for shared laws (its D-003), replacing the "linked from there" idea below: a fix to a shared law's facts is made in both.
- **Context:** Asked whether to expand this wiki to foreign affairs and assistance, perhaps as chapters, the owner decided they should be their own wiki.
- **Decision:** Foreign affairs and assistance will be a separate wiki. This one stays focused on national security law. Laws that changed an entry here are still added here (D-024), even when they are sanctions or aid laws.
- **Consequences:** Proposed, not decided: the new wiki reuses this engine (data layout, header, change records, checks) and adds development and humanitarian aid, the State Department's own laws and annual authorization, USAID's 2025 wind-down, human rights reporting laws, and a process page for foreign aid money. Shared laws (sanctions, arms sales and security assistance, export controls, FARA, terrorism designations, the Foreign Assistance Act, State-foreign operations appropriations) stay here and are linked from there; about eight diplomacy and development entries would move. Whether it gets its own repository is the owner's call; Claude suggested its own repo.

## D-023: Link each document once per page

- **Date:** 2026-12-09
- **Status:** Accepted. Implemented in `R/build_pages.R` (`header_md()`, `law_md()`, `link_once()`), `ndaa.qmd`, and `styles.scss`; committed in e5385fa.
- **Context:** On a statute page the enacted text was linked up to four times (the Pub. L. chip, the Statutes at Large chip, the "Read the law" box, and Sources) and the U.S. Code up to three, and a row of category chips repeated the domain, status, and layer shown in the citation bar. Case pages repeated the opinion three times and Wikipedia twice. The owner asked to merge the chips into the bar and consolidate across the wiki.
- **Decision:** One bar under the title holds the domain, status, and layer badges, then "Enacted" (public law and Statutes at Large cite, one link) and "Codified" (one link); case pages show the opinion there. Pages carry no Quarto `categories`. The Sources section says the official text is linked at the top and lists only other sources. Within a page, a document is linked the first time and cited as text after that, including in change cards; hand-listed sources that duplicate a link elsewhere on the page are dropped.
- **Consequences:** Pages with a repeated external link fell from 112 (100 statute, 12 case) to 4 study units, where separate readings share one document. The site-wide Sources page still lists every official link.

## D-024: Record what later laws did to each entry, with NDAA routes

- **Date:** 2026-12-09
- **Status:** Accepted. Implemented in `data/changes.yml`, `data/ndaa_acts.yml`, `R/helpers.R` (`load_changes()`, `load_ndaa_acts()`), `R/build_pages.R`, and `ndaa.qmd`; the first 95 records committed in e5385fa, 17 more with the ten laws added afterward. On December 10, 2026 the records were audited for pertinence (rules 2 and 3 under "Changes by later laws" in `CLAUDE_README.md`), and eleven more laws were added under the inclusion rule; 134 records in b09b38e and b89e4d6. D-030 adds records for changing laws that have no page.
- **Context:** The owner asked that when an NDAA changed a law, the wiki explain what changed and through what pipeline, with links. The owner then set two rules for all laws: a superseded act must say what superseded it, and if an act was changed by later legislation, the wiki must describe the change, name the law, and include that law if it is not already in the wiki.
- **Decision:**
  - Each change is a record: the changed entry, the changing law, section, Statutes at Large page, action (enacted, amended, extended, codified, restated, repealed, superseded, clarified), and what changed. Statute pages show "Changes by later laws"; the changing law's page shows "Changes it made to other laws."
  - NDAA records also carry the fiscal year and the route the provision took into the act (House bill, Senate bill, both bills, or final agreement), taken from the act's explanatory statement, which is linked.
  - The notice on a superseded or repealed page names and links the law that did it. The build stops if one has no such record, or if a record has no edge between the two laws.
  - A law that changed an entry becomes an entry. NDAAs are covered by `ndaa-annual` and the acts listed in `ndaa_acts.yml`. The build prints the public laws cited in entry text that are not entries, as a to-do list.
  - Settled December 14, 2026 by D-034 (continuing resolutions are now recorded under a series page). Originally proposed: short-term extensions (continuing resolutions, stopgap extensions of Section 702) stay as citations in status notes rather than entries.
- **Consequences:** 112 records cover 57 entries and 21 NDAAs (FY1987 to FY2026). Fifteen laws were added because they superseded, repealed, or changed entries. Every NDAA record's section and page was checked against the act's GovInfo text, and every route against its explanatory statement. A new NDAA means adding it to `ndaa_acts.yml` and its changes to `changes.yml`.

## D-025: Publish the built site from a gh-pages branch

- **Date:** 2026-12-10
- **Status:** Accepted. Implemented in `natsec-wiki/R/publish.R`, `R/deploy.R` (`publish` and `open` modes), `Open wiki.cmd`, and `.github/workflows/pages.yml`; committed in 9deaadd, 1e5b59a, and 7736779. First publish: `gh-pages` 4fe2ff9, recorded on main in 7146913.
- **Context:** Every publish committed hundreds of generated files to main, burying the real changes, and 4 of the last 14 publish runs had needed a manual re-run when the deploy step failed with "No artifacts named github-pages". The owner liked moving the built site to its own branch and asked that loading the wiki locally be easy.
- **Decision:**
  - `natsec-wiki/docs/` is ignored on main. `Rscript R/deploy.R publish ["what changed"]` runs the full check, commits any source changes with the message, copies the build to the `gh-pages` branch through a worktree at `.site/`, pushes, and rewrites `natsec-wiki/.published` on main. That change starts the workflow, which runs from main, checks out `gh-pages`, and deploys it. `--dry-run` builds and stops. Publishing refuses other branches and uncommitted changes given without a message.
  - The workflow uses current action versions (checkout v7, configure-pages v6, upload-pages-artifact v5, deploy-pages v5), does not cancel a running deployment, and retries the deploy step once after a minute.
  - `Rscript R/deploy.R open`, or double-clicking `Open wiki.cmd`, rebuilds when a site source is newer than the last build, then serves a temporary copy of `docs/` and opens the browser.
- **Consequences:** Main's history holds only sources. GitHub's Pages settings did not change: deploys still run from main, which the github-pages environment allows. A machine without the build tools can still view the published site but cannot publish. The local site exists only after a render.

## D-026: Topics replace domains

- **Date:** 2026-12-10
- **Status:** Accepted. Implemented in `natsec-wiki/R/helpers.R` (`topic_labels`, `topic_short`, `topic_colors`, `load_topics()`, `has_topic()`), `R/build_pages.R`, `data/topics.yml` (replacing `data/domains.yml`), the `topics:` field of every statute and case, `assets/graph.js`, `assets/statute-table.js`, `styles.scss`, and the home, graph, flashcard, timeline, in-flux, and study pages. Extended on 2026-12-15 by D-038, which added an eleventh topic, economic security.
- **Context:** The owner doubted domains fit, given the overlap: each law had exactly one, so the National Security Act of 1947 sat under intelligence though it also built the defense establishment, and the National Emergencies Act under war powers though every sanctions program runs on it. The eight domains also mixed kinds of category (a subject, a function, an era) and bundled unrelated fields (defense organization with arms transfers; foreign aid with sanctions), while the twelve study units already sorted the laws by subject. The owner reviewed a drafted assignment table for every law and case (topics-draft.md, kept locally in `archive/`) and answered its open calls.
- **Decision:**
  - Each statute and case lists one or more topics, lead topic first. The lead sets its color and the badge in the bar under the title; the statute list filter, graph focus, flashcards, and home page count it under every topic it has. "Where it sits" lists all of them.
  - Ten topics, ordered by the study units that teach them: Constitution and the Code; Defense organization; Use of force; The power of the purse; Emergency and economic powers; Intelligence and surveillance; The military at home; Diplomacy and foreign assistance; Arms transfers and technology; Civilian harm and protection.
  - The owner's calls: split use of force from the military at home; the 1947 act leads Defense organization, with the intelligence community's structure kept under Intelligence; the Guard acts of 1903 to 1933 lead the military at home; the Defense Production Act, the Alien Enemies Act, Section 2808, AEDPA, Section 232, and Humanitarian Law Project lead Emergency and economic powers; the Detainee Treatment Act leads Use of force; the Taiwan Relations Act leads Arms transfers; FARA leads Intelligence.
  - Layer stays one per law.
  - New colors were chosen with the data-viz palette validator. Across all ten, the worst red-green colorblind separation rose from 0.9 (war powers red and purse green, nearly identical) to 5.9, and every color stays at 3:1 contrast or better on white. Ten hues cannot clear the validator's all-pairs floors, so every colored element also names its topic in text.
- **Consequences:** Filter links use `?topic=`; old `?domain=` links still open the nearest topic in the statute list and the graph. Adding a topic means editing the vectors in `R/helpers.R`, the `$topics` map in `styles.scss`, `TOPIC_ORDER` and the legacy map in `assets/graph.js`, the legacy map in `assets/statute-table.js`, and `data/topics.yml`. The statute YAML files keep their old domain-named file names; they group entries loosely and carry no meaning.

## D-027: Graphs hold still, and each statute page has its own graph

- **Date:** 2026-12-10
- **Status:** Accepted. Implemented in `natsec-wiki/assets/graph.js`, `R/helpers.R` (`mini_graph()`), `R/build_pages.R` (`statute_graph_md()`), `assets/statute-graph.js`, `assets/vis/vis-network.min.js`, `styles.scss`, and `_quarto.yml` (resources); committed in 34d04bc. Extended by D-031.
- **Context:** The owner did not like the knowledge graph moving without input, and asked for each statute's own graph on its page, below "Connections", with a link to the main graph in place of the "See this statute in the knowledge graph" line.
- **Decision:**
  - Every graph computes its layout once and then turns physics off, so nodes move only when the reader drags them. The main graph also keeps physics off when switching back from the layered view.
  - Each statute page has a "Knowledge graph" section: the law, every law and court case linked to it, and the links among them, with a legend and a link to `graph.html?focus=<id>`. Shapes and colors match the main graph. The site-wide current-law switch hides repealed and superseded laws in it, except the page's own law.
  - The statute graphs are written into each page as JSON and drawn by `assets/statute-graph.js` with a vendored copy of vis-network, rather than by an R chunk per page, which would add several minutes to every render.
- **Consequences:** `assets/vis/vis-network.min.js` is a copy of the library the visNetwork R package ships (dual Apache 2.0 and MIT licensed); refresh it if the package's copy changes. The main and unit-page graphs still use the R package's own copy.

## D-028: A short list of executive orders; signing statements as notes

- **Date:** 2026-12-10, extended 2026-12-11
- **Status:** Accepted. `data/statutes/11_executive_orders.yml` and the `order` layer; three orders in 0f3f3f9, six more on December 11, 2026.
- **Context:** The owner asked whether the wiki should include signing statements and executive orders, then whether the first three orders were the only ones that matter.
- **Decision:** An order gets a page only if it carries out a law here or covers a subject no statute does. (First worded as "a law here depends on it", which the owner pointed out is backwards: orders draw their power from the laws.) Nine have pages: 12333, 13224, 13526, 13603, 13637, 13818, 13873, 14086, and 14117. Signing statements never get pages; one neutral sentence, linked to GovInfo, goes on the law or change it concerns. One page, `orders-statements.qmd`, explains how both relate to the laws.
- **Consequences:** Any President can change an order, so all nine are on the watch list. EO 14105 stays out because the COINS Act is taking over its program.

## D-029: Link readable text beside the official copy

- **Date:** 2026-12-10
- **Status:** Accepted. `data/text_links.csv`, `R/helpers.R` (`plaw_text_url()`, `readable_text()`, `stat_pdfs`); committed in 0f3f3f9. Extended on 2026-12-15 by D-038: a law too recent for GovInfo's Code links the House's Code.
- **Context:** Many enacted-text links open scanned pages. The owner asked for an additional, machine-readable link, keeping the original.
- **Decision:** The bar under the title keeps the official link, marked "scan" where it is one, and adds "Readable text": GovInfo's web text since 1995, or else a listed compilation or transcription. Some of those are not official, so staff should cite the original.
- **Consequences:** Six laws have only a scan. When GovInfo posts Statutes at Large volumes 139 and 140, drop their rows from `stat_pdfs`.

## D-030: Record the main changes to each law, and say so

- **Date:** 2026-12-10, extended 2026-12-11
- **Status:** Superseded on 2026-12-14 by D-034, which gave every changing law a page. The first part stands: pages list the main changes, not every amendment. Committed in 8648c72; the five pages were added December 11, 2026.
- **Context:** The owner asked whether the wiki had every amendment to every statute. It did not, and the pages did not say so. D-024 says any law that changed an entry becomes an entry; applying it to this research would have added 72 pages, many for omnibus acts that touched one section.
- **Decision:** Each statute page says it lists the main changes, not every amendment, and links GovInfo's U.S. Code, whose notes list them all. A changing law may be named in a record without a page. The owner chose to add pages for five: the 1988 trade act, the 2007 9/11 Commission act, the FY2010 intelligence authorization, the Internal Security Act of 1950, and the Nuclear Proliferation Prevention Act of 1994.
- **Consequences:** 68 changing laws are named without pages. A later page means changing its records from `law` to `by`; the build stops if one is missed.

## D-031: One color per relationship, and Ctrl-click to grow the network

- **Date:** 2026-12-10
- **Status:** Accepted. `R/helpers.R` (`relation_colors`, `relation_key()`, `graph_tip_style`), `_includes/site.html` (`wikiGraphLines()`), `assets/graph.js`; committed in 8648c72.
- **Context:** The owner could not tell the arrows apart, found the legend arrows too small and the popup hidden behind the panel, and wanted to follow paths by selecting several laws.
- **Decision:** Each relationship has its own bright color, checked with the data-viz palette validator across all pairs; court rulings are ink and loose links gray. Lines stay about two pixels wide at any zoom. On the main graph, Ctrl-click (Command on a Mac; press and hold on a phone) adds a law's connections to those shown, but only if that law is already highlighted, so the picked laws always form one network.
- **Consequences:** A new relation needs a color that passes the validator with the rest. Taking a law off also takes off any that only it connected.

## D-032: Track signing-statement objections, starting with a pilot

- **Date:** 2026-12-11
- **Status:** Accepted as a pilot. `data/objections.yml`, `objections.qmd`, `R/helpers.R` (`objection_status`, `load_objections()`).
- **Context:** The owner asked whether the wiki should track how NDAA signing-statement objections were carried out, as oversight material.
- **Decision:** List the objections and the public evidence, not a compliance scorecard. The pilot lists all 59 sections named in the fiscal 2026 statement and follows up seven cases, six from fiscal 2026 and the 2014 Guantanamo transfer. It never says a statement caused an agency to act, and "not carried out" needs an official source.
- **Consequences:** The follow-ups go stale and are on the watch list. Most outcomes stay unknown, because reports to the defense, intelligence, foreign affairs, and spending committees are left out of the public portal. Other years' statements can be added to the same file.

## D-033: List the reports each NDAA requires

- **Date:** 2026-12-11
- **Status:** Proposed. Built for the fiscal 2026 act and parked in `natsec-wiki/parked/reports/`; the owner likes the idea but does not want it tracked yet.
- **Context:** The objections page led the owner to ask for a page under the NDAA menu listing every report to Congress an NDAA requires, with its status, the section, and the report itself where public.
- **Decision (if restored):** Reports, plans, strategies and assessments only, not briefings, certifications or notices. Start with fiscal 2026. Status comes from the deadline and an as-of date: Public, Due, nothing public, Not yet due, Depends on an event, or No date set. Never "late", since most reports to the defense, intelligence, foreign affairs and spending committees are never made public.
- **Consequences:** The as-of date and public copies need rechecking whenever the page is updated. Each later act means running the extractor again and checking its output by hand.

## D-034: Every law that changed an entry gets its own page

- **Date:** 2026-12-14
- **Status:** Accepted. `data/statutes/12_changing_laws_to_1979.yml`, `data/statutes/13_changing_laws_from_1980.yml`, `data/changes.yml`, `data/edges.csv`, `data/study/units.yml`, `data/cases.yml`, `R/helpers.R` (`stat_pdfs`). Committed and published December 14, 2026.
- **Context:** After an audit of the whole wiki, the owner asked that every law mentioned have its own page, then chose full pages for every changing law over short generated pages or a shortlist. This reverses the second part of D-030.
- **Decision:**
  - The 68 laws that D-030 left as named-only `law` records each have a full entry: title, citations, status, summary, provisions, significance, and topics and layer. A 69th page, the joint resolution of March 3, 1921 that repealed the Sedition Act of 1918, was added because the Sedition Act's own page needs a record naming what repealed it.
  - Their 80 change records now use `by`. Each has an edge, generated from the record (relation from the action, note from the record's first sentence), plus 29 edges for parts of acts, annual acts in their series, and successor laws. Each page is in one unit's further reading.
  - Each entry was checked against its GovInfo text: the Statutes at Large scan before 1995 (read with `pdftotext`) and the public law text since. Start pages for acts inside omnibus laws are where the act begins (for example 110 Stat. 3009-121 for the fiscal 1997 foreign operations act).
  - Codifying laws (Titles 18 and 31) use the `framework` layer, not `code`, which stays for the four title overview pages.
- **Extended the same day:** the owner then asked for pages for the laws named in prose that had changed a wiki law without a record, plus the Export Administration Act of 1979. Seven pages were added: the Emergency Banking Act of 1933, the 1951 act that moved the communications intelligence crime into Title 18, the Export Administration Act of 1979, the Iran Freedom Support Act (2006), the Iran Threat Reduction and Syria Human Rights Act of 2012, the Department of State Authorities Act, FY2017, and a `continuing-resolutions` series page. With them came nine change records. Restatements (the Revised Statutes of 1874, the Criminal Code of 1909, and Pub. L. 87-651) stay as one-line mentions.
- **Short-term extensions (settling the open question in D-024):** extensions made by continuing resolutions are recorded under the `continuing-resolutions` series page, which cites the current act (Pub. L. 119-103), with each record's own `date`. A new stopgap updates that page and adds records once GovInfo posts its text.
- **Consequences:** 213 statute pages and no named-only changing laws. A new change record should use `by` with a page; the `law` form is still accepted by the build but should not be used without the owner's agreement. Laws cited in text that changed no entry (the Rescissions Act of 2025, Pub. L. 81-434, 87-329, 97-377, 86-149, the FY2011 NDAA, and others named in prose, such as the War Crimes Act and the Foreign Service Act of 1946) remain citations.

## D-035: The Codified link opens every section the cite names

- **Date:** 2026-12-15
- **Status:** Accepted. `natsec-wiki/data/usc_links.csv`, `natsec-wiki/R/usc_links.R`, `R/helpers.R` (`code_texts()`, `code_cite_md()`), `R/build_pages.R`. Not yet committed.
- **Context:** The owner pointed out that on some statute pages the link to the codified law did not include all the sections the study guide tells readers to read. The link opened only the first section of a range.
- **Decision:** Each part of a `usc` cite gets its own link. A single section opens that section. A range or an "et seq." cite opens the GovInfo page holding the whole chapter, subchapter, or part. The links are worked out by a script that asks GovInfo where each section sits and are stored in a file the owner can correct by hand; the build stops if the file does not match the cites.
- **Consequences:** A changed `usc` cite needs `Rscript R/usc_links.R` and a look at the new rows. Checking where each link lands found two errors the redirect test had missed: 10 U.S.C. 251 opened a renumbered stub, and the Hyde Act was cited to Title 42 instead of Title 22. Chapter pages for the largest acts are big (the Foreign Assistance Act's is about 4 MB).

## D-036: Mark the core readings, promote Laws in flux, and say who wrote the site

- **Date:** 2026-12-15
- **Status:** Accepted in outline: the owner asked for a fresh look at the layout, for the CHIPS Act and related laws, and for an author section with a resume link and email. The details below were chosen by Claude and are open to the owner's review. Not yet committed.
- **Context:** The owner plans to share the site publicly and asked whether it is laid out as well as it can be. After D-034 the statute list held 218 laws, most of them amending acts, with nothing to tell a newcomer which sixty or so matter most.
- **Decision:**
  - The statute list marks laws on a study unit's core reading path as "Core" and can filter to them. Nothing new is stored: it reads the units' `core` lists.
  - Laws in flux moves from the Reference menu to the top bar. The glossary joins the Study guide menu, the manifest joins Reference, and About becomes a single link.
  - The home page opens with one paragraph, a byline with the review date, and eight task-named cards ("Look up a law", "See what is changing"), then the topics.
  - About opens with an author section (third person), a link to the resume PDF in `assets/`, the owner's email and LinkedIn, and gains "How to cite". Its accuracy section says what the December 14 and 15 review checked and what it did not.
  - Six entries were added at the owner's request: `chips-2021`, `chips-science-2022`, `building-chips-2024`, `sec5949-chips-2022`, and `reconciliation-2025` for the CHIPS Act and related laws, and `food-for-peace-1954`.
- **Changed 2026-12-18:** at the owner's request the author section is now one line, his name linked to LinkedIn; the bio, resume PDF, and email were removed from the site, and the home page byline links LinkedIn.
- **Consequences:** The resume and email were public from December 15 to 18, 2026; they remain in the git history of `main` and `gh-pages`. The CHIPS pages state the dollar amounts the 2022 act appropriated, which D-011 would bar if read strictly; they are statutory figures, not annual levels. `wiki_reviewed` is now December 15, 2026, so pages without their own `checked` date show that date.

## D-037: Stop publishing version 1

- **Date:** 2026-12-15
- **Status:** Accepted: the owner asked that the flagged decisions be addressed. `natsec-wiki/R/post_render.R` deleted; `_quarto.yml`, `R/publish.R`, `R/check_site.R`. Not yet committed; `v1/` leaves the live site at the next publish.
- **Context:** D-002 kept the first version of the wiki on the public site under `v1/`. It was frozen in November 2026 and has had none of the corrections made since. The owner is now sharing the site under his own name and needs everything on it to be correct.
- **Decision:** Version 1 stays in `archive/natsec-wiki-v1/` on the owner's computer and is no longer copied into the build. `publish` no longer requires `docs/v1`.
- **Consequences:** Old links into `v1/` will return "not found" after the next publish. Nothing on the current site linked to it.

## D-038: An economic security topic, and three narrower rules

- **Date:** 2026-12-15
- **Status:** Accepted: the owner asked that the flagged decisions be addressed; the details are Claude's and open to review. `R/helpers.R`, `styles.scss`, `assets/graph.js`, `data/topics.yml`, the `topics` of 21 statutes and one case, `data/usc_links.csv`, `R/build_pages.R`, `in-flux.qmd`, `objections.qmd`. Not yet committed.
- **Context:** A review of earlier decisions found four that were limiting the wiki: no topic for industrial and technology policy (D-026), a rule against dollar figures that the CHIPS pages could not follow (D-011), code links that only GovInfo could supply (D-029), and status notes with no warning when they age.
- **Decision:**
  - An eleventh topic, `economic-security` ("Economic security and technology"), holds the Defense Production Act, export controls, investment screening, the CHIPS laws, and the trade and tariff statutes. `arms-technology` is now "Arms transfers and nonproliferation" and `emergencies` is "Emergency powers and sanctions". The new color, #ba5a48, was picked by a script that maximized its distance from the other ten for normal and red-green color vision; it was not run through the data-viz validator.
  - D-011 now bars only a program's yearly funding level. Amounts a statute sets or appropriates itself may be stated.
  - A law too recent for GovInfo's Code links the House's Code through a `hand` row in `data/usc_links.csv` (`coins-2025`, `graham-sanctions-2026`).
  - The build names any "Check current status" entry last checked more than 14 days ago, and the Laws in flux page gives its oldest and newest check dates. All 33 entries were rechecked on December 15, 2026.
  - The objections page says up front that the fiscal 2027 defense bill it cites is not law.
- **Consequences:** The House's Code site says it is in a temporary format, so those two links may break when it changes; `check` does not test outside links. D-034 (a page for every amending law) stands, eased by the Core marker of D-036. D-022 (two wikis kept in step by hand) is unchanged and cannot be fixed from this repository: the fixes are in a handoff file kept beside this repository, `Documents/handoff-foreign-affairs-wiki-dec15.md`.

