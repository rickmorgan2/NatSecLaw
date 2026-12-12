# Parked: required reports

A "Required reports" page for the NDAA menu: every report to Congress that the NDAA for fiscal 2026 (Pub. L. 119-60) requires, with its deadline, a link to the section, and a status. Built and checked on December 11, 2026, then set aside at the owner's request before it went on the site (D-033 in `../../../DECISIONS.md`). Nothing here is rendered or validated while it sits in this folder.

| File | What it is | Where it goes to restore it |
|---|---|---|
| `ndaa_reports.yml` | 364 reports in 293 sections, one entry each, with `as_of: 2026-12-11` | `data/` |
| `ndaa-reports.qmd` | The page | the `natsec-wiki/` folder |
| `site-changes.patch` | `load_ndaa_reports()` and the status labels in `R/helpers.R`, the `.rep-*` styles, the NDAA menu entry, glossary popups (`_includes/site.html`) and the phone check (`R/check_site.R`) | apply from the repo root |
| `scripts/build.py`, `scripts/yml.py` | The extractor and the YAML writer | not part of the site |

## What the list counts

Reports, plans, strategies, roadmaps and assessments that a section tells someone to send to Congress or its committees, including those the act writes into the U.S. Code. Not briefings, certifications or notices. Section 3111 is left out: it moves the Atomic Energy Defense Act into title 10 and creates no new duties. Deadlines run from enactment (December 18, 2025), including deadlines tied to the acts carried inside it (the State, intelligence and Coast Guard authorizations, SAFER SKIES, DFC, COINS as "this title"). Status is worked out at render time: Public (a link), Due, nothing public (169 as of December 11), Not yet due (91), Depends on an event (76), No date set (27).

## How it was checked

- A script found every "shall submit … to [Congress] a report" clause in the GovInfo text (`PLAW-119publ60.htm`) and took the deadline only from the same sentence, or from the lead-in for a "(2) submit" item.
- Every undated, event-based and inserted-text row was read by hand, and a random 15 were checked against the text. Hand fixes are in `build.py` (`fix()`, `addrow()`): secs. 131, 363, 906, 1070, 1247 (the law says "120 after"), and four the pattern missed (2817, 6403, 6622, 6712).
- Only one public copy was found: GAO-26-108533 (September 29, 2026) for sec. 7401. GAO's June 2026 F-35 report cites the fiscal 2022 mandate, not sec. 166, so it is not linked. Sec. 1707 says the yearly drone-defense report must be posted publicly; no copy was found.

## Known limits

- "From" (who submits) was left off: 50 reports say only "the Secretary" and 10 "the Director", which each section defines.
- The extractor can miss unusual wording; the page says so and links each section.

## To bring it back

1. From the repo root: `git apply natsec-wiki/parked/reports/site-changes.patch`.
2. From `natsec-wiki/`: `git mv parked/reports/ndaa_reports.yml data/` and `git mv parked/reports/ndaa-reports.qmd .`.
3. Recheck: set `as_of`, look again for public copies (GAO first), and update the line in "Use the next bill" if the fiscal 2027 NDAA is law by then.
4. Run `Rscript R/deploy.R check`.

To rebuild the list, put `PLAW-119publ60.htm` from GovInfo at `ss/plaw60.htm` beside an `rp/` folder and run `scripts/build.py`, then `scripts/yml.py`; `yml.py` also needs `rp/titles.json`, a copy of which is in `scripts/`.
