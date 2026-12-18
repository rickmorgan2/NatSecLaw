# Log

Work log, newest first. One `### <task>` entry per unit of work under each date. Written by `/close-up-shop`. Decisions are in `DECISIONS.md`; current state is in `CLAUDE.md` and `natsec-wiki/CLAUDE_README.md`.

---

## 2026-12-18

### Author bio removed, repository linked (committed and published with this entry; D-036)

**Task:** The owner asked to remove all his biographical information from the site, leaving his name linked to his LinkedIn profile.

**What changed**
- `about.qmd`: the author section is one line, "This wiki is written and maintained by Rick Morgan", linked to LinkedIn. The three-paragraph bio, the resume link, and the email (also in Corrections) are gone; corrections go through GitHub issues.
- The author line also links the GitHub repository, at the owner's request.
- `index.qmd`: the byline links LinkedIn instead of the About section.
- `assets/Rick_Morgan_Resume.pdf` deleted, with its `_quarto.yml` resource line and the `.contact-links` style.
- Kept: his name in "How this was made", "How to cite", the license, and the footer.

**Open threads**
- The resume PDF and email stay in the git history of `main` and `gh-pages` and in any copies made while they were live. Removing them from history would need a force push the owner has not asked for.
- Earlier threads as in the December 15 entries.

## 2026-12-15

### Bio edits, and code-link gaps the second audit left (committed and published with this entry; D-035)

**Task:** The owner asked for three wording changes to the bio on About. Two pieces of the second audit, noticed but not finished before it was published, were completed in the same pass.

**What changed**
- `about.qmd`: dropped "Army combat veteran" and the sentence on Reserve service; added the Ph.D.'s focus, "international relations and conflict studies" (the owner's wording); said the FEWS NET and USAID roles were as a contractor, as the resume does; corrected which entries were written from enacted text (the roughly 80 added December 14 and 15).
- Code links that did not reach the sections the study notes say to read: `caatsa-2017` (added 22 U.S.C. 9501 et seq., which holds Secs. 216 and 231), `goldwater-nichols-1986` (added 10 U.S.C. 161 et seq., 619a, and 661 et seq.), `dta-2005` (now the whole chapter), `patriot-2001` (had no code cite; now 50 U.S.C. 1804, 1823, 1861). The Posse Comitatus note links 10 U.S.C. chapter 15.
- Sentences written from memory on the CHIPS, Building Chips, reconciliation, and Case-Church pages were cut or replaced with points sourced to CRS R49031 and RL33803.

**What failed**
- The publish summary of December 15 said the codified-link fix was complete. It covered ranges but had not been compared with the study notes; a script that resolves each cited section and tests it against the page's links found the gaps.

**Open threads**
- As in the next entry. The script compares only sections cited by U.S. Code number; notes that cite an act's own section numbers were read by eye.

### Second audit, CHIPS and Food for Peace pages, codified links, new layout, author page, and flagged decisions (committed and published with this entry; D-035, D-036, D-037, D-038)

**Task:** The owner is starting to share the site under his name and said it has to be correct. He asked for the CHIPS Act and related laws, Food for Peace, a full accuracy and currency check, flags on earlier decisions that limit the wiki, a fresh look at the layout, an author section with his resume and email, and a fix for codified links that opened only one section. He then asked that every flagged decision be addressed.

**What changed**
- Six new entries, each written from the enacted text on GovInfo:
  - `chips-2021` (Title XCIX, FY2021 NDAA, 134 Stat. 4843; route `both`, from H. Rept. 116-617), `chips-science-2022` (Pub. L. 117-167), `building-chips-2024` (Pub. L. 118-105), `sec5949-chips-2022` (FY2023 NDAA, 136 Stat. 3485; route `senate`, from the CREC statement), `reconciliation-2025` (Pub. L. 119-21);
  - `food-for-peace-1954` (Pub. L. 83-480, 7 U.S.C. chapter 41, read in GovInfo's 2025 edition).
  - 9 change records, 14 edges, a `stat_pdfs` row for 139 Stat. 72-401 (the PDF has a cover page, so its first page counts as 71).
- Codified links (D-035): `R/usc_links.R` writes `data/usc_links.csv`; `code_texts()` and `code_cite_md()` in `R/helpers.R`; the build stops if the file is stale. Two laws GovInfo's Code lacks (`coins-2025`, `graham-sanctions-2026`) link the House's Code by `hand` rows.
- Errors found and fixed, each against the primary text:
  - `case-church-1973` cited Sec. 307 of Pub. L. 93-50. The amendment is Sec. 13 of Pub. L. 93-126 (87 Stat. 454, October 18, 1973); the page now covers that and the two July 1 cutoffs (Pub. L. 93-50 sec. 307, Pub. L. 93-52 sec. 108). CRS RL33803 confirms the naming.
  - `insurrection-1807`: the code link opened a "renumbered" stub in chapter 9A. `hyde-india-2006`: cited to 42 U.S.C. 8001, a housing chapter; it is 22 U.S.C. 8001.
  - Ten Stat cites moved from an omnibus act's first page to the provision's page (matching `text_links.csv` and the change records), plus `hughes-ryan-1974` (88 Stat. 1804) and `gfa-2019` (133 Stat. 3060).
  - Wording: Hughes-Ryan's committees (six, then eight); what Holder v. Humanitarian Law Project upheld; "six days apart" for the 1792 militia acts.
- Status, from primary sources where they exist:
  - The December 12 stopgap is H.R. 1520 (enrolled text and BILLSTATUS on GovInfo): Division A runs funding to March 19, 2027; Division E extends the DPA to September 30, 2027 (sec. 110), CISA 2015 to March 19, 2027 (sec. 105), and farm bill authorities, including Food for Peace, through September 30, 2027 (sec. 102). No public law number on GovInfo yet.
  - FY2027 NDAA is H.R. 11244; rule H. Res. 1691 failed December 10, 197 to 224 (BILLSTATUS). Its second rule's failure on December 15 and the cancelled Section 702 vote rest on news reports, and the pages say so.
  - `graham-sanctions-2026`: Executive Order 14436 set the duties and waived them and most sanctions (91 Fed. Reg. 66627, read in full).
  - `wpr-1973`: H. Con. Res. 126 agreed to in the House December 10, 213 to 208 (BILLSTATUS). `reserve-mobilization`: Illinois's suit dismissed as moot April 2026 (news). `pda-506`: CRS figure updated to June 30, 2026.
  - All 33 "Check current status" entries and the nine executive orders were rechecked December 15; `wiki_reviewed` is now 2026-12-15.
- Layout (D-036): Laws in flux in the top bar; glossary under Study guide; manifest under Reference; home page with a byline and six task-named cards; a "Core" marker and filter on the statute list (80 laws on a unit's core path); the bar folds below 1200px.
- `about.qmd`: an author section, resume PDF in `assets/`, email, LinkedIn, "How to cite", and an accuracy section that says what the review did and did not check.
- Flagged decisions (D-037, D-038): version 1 is out of the build and leaves the live site with this publish; an eleventh topic, `economic-security`, with 21 statutes and one case moved to it; D-011 narrowed to yearly funding levels; a build warning for status notes older than 14 days; the objections page says the bill it cites is not law.
- `institutions.yml`: the Defense Department entry notes Executive Order 14347 (Department of War as a secondary title; 10 U.S.C. 111 unchanged as of Pub. L. 119-154).
- Build: 219 statute pages, 9 executive order pages, 12 case pages, 28 who's who entries, 12 study units, 466 edges, 799 source links (721 official). All 189 outside links new or changed before the last additions loaded, except Congress.gov, which refuses scripts.

**Why / decisions**
- A link that redirects is not proof it lands on the right text. Reading each code link's heading is what found the Insurrection Act and Hyde Act errors that the December 14 redirect test passed.
- News reports had the DPA and CISA dates right, but the stopgap's bill number came only from the White House notice; H.R. 6500, which a search returns first, is the September stopgap.
- The details of the layout, the bio, the new topic, and its color were Claude's choices under the owner's general requests, and are recorded as open to his review.

**What failed**
- uscode.house.gov's old `view.xhtml` links return 404; the site is in a "temporary format" with new paths.
- GovInfo's public law link service answers 302 for laws that do not exist, so it cannot show whether a new law is posted; fetch the HTML and look at its size and text.
- The first `stat_pdfs` row for Pub. L. 119-21 was off by one page because of the cover page.
- Editing sources during a render: one check had to be stopped and restarted.

**Open threads**
- The owner should read the bio on About; one sentence ("He has met the laws in this wiki from both ends...") is Claude's characterization, not from the resume.
- Not every section number in the roughly 135 older entries has been compared line by line with the primary text; three such errors turned up in this pass. About says so.
- `Documents/handoff-foreign-affairs-wiki-dec15.md` (beside this repository, not in it) lists the fixes the foreign affairs wiki needs (D-022); that repository is not on this machine.
- When GovInfo posts H.R. 1520 as a public law: add its number to `continuing-resolutions`, Stat cites to its three change records, and a `stat_pdfs` row.
- Watch list in `natsec-wiki/CLAUDE_README.md`: the FY2027 NDAA, Section 702, the 48D tax credit's December 31, 2026 cutoff, the Sec. 5949 FAR rule, the farm bill and Food for Peace's home, and the rest.
- The two House Code links (`coins-2025`, `graham-sanctions-2026`) may break when that site leaves its temporary format.
- The new topic color was not run through the data-viz validator.
- Still open from earlier entries: earlier stopgap records for the DPA and CISA 2015, the remaining laws named only in prose, readable-text links for old pages, the owner's review of the December 14 pages.

**Notes for picking this up**
- A full render takes about six minutes and `check` renders first.
- `Rscript R/usc_links.R` re-asks GovInfo about every cite (about three minutes) and keeps `hand` rows.

## 2026-12-14

### Pages for every changing law, and for seven laws named in prose (committed and published with this entry; D-034, D-030, D-024)

**Task:** The owner asked that every law mentioned in the wiki have its own page, chose full pages for every changing law, then asked for the recommended follow-up: pages for laws named in prose that changed a wiki law, plus the Export Administration Act of 1979.

**What changed**
- 76 new statute entries in two new files, `data/statutes/12_changing_laws_to_1979.yml` (26) and `13_changing_laws_from_1980.yml` (50):
  - the 68 laws D-030 had left as named-only `law` records;
  - `war-end-1921` (Pub. Res. 64, 66th Cong., 41 Stat. 1359), added because `sedition-1918` needs a record naming what repealed it;
  - seven laws named in prose: `emergency-banking-1933`, `title18-amendments-1951`, `eaa-1979`, `ifsa-2006`, `itrshra-2012`, `state-authorities-2017`, and a `continuing-resolutions` series page citing Pub. L. 119-103.
- `data/changes.yml`: 80 records switched from `law` to `by` (none named-only now); 12 new records:
  - the 1921 repeal and revival (2);
  - FY2026 NDAA sec. 8744 extending the BUILD Act to December 31, 2031 (route `senate`, from the CREC H5571 statement);
  - 1933 to TWEA, 1951 to the COMINT act, 1985 and 2018 to the Export Administration Act, 2006 and 2012 to the Iran Sanctions Act, 2016 to the Foreign Service Act;
  - Pub. L. 119-103 Div. B secs. 2004 and 2011 (DPA, CISA 2015).
- `data/edges.csv`: 121 new edges. 80 were generated from the converted records (relation from the action, note from the record's first sentence); 41 were written by hand: parts of acts, annual acts to their series, successors, and the new records.
- `data/cases.yml`: `zivotofsky-2015` now names `fraa-2003` (Sec. 214(d)).
- `data/study/units.yml`: every new page added to one unit's further reading. Text links added from `iran-sanctions-1996`, `twea-1917`, `ecra-2018`, `eaaa-1985`, a `fsa-1980` NDAA record, and Unit 11's answer.
- `R/helpers.R` `stat_pdfs`: rows for Pub. L. 119-75 (140 Stat. 173-739) and 119-103 (140 Stat. 987-1010). Six hand-written `link/statute/139|140` source URLs (sec8005, sec7008, fmf, imet, pko-551, usai-2016) re-pointed to PDF pages.
- Verification:
  - Each entry was checked against its GovInfo text: the Statutes at Large scan (via `pdftotext`) before 1995, the public law HTML since.
  - A script compared every entry's and record's law number, date, and first page with GovInfo granule metadata. Remaining flags are all explained: laws that share a first page with a neighbor, provisions cited at their section page, and acts inside omnibus laws, cited where the act begins.
  - GovInfo's metadata dates Pub. L. 91-672 January 11, 1971; the scan says January 12, which the wiki uses.
  - All 168 U.S. Code links resolve. All 903 GovInfo URLs on the site resolve after the `stat_pdfs` fix.
- Build: 213 statute pages, 9 executive order pages, 12 case pages, 28 who's who entries, 12 study units, 452 edges, 743 source links (666 official). Check: 264 pages, 0 broken links; phone: 19 pages, 0 problems.

**Why / decisions**
- D-034 supersedes D-030's named-only records and settles D-024's open question: continuing-resolution extensions are recorded under the `continuing-resolutions` series page.
- Status choices avoid inventing records for laws whose repealer has no page:
  - laws spent through the laws they amended are `lapsed` (the 1800 act, the 1906 deficiency act, the General Appropriation Act, 1951, the Rhodesian chrome act, the FY1998 foreign operations act, the Line Item Veto Act, the 1921 resolution);
  - `neutrality-1818` stays `in-force` as recodified, matching `neutrality-1794`.
- Codifying laws (Titles 18 and 31) use layer `framework`; `code` stays for the four title overview pages.
- Restatements (Revised Statutes 1874, Criminal Code 1909, Pub. L. 87-651) stay one-line mentions, per the owner's agreement to the recommendation.

**What failed**
- An earlier draft claimed things the texts did not support. Each was caught by reading the law, and fixed or cut:
  - the 1975 act requiring human rights reports;
  - the 1974 act "cutting off" Turkey aid (it was a suspension, which the President could delay to February 5, 1975);
  - a WCPD URL for the 2002 signing statement (the statement is granule `Pg1658-2`, not `Pg1658`);
  - "Division B" for the Nance-Donovan arms control act;
  - "1985 diplomatic security law" (it was 1986).
- `deploy.R check` tests only internal links, so it never caught the dead volume 140 links. Test GovInfo links with a separate script (HEAD request, no redirects; 400 means dead).

**Open threads**
- **Foreign affairs wiki (D-022):** apply this session's shared-law changes there. It isn't on this machine (`../foreign-affairs-wiki/` is missing). That means:
  - the audit corrections, including the Smith-Mundt and status-note fixes in the entry below;
  - the December 12 stopgap updates to `sfops-approps-annual`, `sec7008-coup`, `fmf`, `imet`, `pko-551`, and `millennium-challenge-2003`;
  - pages for any of today's new laws it also covers.
- **The December 12, 2026 continuing resolution:** when GovInfo posts it, add its number and text to `continuing-resolutions`, records for its DPA and CISA 2015 extensions (reported as September 30, 2027 and March 19, 2027, not yet confirmed), and a `stat_pdfs` row.
- **Missing records:** earlier 2025 and early-2026 stopgaps that extended the DPA and CISA 2015.
- **Laws named in prose that changed no entry**, now the candidate list in `CLAUDE_README.md`: War Crimes Act, Foreign Service Act of 1946, the 2022 Ukraine lend-lease act, Byrd and Clark amendments, Statutory PAYGO, and the FY2011 NDAA (belongs in `ndaa_acts.yml`).
- **Readable text:** most new pre-1995 pages have only the scan; no `text_links.csv` rows yet.
- **Owner review:** look over the 76 new pages on the live site, especially the topic and layer assignments and the edge notes generated from records.
- **Watch list:** see `CLAUDE_README.md`, rechecked December 14; `pepfar-2003` added.
- **Carried forward from the entries below and from December 11**, still open:
  - link the foreign affairs wiki from the home or About page;
  - 31 laws with no change records (CAATSA and others);
  - FY2026 NDAA secs. 911 and 916 on Goldwater-Nichols;
  - 10 U.S.C. 130f and the FY2014 NDAA;
  - five scanned opinions and signing statements on other NDAAs;
  - the COINS Act final rule (about March 13, 2027);
  - executive orders 11858 and 14105;
  - the unverified items (Formosa Resolution repeal, Boland I section, first enactment of Secs. 7008 and 8005, USAI's account, Who's who text);
  - `docs/v1/`, the About author section, the old `house-knowledge` link;
  - the Issues for Congress balance review and layer review;
  - required reports (D-033, parked);
  - refreshing `vis-network.min.js`.
- No local server is running.

**Notes for picking this up**
- `stat_pdfs` rows need the Stat page printed on page 1 of the PDF; Pub. L. 119-60's PDF has a cover page, so its row starts at 717.
- `R/build_pages.R` still accepts `law` records, but none remain; use `by`.

### Full audit of the wiki (committed and published with the entry above)

**Task:** A fresh audit of completeness and accuracy at the owner's request.

**What changed**
- Citations checked by script:
  - every Statutes at Large cite in 146 entries and 265 change records, against GovInfo granule metadata (law number, date, page);
  - all 104 U.S. Code links;
  - the nine executive orders, against the Federal Register API, including later orders that amend them.
  - One fix: `defense-approps-annual` 140 Stat. 174 → 175 (Division A begins on 175).
- Every statute, order, and case entry was read. Fixes:
  - `intel-oversight-1980` no longer claims the statutory covert action definition (it came with `iaa-1991`);
  - `sec394-cyber-2018` and `boland-1982` now link `iaa-1991`, and their two edges were re-targeted from `intel-oversight-1980` to `iaa-1991`;
  - `patriot-2001`: 18 U.S.C. 2339A dates from 1994, and AEDPA added 2339B;
  - `smith-mundt-1948`: the Voice of America began in 1942.
- Suspected and disproved: that Pub. L. 117-110 sec. 6 changed Global Magnitsky's human rights standard. It only repealed the sunset, as the wiki says.
- Status updates after the December 11 lapse:
  - the December 12 stopgap (through March 19, 2027), on the two appropriations series, sec8005, sec7008, fmf, imet, pko-551, and millennium-challenge-2003;
  - the DPA and CISA 2015 dates as reported, marked unconfirmed;
  - `ndaa-annual` (a House vote to begin debate failed December 10);
  - Section 702 (still lapsed);
  - `usai-2016`.
  - Sources: Government Executive, NBC, Breaking Defense, Hunton, NARFE, Politico Pro.

**Why / decisions**
- The stopgap's text wasn't on GovInfo, so the DPA and CISA 2015 dates are attributed to news reports and keep "Check current status."

**Open threads**
- Not re-read this pass: the 265 change-record descriptions (their citations all check out), the study units, glossary, Who's who, and the top-level pages.

### Leahy and Foreign Service Act corrections from the foreign affairs wiki (committed in 753e31d; published with the entries above)

**Task:** Apply two shared-law corrections verified in the foreign affairs wiki (its D-003: a fix to a shared law's facts is made in both).

**What changed**
- `leahy-laws`: year 1996, not 1997. New "enacted" record for the FY1997 foreign operations act (Pub. L. 104-208, Title II, International Narcotics Control heading, 110 Stat. 3009-133), which barred counternarcotics aid to abusive units. The FY1998 record (Pub. L. 105-118) is now "amended", extending the bar to all of the act's funds. Checked against the GovInfo text of Pub. L. 104-208.
- `fsa-1980`: up-or-out is carried forward from the Foreign Service Act of 1946 (secs. 633-634, 60 Stat. 999), not created by the 1980 act; sec. 607 (22 U.S.C. 4007) extends it to the Senior Foreign Service.
- `natsec-wiki/CLAUDE_README.md`: inventory year; totals now 265 change records (179 from other laws).
- Check: built 137 statute pages, 9 executive order pages, 12 case pages, 28 who's who entries, 12 study units, 331 edges, 558 source links (493 official). Links: 188 pages, 0 broken; phone: 19 pages, 0 problems.

**Open threads**
- Publish these changes (`Rscript R/deploy.R publish`); until then the live site still dates the Leahy Laws to 1997.
- Link to the foreign affairs wiki, now live at https://rickmorgan2.github.io/foreign-affairs-wiki/, from the home or About page.
- Both wikis are served from rickmorgan2.github.io, so they share browser storage. The foreign affairs wiki is prefixing its study-progress keys (`fa-`) so the two don't overwrite each other; this wiki's keys (`wiki-read-`, `wiki-box-`, `wiki-card-`) can stay as they are.
- All threads in the December 11 entry stay open except the first: 83a81fa was published December 12 (see below).

## 2026-12-12

### Statutes tile reworded, and the December 11 edit published (committed in d5bfbc1, published in 2d77c31)

**Task:** Say on the home page's Statutes tile that it covers the laws in the wiki, not any law, and publish.

**What changed**
- `natsec-wiki/index.qmd`: the tile now reads "Look up a law the wiki covers: its bottom line, key provisions, status, and official text."
- Published with 83a81fa (the objections page without "so that staff know what to ask"). Check: 188 pages, 0 broken links; 19 phone pages, 0 problems; gh-pages 222577f. Both changes confirmed on the live site.

**Why / decisions**
- The foreign affairs wiki, built the same session in its own repository (D-022), was left out of this publish at the owner's request.

**Open threads**
- Carried into the December 14 entry above.

## 2026-12-11

### Signing-statement objections pilot, and a required-reports page parked (pilot committed in 665ef7c, published in 5be6d24; reports parked in this commit; D-032, D-033)

**Task:** Track how NDAA signing-statement objections were carried out (a pilot), then try a page listing every report the NDAA requires, with its status.

**What changed**
- Objections pilot (D-032): `data/objections.yml` and `objections.qmd`, in the NDAA menu. All 59 sections named in the fiscal 2026 statement, with what each does and when it is due; seven follow-ups (FY2026 secs. 1622 and 364 "likely overdue", 1249 and 1268 "not tested so far", 1032 to 1035 "followed so far", 8521 "under way"; FY2014 sec. 1035 "not carried out"). Signing notes added to `coins-2025`, `cg-auth-2025`, `tera-2022`, `iaa-2026`, `state-auth-2026`, and the FY2018 sec. 1631 record. Checked against the statements on GovInfo, Pub. L. 119-60 and 113-66, the 2014 House hearing, H. Rept. 113-569, and the House and Senate FY2027 bills. Check: 188 pages, 0 broken links; 19 phone pages, 0 problems.
- The owner then cut "so that staff know what to ask" from the page's opening (83a81fa).
- Required reports, built and then parked at the owner's request: `natsec-wiki/parked/reports/`, with the data (364 reports in 293 sections of Pub. L. 119-60), the page, the site changes as a patch, the extractor scripts, and a README on restoring it. Never on the site; the working tree is back to 83a81fa.

**Why / decisions**
- Owner's choices for the reports page: reports only (not briefings, certifications or notices), fiscal 2026 first, and a status worked out from the deadline. It never says "late", because most reports to the defense, intelligence, foreign affairs and spending committees are never made public (Pub. L. 117-263, sec. 7242).
- "Likely overdue" on the objections page is inferred from the compromise FY2027 bill, which is not law.

**What failed**
- Fetching gao.gov, NPR, Roll Call and others with a browser user agent was blocked as unauthorized; don't retry it. GovInfo and web search work.
- A regex pass over the law caught briefings and took deadlines from neighboring sentences; the parked scripts work clause by clause instead. The GPO text has two malformed headings ("SEC. 248 <<NOTE>> ." and "SEC. 345"), which merged sections until the pattern allowed for them.

**Open threads**
- **83a81fa is not published:** the live objections page still has the old sentence. Publish with `Rscript R/deploy.R publish`.
- Check by hand (they refuse scripts): the GAO B-326013 link and the Center for Constitutional Rights page cited on the objections page.
- The objections follow-ups date quickly; they are on the watch list.
- Required reports (D-033, proposed): restore when the owner is ready; recheck `as_of` and look for public copies first.
- **The continuing resolution expired December 11, 2026.** Recheck `defense-approps-annual`, `sfops-approps-annual`, `sec8005-transfer`, `sec7008-coup`, `fmf`, `imet`, `pko-551`, `millennium-challenge-2003`, `dpa-1950`, and `cisa-2015`. Not rechecked this session.
- FY2027 NDAA: when enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, and update `ndaa-annual` and the fiscal 2027 section of `ndaa-history.qmd`.
- The rest of the watch list in `natsec-wiki/CLAUDE_README.md`, including the nine executive orders.
- Change records: 31 laws showed none when counted December 10; some, such as CAATSA, CISADA, and the Millennium Challenge Act, have later amendments. FY2026 NDAA secs. 911 and 916 (Goldwater-Nichols) are not recorded.
- 68 changing laws have no page (D-030). Short-term extensions staying citations is still proposed, not confirmed (D-024).
- 10 U.S.C. 130f (notice of sensitive military operations): add the FY2014 NDAA to `data/ndaa_acts.yml`, with its explanatory statement, first.
- Five older Supreme Court opinions are scans; readable text offered, not answered. Signing statements on NDAAs other than fiscal 2014, 2018, 2020, and 2023 to 2026 have not been checked.
- COINS Act: Treasury's final rule due about March 13, 2027. GovInfo's Code does not hold 50 U.S.C. 4581-4589 yet.
- Executive orders not included: 11858 (CFIUS) and 14105 (outbound investment); other candidates in `CLAUDE_README.md`.
- Owner review on the live site: the five laws and six orders added recently, the change cards, the arrow colors, Ctrl-click, and the two new pages.
- `assets/vis/vis-network.min.js` must be refreshed if the visNetwork package's copy changes (D-027).
- The statute data files keep their old domain names; renaming them is optional.
- Foreign affairs and assistance: the entries stay here (D-022); whether a separate wiki still happens is open.
- Suggested earlier and not decided: tighter statute pages, one data file per statute, splitting `CLAUDE_README.md`, a `tools/` folder for the GovInfo verification scripts, a shared engine for a second wiki, and the "Better know a district" tagline.
- Unverified: the 1955 Formosa Resolution's repeal in 1974; Boland I's section number; the first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- `docs/v1/` (version 1) is still published but not linked; decide whether to keep it.
- About page author section: waiting on the owner's bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Review the 31 Issues for Congress for balance (owner); review the layer assignments (D-005); spot-check Congress.gov and CRS links by hand.
- A local `deploy.R open` (from Open wiki.cmd, started 8:36 PM) was still serving when this entry was written; it was not started by Claude and was left running.

**Notes for picking this up**
- Local `docs/` may hold a stray `ndaa-reports.html` from a one-page test render; the next full render clears it.

### Executive orders and signing statements explained (committed in a8920ce, published in df085c4; D-028)

**Task:** Correct the wiki's claim that laws depend on executive orders, then explain how orders and signing statements relate to the laws.

**What changed**
- Wording fixed on the home, Statutes, and About pages, the glossary, and the `order` layer's description (f8100e1, published in d7d0438). The graph's links already ran from order to law.
- New page `orders-statements.qmd`, in the Reference menu: laws, orders, and signing statements compared; the three jobs the nine orders do; what Congress and the courts can do about an order; how to read one; and how much signing statements matter. Its list of statements comes from the `signing` fields, so it grows with them.
- Links to it from order pages, signing statement sections, Units 1 and 5, the NDAA page, the study guide, and About. Unit 1 gained an objective and two review questions.
- Checked against: the U.S. Code and Statutes at Large on GovInfo; the orders' text (13491, 13492, 13823, and eight of the nine with pages); Hamdan, Clinton v. City of New York, and Zivotofsky in the U.S. Reports; the 2002 signing statement; GAO B-308603; the Justice Department's 1993 and 2000 opinions; and CRS RL33667. All 16 outside links returned 200.
- Build: 137 statute pages, 9 executive order pages, 12 case pages, 12 study units, 331 edges, 558 source links (493 official). Links: 187 pages, 0 broken. Phone: 18 pages, 0 problems. The new pages were rendered one at a time; the next publish runs the full render.

**Why / decisions**
- The owner pointed out that laws don't depend on orders. D-028's test for which orders get a page had the same error and is reworded.

**Open threads**
- The owner asked whether the wiki should track how NDAA signing-statement objections were carried out. Decided the same day: a pilot (D-032).
- **The continuing resolution expires today, December 11, 2026.** Recheck `defense-approps-annual`, `sfops-approps-annual`, `sec8005-transfer`, `sec7008-coup`, `fmf`, `imet`, `pko-551`, `millennium-challenge-2003`, `dpa-1950`, and `cisa-2015`. Not rechecked this session.
- FY2027 NDAA: when enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, and update `ndaa-annual` and the fiscal 2027 section of `ndaa-history.qmd`.
- The rest of the watch list in `natsec-wiki/CLAUDE_README.md`, including the nine executive orders.
- Change records: 31 laws showed none when counted December 10; some, such as CAATSA, CISADA, and the Millennium Challenge Act, have later amendments. FY2026 NDAA secs. 911 and 916 (Goldwater-Nichols) are not recorded.
- 68 changing laws have no page (D-030). Short-term extensions staying citations is still proposed, not confirmed (D-024).
- 10 U.S.C. 130f (notice of sensitive military operations): add the FY2014 NDAA to `data/ndaa_acts.yml`, with its explanatory statement, first.
- Five older Supreme Court opinions are scans; readable text offered, not answered. Signing statements on the other NDAAs have not been checked.
- COINS Act: Treasury's final rule due about March 13, 2027. GovInfo's Code does not hold 50 U.S.C. 4581-4589 yet.
- Executive orders not included: 11858 (CFIUS) and 14105 (outbound investment); other candidates in `CLAUDE_README.md`.
- Owner review on the live site: the five laws and six orders added today, the change cards, the arrow colors, and Ctrl-click.
- `assets/vis/vis-network.min.js` must be refreshed if the visNetwork package's copy changes (D-027).
- The statute data files keep their old domain names; renaming them is optional.
- Foreign affairs and assistance: the entries stay here (D-022); whether a separate wiki still happens is open.
- Suggested earlier and not decided: tighter statute pages, one data file per statute, splitting `CLAUDE_README.md`, a `tools/` folder for the GovInfo verification scripts, a shared engine for a second wiki, and the "Better know a district" tagline.
- Unverified: the 1955 Formosa Resolution's repeal in 1974; Boland I's section number; the first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- `docs/v1/` (version 1) is still published but not linked; decide whether to keep it.
- About page author section: waiting on the owner's bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Review the 31 Issues for Congress for balance (owner); review the layer assignments (D-005); spot-check Congress.gov and CRS links by hand.
- Parked lenses: the items in `parked/members/README.md`.
- No local server is running.

**Notes for picking this up**
- GAO's site refuses scripts, but GovInfo holds GAO reports through 2008 (`GAOREPORTS` collection).
- The Federal Register API limits bursts of requests (429); GovInfo's `FR-<date>` pages have the same text.

### Five amending laws and six executive orders (committed in ab54db8, published in 742f636; D-028, D-030)

**Task:** Give pages to five of the laws the amendment research had only named, and to six more executive orders.

**What changed**
- Five statute pages: `omnibus-trade-1988`, `911-act-2007`, `iaa-2010`, `internal-security-1950`, `nppa-1994`. Each was read in the law itself (GovInfo public law text or the Statutes at Large scan) and, for what remains in force, the 2024 U.S. Code notes.
- Six order pages: `eo-13224`, `eo-13603`, `eo-13637`, `eo-13873`, `eo-14086`, `eo-14117`, from the Federal Register text. Status is from the Federal Register's disposition notes plus the orders that amended each: 13886 (2019) rewrote 13224; 14391 and 14427 (2026) amended 13603; 14383 (2026) amended 13637.
- `changes.yml`: 7 records that named these laws now use `by`; 11 new ones, including the Exon-Florio and Berman amendments on `dpa-1950`, `ieepa-1977`, and `twea-1917`, and what is left of the 1950 act. One more NDAA record (FY2006 sec. 1053), with its route checked in H. Rept. 109-360.
- 35 edges; further reading in Units 2, 5, 6, 7, and 11; Who's who links; readable-text links for the six orders; links from the Defense Production Act, Arms Export Control Act, FIRRMA, AEDPA, and EO 12333 pages.
- Totals: 137 statutes, 9 executive orders, 331 edges, 264 change records (86 from 21 NDAAs, 178 from other laws). 68 changing laws have no page.
- Checks: every new outside link returned 200. The full check passed: 186 pages, 0 broken links; 17 phone pages, 0 problems.

**Why / decisions**
- The owner asked for both sets. Order pages follow D-028's test: the order carries out a law here, or covers a subject no statute does.
- `internal-security-1950` is "partly expired" rather than "repealed": two of its crimes and its rewrite of 18 U.S.C. 793 are still law, and "repealed" would hide it from "Current law only".
- `nppa-1994` shares Pub. L. 103-236 with other titles that have no page, so the build's check that a law with a page is cited by id skips that number.

**What failed**
- The Federal Register's disposition notes for EO 13224 omit the 2019 order that rewrote its section 1. Read the amending orders; don't rely on the notes alone.

**Open threads**
- **The continuing resolution expires today, December 11, 2026.** Recheck `defense-approps-annual`, `sfops-approps-annual`, `sec8005-transfer`, `sec7008-coup`, `fmf`, `imet`, `pko-551`, `millennium-challenge-2003`, `dpa-1950`, and `cisa-2015`. Not rechecked this session.
- FY2027 NDAA: when enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, and update `ndaa-annual` and the fiscal 2027 section of `ndaa-history.qmd`.
- The rest of the watch list in `natsec-wiki/CLAUDE_README.md`, including the nine executive orders.
- Change records: 31 laws showed none when counted December 10; some, such as CAATSA, CISADA, and the Millennium Challenge Act, have later amendments. FY2026 NDAA secs. 911 and 916 (Goldwater-Nichols) are not recorded.
- 68 changing laws have no page (D-030). Short-term extensions staying citations is still proposed, not confirmed (D-024).
- 10 U.S.C. 130f (notice of sensitive military operations): add the FY2014 NDAA to `data/ndaa_acts.yml`, with its explanatory statement, first.
- Five older Supreme Court opinions are scans; readable text offered, not answered. Signing statements on the other NDAAs have not been checked.
- COINS Act: Treasury's final rule due about March 13, 2027. GovInfo's Code does not hold 50 U.S.C. 4581-4589 yet.
- Executive orders not included: 11858 (CFIUS) and 14105 (outbound investment); other candidates in `CLAUDE_README.md`.
- Owner review on the live site: the new pages, the change cards, the arrow colors, and Ctrl-click.
- `assets/vis/vis-network.min.js` must be refreshed if the visNetwork package's copy changes (D-027).
- The statute data files keep their old domain names; renaming them is optional.
- Foreign affairs and assistance: the entries stay here (D-022); whether a separate wiki still happens is open.
- Suggested earlier and not decided: tighter statute pages, one data file per statute, splitting `CLAUDE_README.md`, a `tools/` folder for the GovInfo verification scripts, a shared engine for a second wiki, and the "Better know a district" tagline.
- Unverified: the 1955 Formosa Resolution's repeal in 1974; Boland I's section number; the first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- `docs/v1/` (version 1) is still published but not linked; decide whether to keep it.
- About page author section: waiting on the owner's bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Review the 31 Issues for Congress for balance (owner); review the layer assignments (D-005); spot-check Congress.gov and CRS links by hand.
- Parked lenses: the items in `parked/members/README.md`.
- No local server is running.

**Notes for picking this up**
- The Federal Register API (`federalregister.gov/api/v1`) answers scripts; `raw_text_url` gives an order's full text.
- uscode.house.gov now answers scripts too, in a "temporary format", and is more current than GovInfo's 2024 Code (it was through Pub. L. 119-154, December 2, 2026). Useful for research; links still go to GovInfo.

## 2026-12-10

### Main later changes, graph colors, and Ctrl-click (committed in 8648c72, published in a66fdbe; D-030, D-031)

**Task:** Say on each statute page that its list of changes is partial, research the main changes to the laws that showed none, and fix the knowledge graph's arrows, popup, and selection.

**What changed**
- `changes_scope()` in `R/build_pages.R` opens "Changes by later laws" with a line saying the list covers the main changes, linking GovInfo's U.S. Code. It is on 114 pages; orders, the Constitution, Code titles, and the annual series have none.
- 112 new records (253 in all, on 94 laws, up from 141 on 72): all 16 framework laws that showed none, and the arms sales, aid, and State Department laws. Each was checked against the GovInfo Code's amendment notes and the law itself, and NDAA routes against the explanatory statements. All 242 new links returned 200.
- A record may name a changing law that has no page (`law`, `public_law`, `date`). 13 edges.
- Text fixes found on the way: the Neutrality Act's status note (the 1818 act repealed and reenacted it), the Espionage Act's note on section 798, the Taiwan drawdown on `pda-506`, and a Code link for CIPA (`usc_path` may now be a full URL).
- Graphs: `relation_colors` has one distinct color per relationship; `wikiGraphLines()` in `_includes/site.html` keeps lines about two pixels wide at any zoom; `relation_key()` draws large legend arrows; the popup style (`graph_tip_style`) sits above the panel; Ctrl-click in `assets/graph.js` adds a highlighted law's connections.
- Checks: 175 pages, 0 broken links, 17 phone pages, 0 problems. Ctrl-click and the popup were tested with real mouse events, locally and on the live site.

**Why / decisions**
- The owner asked whether every amendment was covered. GovInfo listed 316 later amendments to 88 measurable sections against 93 recorded; many only renumber, so the goal is the main changes, said plainly (D-030).
- Arrow colors failed at low zoom mostly because lines were half a pixel wide. The old colors also failed the validator even for full-color vision.

**What failed**
- `taskkill /IM python.exe` was blocked, rightly, since it would stop every Python process. Find the server by its port and stop that one.
- Screenshots that capture beyond the window blank the vis.js canvas.

**Open threads**
- See the newest entry.

### Executive orders, signing statements, and readable text (committed in 0f3f3f9, published in 9f8d047; D-028, D-029)

**Task:** Add a few executive orders and signing statement notes, and a readable copy beside every scanned law.

**What changed**
- Three order pages (`eo-12333`, `eo-13526`, `eo-13818`) and the `order` layer, with its own band in the layered graph.
- Signing statement notes on `dta-2005`, `caatsa-2017`, and the FY2012 NDAA record on `aumf-2001` (`signing` field).
- "Readable text" links: built for laws since 1995, listed in `data/text_links.csv` for older ones; "Enacted (scan)" marks page images. Six laws have only the scan.
- 16 dead GovInfo links fixed (`stat_pdfs` for Statutes at Large pages the link service cannot open).
- Glossary entries for enacted text, codified text, executive order, and signing statement.

**Why / decisions**
- D-028 and D-029. The Federal Register had published 297 orders since January 20, 2025, so a full list would swamp the statutes.

**Open threads**
- See the newest entry.

### COINS Act, fuller NDAA history and glossary, richer flashcards (committed in 449c81f, published in 6701174)

**Task:** The owner's seven-part list.

**What changed**
- `coins-2025`, the Comprehensive Outbound Investment National Security Act, with a `dpa-1950` change record.
- `ndaa-history.qmd`: each act opens with a one-sentence summary (`highlights` in `ndaa_acts.yml`), and each change is a card: the law, what changed, how it got in, and what has happened since.
- Glossary: every term has a short popup `definition` and a fuller `more` for the glossary page and flashcards.
- `ndaa.qmd`, "Anatomy of the act": each division is a block with its titles nested inside, plus a "Where to look" table; rows stack on phones.
- Flashcards: key provisions, why it matters, and where it stands; NDAA terms joined the deck.
- About page: removed the nonpartisan sentence.

**Open threads**
- See the newest entry.

### Ride-along NDAA divisions, statute-page graphs, and graphs that hold still (committed in 34d04bc, published in e34515c; D-020, D-024, D-027)

**Task:** Add the three bills that rode on the FY2026 NDAA, stop the knowledge graph from moving on its own, give each statute page its own graph, and make the owner's About and Manifest page edits.

**What changed**
- Three entries from the FY2026 NDAA (Pub. L. 119-60), each checked against the act's GovInfo text and the explanatory statement (Congressional Record, December 10, 2025, H5571):

| Entry | Division, sections, page | Route | Records on existing entries |
|---|---|---|---|
| `state-auth-2026` | E, secs. 5001-5608, 139 Stat. 1560 | Senate (Division J of S. 2296; the statement also cites three House Foreign Affairs bills) | `state-basic-1956`: bureaus, assistant secretaries, and the Under Secretaries for Management and Political Affairs written into Sec. 1 (secs. 5111-5162) |
| `iaa-2026` | F, secs. 6001-6806, 139 Stat. 1606 | Senate | `nsa-1947`: Title LXIV ended the National Counterproliferation and Biosecurity Center and the Office of Engagement and repealed the Director's power to create new centers (secs. 6402, 6404, 6405), both from IRTPA secs. 1022 and 1023 |
| `cg-auth-2025` | G, secs. 7001-7701, 139 Stat. 1658 | Both bills | none |

  - 7 edges; further reading in Units 10, 6, and 8; the NDAA page's ride-along list links all three.
- Graphs hold still (D-027): `assets/graph.js` turns physics off once the layout settles and no longer turns it back on when leaving the layered view; `mini_graph()` in `R/helpers.R` does the same for the unit graphs.
- Statute-page graphs (D-027):
  - `statute_graph_md()` in `R/build_pages.R` writes a "Knowledge graph" section below Connections: the law, every law and case linked to it, the links among them, a legend, and "Open it in the full knowledge graph" (`graph.html?focus=<id>`). It replaces the "See this statute in the knowledge graph" line.
  - The data goes into each page as JSON, drawn by the new `assets/statute-graph.js` with `assets/vis/vis-network.min.js`, copied from the visNetwork package (vis 9.1.0). Both files are listed under `resources` in `_quarto.yml`.
  - `styles.scss`: `.statute-graph`, a scoped tooltip style, a shorter canvas on phones, and hidden in print.
- About page: removed the audience line, the sentence on copying and adapting, and the suggested citation; the heading is now "License". D-020's status notes the change.
- Manifest page: dropped Project files and the table of contents; the documents table is set to full width and scrolls sideways on narrow screens. It now spans 1,135 of 1,400 pixels.
- Totals: 131 statutes, 264 edges, 12 cases, 139 change records (74 from 21 NDAAs, 65 from other laws), 83 study notes. The `CLAUDE_README.md` inventory was regenerated, and its architecture list names the two new asset files.
- Checks:
  - The full check before the About and Manifest edits: 171 pages, 0 broken links; 15 phone pages, including two statute pages with graphs, 0 problems.
  - A browser test with chromote: the `nsa-1947` graph draws, the new link is present and the old one gone, the main graph's node positions were identical 4 seconds apart, and there were no script errors.
  - The publish reran the full check: 171 pages, 0 broken links; 15 phone pages, 0 problems (`gh-pages` b426ff0, main e34515c). Live checks returned 200 for the three new pages, `about.html`, `manifest.html`, and both graph assets; the live `nsa-1947` page has the graph data and the new link.

**Why / decisions**
- D-027: the owner disliked the graph moving without input and asked for each statute's graph under Connections with a link to the main graph.
  - The statute graphs are prebuilt data rather than an R chunk per page because only 24 pages run R today; giving 128 more pages R chunks would add several minutes to every render.
- The three divisions became entries at the owner's request. The records on the State Department Basic Authorities Act and the National Security Act follow D-024's rule that changes to entries are recorded.

**What failed**
- The first statute graphs drew every node as the page's own law. Inside `tibble()`, `id` meant the new column, not the function argument, so the check for the page's own law was true for every row. Fixed with `focal_id`.
- A browser test that served `docs/` with servr in the same R process timed out in chromote's `Page.navigate`; serving it from a separate `python -m http.server` worked.
- chromote's screenshot by selector captured the top of the page for an element below the fold; capturing by page coordinates (`Page$captureScreenshot` with `clip` and `captureBeyondViewport`) worked.
- A Python edit to `_quarto.yml` failed on its CRLF line endings; the Edit tool worked.

**Open threads**
- Owner review on the live site: the statute-page graphs, the three new entries, the eleven entries added earlier today, the topic assignments in practice, and the new colors.
- `assets/vis/vis-network.min.js` must be refreshed if the visNetwork package's copy changes (D-027). Only two statute pages with graphs are in the phone and script-error check.
- Other FY2026 NDAA material not yet entries: Division H's other matters, including the Comprehensive Outbound Investment National Security Act, named on the NDAA page.
- 10 U.S.C. 130f (notice of sensitive military operations): add the FY2014 NDAA to `data/ndaa_acts.yml`, with its explanatory statement, first.
- Candidates still open (`CLAUDE_README.md`): the 1994 law that moved Symington-Glenn into the AECA, the 1982 Title 31 recodification, continuing resolutions (whether short-term extensions stay citations is proposed in D-024, not confirmed), the AECA's other amendments, the Trade Act's 1979 rewrite of Section 301, and statutes such as ECPA, the Intelligence Identities Protection Act, Section 1202, the BUILD Act, PEPFAR, and the 2012 Magnitsky Act.
- The statute data files keep their old domain names (`01_war_powers.yml` and so on); renaming them is optional.
- FY2027 NDAA: when it is enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, update `ndaa-annual`, and update the fiscal 2027 section of `ndaa-history.qmd`.
- Watch list in `natsec-wiki/CLAUDE_README.md`, not rechecked this session. The continuing resolution expires December 11, 2026; recheck the appropriations entries, `dpa-1950`, and `cisa-2015` after it, along with the three entries added December 9.
- Foreign affairs and assistance: the entries stay here (D-022); whether a separate wiki still happens is open.
- Suggested earlier and not decided: tighter statute pages, a flag for amending acts, one data file per statute, splitting `CLAUDE_README.md`, a `tools/` folder for the GovInfo verification scripts, and a shared engine for a second wiki.
- Unverified: the 1955 Formosa Resolution's repeal in 1974 (the reason a claim was dropped from `aumf-iraq-2002`); Boland I's section number; the first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- `docs/v1/` (version 1) is still published but not linked; decide whether to keep it.
- About page author section: waiting on the owner's bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Suggested, not decided: the "Better know a district" tagline.
- Review the 31 Issues for Congress for balance (owner); review the layer assignments (D-005); spot-check Congress.gov and CRS links by hand.
- Parked lenses: the items in `parked/members/README.md`.
- No local server is running.

**Notes for picking this up**
- To test pages in a browser, serve `docs/` from a separate process (`python -m http.server 4377 --bind 127.0.0.1 --directory docs`) and drive it with chromote.
- In the FY2026 explanatory statement, a division's heading reads "Secs. NNNN-NNNN--Title".

### Topics replace domains, eleven laws added, and footer edits (committed in b09b38e and b89e4d6, published in 8fe2055 and 25f5669; D-024, D-026)

**Task:** Replace the one-per-law domains with topics that allow overlap, apply the owner's footer and home page notes, add more laws ("expand, include more relevant laws"), and publish.

**What changed**
- Topics (D-026), from the table the owner answered in `topics-draft.md`:
  - `data/topics.yml` replaces `data/domains.yml`. Every statute and case swaps `domain:` for `topics: [lead, ...]`, migrated by script.
  - Ten topics in study-unit order: `foundations`, `organization` (Defense organization), `use-of-force`, `purse`, `emergencies`, `intelligence`, `military-at-home`, `diplomacy-aid`, `arms-technology`, `civilian-harm`.
  - `R/helpers.R`: `topic_labels`, `topic_short`, `topic_colors`, `load_topics()`, `has_topic()`; the loaders give `topic` (lead), `topics` (all), `topic_label`, and `topic_name`.
  - `R/build_pages.R`: validation (every law and case has known, unrepeated topics; `topics.yml` lists each once), the badge in the bar under the title, a "Topics" line in "Where it sits" linking each topic to the filtered statute list, the statute list (`data-topics`, a Topic filter that matches any topic, "also ..." under the lead), and the manifests (`topic`, `other_topics`).
  - `assets/statute-table.js` and `assets/graph.js`: `?topic=` matches any topic, and old `?domain=` links map to the nearest topic. The layered graph sorts by lead topic; the info panel lists all topics.
  - Also converted: flashcards, timeline, Laws in flux (grouped by lead topic), the study guide's stack legend, the home page topic blocks, and the manifest and About text. `styles.scss` has a `$topics` map with `$t-` colors and `.topic-*` classes.
  - Colors were picked with the data-viz skill's palette validator, searching near the old hues. The worst red-green colorblind separation across all pairs rose from 0.9 (old war powers red against purse green) to 5.9, and every color is at least 3:1 on white.
- Footer and home page (owner's notes): one footer block across the page (`left:` only in `_quarto.yml`; `styles.scss` hides Quarto's empty center and right slots). Removed "Not affiliated with any congressional office", "Version 2", and "each page shows when it was last checked"; "Built with Claude." replaces "Text" before the copyright; last updated December 10, 2026. The home page intro no longer says "Written for congressional staff and interns".
- Eleven laws added (b89e4d6), each checked against GovInfo (Statutes at Large PDFs, public law HTML, U.S. Code source credits, and, for NDAA records, the explanatory statement):

| Entry | Law | What it adds |
|---|---|---|
| `non-detention-1971` | Pub. L. 92-128, 85 Stat. 347 | 18 U.S.C. 4001(a); repealed the Emergency Detention Act; Hamdi now links it |
| `sec502f-guard` | 32 U.S.C. 502(f), 70A Stat. 610 | Guard duty at federal request; FY2007 NDAA sec. 525(c) record; a core reading in Unit 9 with a study note |
| `state-auth-1983` | Pub. L. 98-164, 97 Stat. 1017 | War Powers expedited procedures (sec. 1013); National Endowment for Democracy (Title V) |
| `fraa-1985` | Pub. L. 99-93, 99 Stat. 405 | Sec. 801: national emergencies end by joint resolution |
| `aeca-amendments-1986` | Pub. L. 99-247, 100 Stat. 9 | Arms sale vetoes by joint resolution |
| `trade-act-1974` | Pub. L. 93-618, 88 Stat. 1978 | Secs. 122, 201, and 301; Jackson-Vanik |
| `fsia-1976` | Pub. L. 94-583, 90 Stat. 2891 | Terrorism exceptions from AEDPA (1996), the FY2008 NDAA (sec. 1083), and JASTA |
| `jasta-2016` | Pub. L. 114-222, 130 Stat. 852 | 28 U.S.C. 1605B; override votes 97-1 and 348-77, checked in BILLSTATUS |
| `cisada-2010` | Pub. L. 111-195, 124 Stat. 1312 | Sec. 102's expansion of the Iran Sanctions Act |
| `cisa-act-2018` | Pub. L. 115-278, 132 Stat. 4168 | Created CISA in the Homeland Security Act |
| `tera-2022` | FY2023 NDAA secs. 5501-5540, 136 Stat. 3292 | Taiwan financing, stockpile, and drawdown (sec. 5505 amended `pda-506`) |

  - 11 change records (NDAA routes: FY2007 sec. 525(c) both bills, FY2008 sec. 1083 Senate, FY2023 secs. 5501-5540 both bills) and 20 edges. The `aedpa-1996` provision on sovereign immunity now links `fsia-1976`; `topics.yml` mentions three of the new laws.
- Totals: 128 statutes, 257 edges, 12 cases, 134 change records (71 from 21 NDAAs, 63 from other laws), 83 study notes. The `CLAUDE_README.md` inventory is regrouped by lead topic, and its candidates list is updated.
- Publishes: first 157 pages, 0 broken links, 15 phone pages with 0 problems (`gh-pages` 0f5a4be, main 8fe2055); second 168 pages, 0 broken links (`gh-pages` 40f2a1b, main 25f5669). Live checks returned 200 for the new pages and a topic-filtered list.

**Why / decisions**
- D-026 records the owner's answers: use of force split from the military at home; "Defense organization", with the intelligence community's structure under Intelligence; every other call as suggested. The answered draft is kept locally at `archive/topics-draft-2026-12-10.md`, out of git.
- The new laws close the gaps the change-card audit found (the three post-Chadha changes, CISA, CISADA's change to the Iran Sanctions Act) and add laws staff meet now: Title 32 duty, detention, tariffs, terrorism suits, and Taiwan.
- Claude committed the sources itself, then ran `publish` without a message, so the commit could carry the co-author line (publish's own commit takes one line).

**What failed**
- Claude ran a command that would have regenerated `topics-draft.md` over the owner's answers. The auto-mode classifier blocked it, and the file was untouched. The answers were then found by generating the draft to a scratch file and diffing.
- The first test render failed on an undefined Sass variable: the NDAA page's `.stage` border used `$defense-arms`. It now uses `$t-organization`.
- In `graph.qmd`, `topic_line(topics)` ran after `topics` had been flattened to a string in the same `transmute`. It is now computed in a `mutate` first.
- A multi-line Python replacement never matched in `in-flux.qmd`; line-by-line `sed` worked.
- Two claims were cut before writing: that JASTA was the only law in the wiki enacted over a veto since 1973 (the FY2021 NDAA also was), and that JASTA's findings name the September 11 families (they don't).

**Open threads**
- 10 U.S.C. 130f (notice of sensitive military operations): add the FY2014 NDAA to `data/ndaa_acts.yml`, with its explanatory statement, first.
- Candidates still open (`CLAUDE_README.md`): the 1994 law that moved Symington-Glenn into the AECA, the 1982 Title 31 recodification, continuing resolutions (whether short-term extensions stay citations is proposed in D-024, not confirmed), the AECA's other amendments, the Trade Act's 1979 rewrite of Section 301, and statutes such as ECPA, the Intelligence Identities Protection Act, Section 1202, the BUILD Act, PEPFAR, and the 2012 Magnitsky Act.
- Owner review: the eleven new entries, the topic assignments in practice, and the new colors on the live site.
- The statute data files keep their old domain names (`01_war_powers.yml` and so on); they no longer mean anything. Renaming them is optional.
- FY2027 NDAA: when it is enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, update `ndaa-annual`, and update the fiscal 2027 section of `ndaa-history.qmd`.
- Watch list in `natsec-wiki/CLAUDE_README.md`, not rechecked this session. The continuing resolution expires December 11, 2026; recheck the appropriations entries, `dpa-1950`, and `cisa-2015` after it, along with the three entries added December 9.
- Foreign affairs and assistance: the entries stay here (D-022); whether a separate wiki still happens is open.
- Suggested earlier and not decided: tighter statute pages, a flag for amending acts, one data file per statute, splitting `CLAUDE_README.md`, a `tools/` folder for the GovInfo verification scripts, and a shared engine for a second wiki.
- Unverified: the 1955 Formosa Resolution's repeal in 1974 (the reason a claim was dropped from `aumf-iraq-2002`); Boland I's section number; the first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- `docs/v1/` (version 1) is still published but not linked; decide whether to keep it.
- About page author section: waiting on the owner's bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Suggested, not decided: the "Better know a district" tagline.
- Review the 31 Issues for Congress for balance (owner); review the layer assignments (D-005); spot-check Congress.gov and CRS links by hand.
- Parked lenses: the items in `parked/members/README.md`.
- No local server was started this session.

**Notes for picking this up**
- A topic key appears in four places besides the data: `R/helpers.R`, `styles.scss`, and the legacy `?domain=` maps in both `assets/graph.js` and `assets/statute-table.js`. Change all of them together.
- Regenerate the inventory from `load_statutes()`, grouped by `topic` (the lead). The script used this session lived in the scratchpad, not the repo.
- Appending to the statute YAML left mixed line endings in some files; git normalizes them on commit (`* text=auto`).

### Change cards corrected and study notes added (committed in b09b38e; D-024)

**Task:** Make each "Changes by later laws" card say what matters about the later law for that law (the owner's Goldwater-Nichols example), and give the study guide more description.

**What changed**
- Goldwater-Nichols on the National Security Act. The old card was accurate but misleading, because by 1986 the 1947 act's defense provisions sat in Title 10. It now leads with the Title 10 rebuild and names the act's two changes to the 1947 act: sec. 203 (the Chairman at Council meetings, 100 Stat. 1011) and sec. 603 (the strategy report, 100 Stat. 1074). Checked in the act's PDF (STATUTE-100-Pg992) and the source credits of 50 U.S.C. 3021 and 3043.
- New records:
  - the 1947 act's defense provisions restated in Title 10: the Joint Chiefs section in 1956, and the Secretary of Defense, the Department, and the combatant commands by Pub. L. 87-651 in 1962 (checked in 10 U.S.C. 113's revision notes and the 1962 act);
  - Goldwater-Nichols' rewrite of Title 10 (Titles I to V) and of the 1958 act's combatant command provision (sec. 211);
  - FY2017 NDAA secs. 921 and 924 on Goldwater-Nichols;
  - ex gratia payments: FY2023 (extended to 2033) and FY2024;
  - the civilian casualty report: FY2023 and FY2025;
  - the Detainee Treatment Act: FY2016 sec. 1045 (the Army Field Manual limit for every agency);
  - AEDPA: IRTPA sec. 6603 on material support, the version upheld in Humanitarian Law Project.
- Corrected:
  - four cards that said only "revised the requirements" (Section 127e FY2018 and FY2020, the casualty report FY2019, ex gratia FY2022);
  - USA FREEDOM on FISA, which credited FISA with the national security letter changes;
  - PATRIOT sec. 106 on IEEPA, which now includes confiscation and classified evidence;
  - the Insurrection Act cards, which now give 10 U.S.C. 253, renumbered from 333 in 2016.
- Sections and page links added to 18 older cards: the 1958 and 1980 acts, IRTPA, PATRIOT, the FISA Amendments Act, USA FREEDOM, RISAA, Hughes-Ryan, the 1977 TWEA change, INARA, and FIRRMA.
- `nsa-1947` and `goldwater-nichols-1986` text rewritten to match. In `R/build_pages.R`, `sec_word()` gives no "sec." prefix to cites such as "Titles I to V". Rules 2 and 3 were added under "Changes by later laws" in `CLAUDE_README.md`, and the `what` comment in `data/changes.yml` was rewritten.
- Study guide:
  - `units.yml` gained a `notes` map per unit, one study note per core reading (82; 83 with Unit 9's new reading), and a second overview paragraph per unit, with wiki links.
  - Reading cards show the full summary and the study note. The build stops if a note names a statute not on the path.
  - Unit 10's duplicated "Security assistance" and "Security cooperation" terms were merged; the glossary had only ever shown the first versions.
- Check: 157 pages, 0 broken links; 15 phone pages, 0 problems.

**What failed**
- Volume 63 of the Statutes at Large has no granule for the 1949 amendments' later pages, so that card still has no section or page.
- The FY2024 conference report heads its entries "Sec. NNNN--Title"; the `jes` helper's "(sec. NNNN)" pattern missed them, so they were found by searching the text directly.

**Open threads**
- See the entry above.

### Publishing from a gh-pages branch, a local launcher, and the NDAA page split (committed in 9deaadd, 1e5b59a, 7736779, 7146913, and d8bc1a2; D-001, D-019, D-022, D-025)

**Task:** Make publishing reliable and keep the built site off main, make the wiki easy to open locally, and split the NDAA page.

**What changed**
- Publishing (D-025):
  - `natsec-wiki/docs/` is now ignored; the 387 built files left main's tracking in 9deaadd.
  - New `R/publish.R` and a `publish` mode in `R/deploy.R`. It runs the full check, commits sources, copies `docs/` into the `gh-pages` worktree at `.site/`, and commits and pushes `gh-pages`. Then it rewrites `natsec-wiki/.published`, commits and pushes main, and polls the Actions API and the live URL. `--dry-run` builds and stops.
  - `.github/workflows/pages.yml`: starts when `natsec-wiki/.published` changes on main. It checks out `gh-pages` and uses checkout v7, configure-pages v6, upload-pages-artifact v5, and deploy-pages v5. `cancel-in-progress` is false, and the deploy is retried once after 60 seconds.
  - First publish: `gh-pages` 4fe2ff9 and main 7146913. Run 48578049646 succeeded on its first attempt, so the retry was not needed, and it raised no warnings (the Node 20 notices are gone). Live checks returned 200 for the home page, `ndaa.html`, `ndaa-history.html`, `statutes/graham-sanctions-2026.html`, `statutes/fisa-amendments-2008.html`, and `v1/`.
- Local viewing: a new `open` mode in `R/deploy.R`, and `Open wiki.cmd` at the repo root (`.gitattributes` keeps it CRLF).
  - It rebuilds when a site source is newer than `docs/index.html`; runner scripts don't count.
  - It then copies `docs/` to R's temporary folder, serves the copy, and opens the browser (1e5b59a).
- NDAA split (D-019):
  - `ndaa.qmd` is now "How the NDAA works": the cycle, how provisions get in, routes, tracing a provision, anatomy, and bills that ride along.
  - New `ndaa-history.qmd`, "What each NDAA changed": fiscal 2027, entries that began in an NDAA, and the acts.
  - The navbar's NDAA item is now a menu. Links were updated in `R/build_pages.R` (`law_link()`, the `ndaa-annual` pointer), `R/check_site.R` (phone list), `_includes/site.html` (`GLOSS_PAGES`), `about.qmd`, and `CLAUDE_README.md`.
  - Route labels now link once per page.
- `natsec-wiki/.gitignore` ignores the pages Quarto writes beside each `.qmd` during a render (d8bc1a2).
- Guides updated: `CLAUDE.md` (layout, run and publish, gotchas), `natsec-wiki/README.md`, and the Hosting section of `CLAUDE_README.md`.
- Checks: the dry run and the final publish each passed with 157 pages, 0 broken internal links; 15 pages at 390px, 0 problems.

**Why / decisions**
- D-025: the owner chose to keep the built site on a branch and asked that the wiki be easy to load locally.
  - Deploying from main and pointing it at the branch avoided any change to GitHub settings, since the github-pages environment allows main.
  - Before this change, 4 of the last 14 publish runs had needed a manual re-run at the deploy step.
- D-022: the owner asked to keep the foreign affairs and assistance entries in this wiki. Nothing moved, and no domains were retired.
- Suggested earlier in the session and not decided:
  - tighter statute pages: merge "Where it sits" and "Connections", show each amendment once, collapse long histories;
  - a flag for amending acts so the statute list can hide them;
  - one data file per statute;
  - splitting `CLAUDE_README.md` into stable rules and a watch list, with the inventory generated;
  - keeping the GovInfo verification tools in a `tools/` folder;
  - a shared engine if a second wiki is built.

**What failed**
- The first real publish failed at render with os error 32. The owner's Open wiki window, which was then serving `docs/` directly, held the folder.
  - Quarto had already deleted the contents of `docs/` before it failed, so the local site went blank. My test of the new `open` mode failed the same way, because editing `deploy.R` made it rebuild.
  - Fixed by serving a temporary copy and not counting runner scripts as sources (1e5b59a).
  - Claude stopped the owner's server, with the owner's permission, before publishing again.
- The second attempt failed in `publish.R`. It checked for the existing worktree with `dir.exists(".site/.git")`, but in a worktree `.git` is a file (fixed in 7736779).
- An earlier dry run failed because `build_pages.R` was edited while the render was reading it. R reads a script as it runs, so the two versions got mixed.
- The owner re-ran the old ff5f27b publish job (attempt 4) during the first attempts. It was harmless: it redeployed the version already live.

**Open threads**
- Foreign affairs and assistance: the entries stay here (D-022). Whether a separate wiki still happens is open.
- Laws still cited but not entries, listed under Candidates in `CLAUDE_README.md`: the 1994 law that moved Symington-Glenn into the AECA, the 1982 Title 31 recodification, and continuing resolutions. That short-term extensions stay citations is proposed in D-024, not confirmed.
- FY2027 NDAA: when it is enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, update `ndaa-annual`, and update the fiscal 2027 section of `ndaa-history.qmd`.
- Watch list in `natsec-wiki/CLAUDE_README.md`. The continuing resolution expires December 11, 2026; recheck the appropriations entries, `dpa-1950`, and `cisa-2015` after it, along with the three entries added December 9.
- The suggested reorganization items above await the owner.
- Unverified: the 1955 Formosa Resolution's repeal in 1974, the reason a claim was dropped from `aumf-iraq-2002`.
- `docs/v1/` (version 1) is still published but not linked; decide whether to keep it.
- Author section on the About page: waiting on the owner's bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Suggested, not decided: the "Better know a district" tagline.
- Review the 31 Issues for Congress for balance (owner).
- Unverified in the wiki: Boland I's section number; first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- Review the layer assignments (D-005).
- Congress.gov and CRS links were never fetched; spot-check them by hand.
- Parked lenses: the items in `parked/members/README.md`.
- No local server is running. The owner's Open wiki window was stopped and can be reopened with `Open wiki.cmd`.

**Notes for picking this up**
- Publish only from main: `Rscript R/deploy.R publish "what changed"` in `natsec-wiki/`. It always re-renders (about 5 minutes) and then waits up to 12 minutes for GitHub.
- A machine without `archive/` cannot publish, because `publish` stops rather than drop `v1/`.
- While a render runs, the pages Quarto writes beside each `.qmd` are now ignored. Earlier they showed up in git clients as dozens of untracked changes; never commit them.

## 2026-12-09

### Ten laws that changed existing entries (committed in 806867a; D-024)

**Task:** Add, as entries, the laws that had changed entries in the wiki but were not in it themselves (D-024's inclusion rule).

**What changed**
- Ten new entries, each with change records, edges, and a study unit (further reading):

| Entry | Law | Placed in |
|---|---|---|
| `isa-extension-2016` | Iran Sanctions Extension Act, Pub. L. 114-277 | emergencies-sanctions |
| `ieepa-enhancement-2007` | International Emergency Economic Powers Enhancement Act, Pub. L. 110-96 | emergencies-sanctions |
| `russia-belarus-ntr-2022` | Suspending Normal Trade Relations with Russia and Belarus Act, Pub. L. 117-110 | emergencies-sanctions |
| `graham-sanctions-2026` | Lindsey O. Graham Sanctioning Russia and Iran Act of 2026, Division A of Pub. L. 119-111 | emergencies-sanctions |
| `paa-2007` | Protect America Act of 2007, Pub. L. 110-55 | surveillance |
| `fisa-reauth-2012` | FISA Amendments Act Reauthorization Act of 2012, Pub. L. 112-238 | surveillance |
| `fisa-reauth-2017` | FISA Amendments Reauthorization Act of 2017, Pub. L. 115-118 | surveillance |
| `nnpa-1978` | Nuclear Non-Proliferation Act of 1978, Pub. L. 95-242 | arms-transfers |
| `nda-amendments-1920` | National Defense Act Amendments of 1920, 41 Stat. 759 | military-at-home |
| `nda-amendments-1933` | National Defense Act Amendments of 1933 (the National Guard Act), 48 Stat. 153 | military-at-home |

- 17 change records in `data/changes.yml`. One is a new NDAA record: FY2024 NDAA sec. 7902 (137 Stat. 1108) extended Section 702 to April 19, 2024, route "final agreement". The Section 702 chain now runs 2008, 2012, 2017, the FY2024 NDAA, RISAA in 2024, and the June 2026 lapse.
- 19 edges. Mentions are now linked in `fisa-amendments-2008` and `ieepa-1977`, and the status notes of `glomag-2016` and `national-defense-act-1916` name the laws.
- `R/build_pages.R`: the notice on a superseded page no longer repeats the year after a code-title link ("the 1956 enactment of Title 10").
- `CLAUDE_README.md`: the inventory is rebuilt (117 statutes) with a new totals line, the to-do list of laws not yet entries is down to three items, and the watch list adds the three entries below that end "Check current status."
- What each new entry was checked against on GovInfo:

| Law | Checked against |
|---|---|
| Pub. L. 114-277, 112-238, 110-96, 110-55, 115-118, 117-110, 119-111 | PLAW text and MODS (bill, date, first Stat page); the sections cited were read in full |
| FISA Amendments Act sec. 403(a), repeal of the Protect America Act | PLAW-110publ261 text |
| FY2024 NDAA sec. 7902 and its route | PLAW-118publ31 text; H. Rept. 118-301 entry for Division G |
| Nuclear Non-Proliferation Act, 1920 and 1933 amendments | Statutes at Large scans (92 Stat. 120, 41 Stat. 759, 48 Stat. 153) |
| UCMJ repeal of the 1920 Articles of War | 64 Stat. 107, sec. 14(a) |

- Build: "Built 117 statute pages, 12 case pages, 28 who's who entries, 12 study units, 235 edges, 386 source links (332 official)."
- Check: 156 pages, 0 broken internal links; 14 pages at 390px, 0 problems. Pages with a repeated external link: only the 4 study units noted in D-023.

**Why / decisions**
- `isa-extension-2016`, `fisa-reauth-2012`, and `paa-2007` are "superseded": a later law replaced the date each one set, or repealed it. `fisa-reauth-2017` is "partly expired": its Section 702 changes lapsed with Title VII, and its other sections, such as the higher penalty for removing classified material, remain.
- `graham-sanctions-2026`, `russia-belarus-ntr-2022`, and `fisa-reauth-2017` end "Check current status." because how the Russia measures were carried out, whether normal trade relations were restored, and Section 702 were not rechecked. They now appear on Laws in flux.
- The 1933 act's title follows its margin note ("National Defense Act amendments"), with "National Guard Act of 1933" as the short name, the name it is usually known by.

**Open threads**
- Foreign affairs and assistance wiki (D-022): not started. The boundary and whether it gets its own repo are undecided.
- Laws still cited but not entries, listed in `CLAUDE_README.md` under Candidates: the 1994 law that moved Symington-Glenn into the AECA, the 1982 Title 31 recodification, and continuing resolutions. Whether short-term extensions stay citations is proposed in D-024, not confirmed.
- FY2027 NDAA: when it is enacted, add it to `data/ndaa_acts.yml` and its changes to `data/changes.yml`, with routes from its explanatory statement; update `ndaa-annual` and the fiscal 2027 paragraph on `ndaa.qmd`.
- Watch list in `natsec-wiki/CLAUDE_README.md`. The continuing resolution expires December 11, 2026; recheck the appropriations entries, `dpa-1950`, and `cisa-2015` after it. Three entries joined the list today.
- Unverified: the 1955 Formosa Resolution's repeal in 1974, the reason the "first repeal since Tonkin" claim was dropped from `aumf-iraq-2002`. Nothing about it was added to the wiki.
- `docs/v1/` (version 1) is still published but no longer linked from the About page; decide whether to keep it.
- Author section on the About page: waiting on the owner's two-line bio and link, if wanted.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Suggested, not decided: the "Better know a district" tagline (README and GitHub description).
- Review the 31 Issues for Congress for balance (owner).
- Unverified in the wiki: Boland I's section number; first enactment of Sec. 7008 and Sec. 8005; the account that funds the Ukraine initiative; Who's who role text.
- Review the layer assignments (D-005).
- Congress.gov and CRS links were never fetched; spot-check them by hand.
- Pages workflow: Node 20 deprecation warnings.
- Parked lenses: the items in `parked/members/README.md`.
- The local server isn't running.

**Notes for picking this up**
- The build prints "Public laws cited in entries but not in the wiki: ..." on every render. That line is the to-do list for D-024's inclusion rule.
- The research scripts lived in the session scratchpad and are gone. To check an NDAA record: download the PLAW HTML and the act's statement (see the `CLAUDE.md` gotcha), find the section, and read its statement entry for the route.

### One link per document; changes by later laws with NDAA routes; five superseding laws (committed in e5385fa; D-022, D-023, D-024)

**Task:** Show what each NDAA changed in the laws covered here and how the provision got in, link each document once per page, and make every superseded or repealed page name the law that did it.

**What changed**
- Header and links (D-023):
  - `R/build_pages.R`: `header_md()` and `law_md()` build one bar with domain, status, and layer badges, then "Enacted" and "Codified", each with one link. Statute pages lose Quarto `categories`, and the "Read the law" box is gone. Sources now say that the official text is linked at the top.
  - Case pages show the opinion once in the bar, drop the subtitle, and list Wikipedia once, under Sources.
  - `link_once()` cites a document as text after its first link on a page; `ndaa.qmd` does the same.
  - `styles.scss`: `.cite-badges`, `.cite-law`, `.cite-label`, and `.domain-badge`, plus a fix so the bar uses the sans font (the serif rule for `main.content p` was outranking it).
  - A duplicate source on `reserve-mobilization` was removed.
  - Pages with a repeated external link went from 112 to 4 study units, where separate readings share one document.
- Change records (D-024):
  - New data: `data/changes.yml`, with 95 records (60 from NDAAs, 35 from other laws) covering 51 entries, and `data/ndaa_acts.yml`, with 21 acts (FY1987 to FY2026), each act's bill, public law, first Stat page, date, and explanatory statement.
  - `R/helpers.R`: `load_changes()`, `load_ndaa_acts()`, `change_actions`, and `route_labels`.
  - `R/build_pages.R`: `change_md()` cards under "Changes by later laws" and "Changes it made to other laws", and `replaced_by_md()` for the notice on superseded and repealed pages.
  - New build checks: vocabularies; a superseded or repealed entry must have a record naming what did it; every record needs an edge between the two laws. The build also prints the public laws cited in entries that are not entries.
- `ndaa.qmd`:
  - new sections: "Routes in this wiki" (`#routes`), "Tracing a provision", and "What NDAAs changed in this wiki", an index by act (`#fy2026` and so on) that replaces the Recent acts table;
  - entries that began in an NDAA now come from the data;
  - Sources no longer repeat the acts.
  - `index.qmd`: the NDAA card counts acts traced.
- Five new entries, laws that superseded or repealed entries: `militia-act-1795`, `mdaa-1949`, `msa-1954`, `fms-amendments-1971` (Pub. L. 91-672, which ended the Tonkin Gulf Resolution and contains the foreign aid authorization rule, 22 U.S.C. 2412), and `iaa-1991` (the covert action framework).
  - Status notes now name the superseding law for `militia-acts-1792`, `dick-act-1903`, `national-defense-act-1916`, `lend-lease-1941`, `mutual-security-1951`, `hughes-ryan-1974`, and `tonkin-1964`.
- Corrections found while checking:
  - `sec394-cyber-2018`: began as 10 U.S.C. 130g in FY2016 NDAA sec. 1642, and was moved and broadened by FY2019 secs. 1631 and 1632. The entry had said FY2019 sec. 1632 enacted it.
  - `aumf-iraq-2002`: the "first repeal of a war authorization since Tonkin" claim was removed.
  - `intel-oversight-1980`: notes that written findings date from 1991.
  - Edges: `faa-1961` succeeds `msa-1954`, not the 1951 act; two others were relabeled "related"; new `ndaa-annual` edges to `leahy-laws` and `reserve-mobilization`.
  - `title10-title50.qmd` now links the 1991 act.
- Glossary: "Recede" and "Freestanding provision".
- What was checked against what:

| Fact | Checked against |
|---|---|
| Each act's bill, date, and first Stat page | GovInfo MODS and PLAW text |
| Each NDAA record's section and Stat page | A script against each act's PLAW text: 0 mismatches |
| Each route | The act's explanatory statement entry: conference reports (CRPT) or Congressional Record statements (CREC) |
| FY1987 sec. 1311 and FY1991 sec. 1004 | U.S. Code credits for 10 U.S.C. 167 and 284; Statutes at Large scan, 104 Stat. 1629 |
| DoD Leahy law codification | 10 U.S.C. 362 credit |
| The five new laws | Statutes at Large scans; 22 U.S.C. 2412 and 252 credits |

- Build: "Built 107 statute pages, 12 case pages, 28 who's who entries, 12 study units, 216 edges, 373 source links (319 official)." Check: 146 pages, 0 broken internal links; 14 pages at 390px, 0 problems.

**Why / decisions**
- D-022: the owner decided foreign affairs and assistance get their own wiki, later. The boundary and the hosting are only suggested.
- D-023 and D-024: the owner asked for both.
- A route says which chamber's bill carried a provision. Whether it began at markup or on the floor is not in the explanatory statement, so the route does not claim it.
- Records are separate from edges. Edges still drive the graph, and the build ties the two together.
- The Tonkin claim was dropped, not replaced. The 1955 Formosa Resolution was, as far as Claude recalls, repealed in 1974, which would make the claim wrong, but that repeal was not verified.

**What failed**
- Stripping HTML tags with `<[^>]+>` deleted text from Congressional Record HTML that contained a bare `<`. Strip only tags that start with a letter and stay on one line.
- Explanatory statements head their entries three ways: "(sec. 1203)" in the conference reports and the FY2015, FY2016, and FY2022 statements; "Sec. 1082--Title" in FY2023, FY2024, and FY2026; and no section numbers in FY2025. When the number fails, search by subject.
- Dates in statements can be off. The FY2023 act says its statement was printed "on or about December 7, 2022"; it is in the December 8 Record. The FY2024 statement says "April 10, 2024" for the Section 702 extension, but the act says April 19. Cite the act.
- A full render stopped partway left `docs/` incomplete; a fresh full check rebuilt it.
- A one-off script to regenerate the inventory in `CLAUDE_README.md` emptied the file (`x[-0]` selects nothing). It was restored from a backup taken first.

**Open threads**
- Carried into the newest entry above.

### About page polished for public use; laws in flux rechecked (committed in 89c0a38)

**Task:** Make the About page fit for public readers and recheck every law in flux.

**What changed**
- `about.qmd`:
  - dropped "What changed" and "Adding or changing content"; the maintainer steps moved to `natsec-wiki/README.md`;
  - kept "nonpartisan" in "Who it is for";
  - "How this was made" carries the owner's note on using Claude;
  - "Accuracy and limits" gives the review dates;
  - "Corrections" points to GitHub issues.
- Recheck on December 9, 2026: 24 entries got new status notes, `checked` dates, and sources:
  - the 23 in flux, plus `iran-sanctions-1996`, now extended to December 31, 2031 by Sec. 201 of Pub. L. 119-111;
  - the continuing resolution, Pub. L. 119-103, runs through December 11, 2026 and extends the DPA and CISA 2015 to that date;
  - Selective Service automatic registration takes effect December 18, 2026;
  - Section 702 is still lapsed;
  - FY2027 NDAA: compromise text released December 8;
  - also updated: H. Con. Res. 86 on Iran, the second pocket rescission, the Alien Enemies Act en banc dismissal, the reserve mobilization case, and USAI.
  - Laws were checked against GovInfo where it has them; news items are cited as secondary sources.
- `ndaa.qmd`: the DPA date line was updated. `CLAUDE_README.md`: the watch list is as of December 9.
- The deploy was confirmed live.

**Open threads**
- Carried into the newest entry above.

### Home page as a guide, filterable statute list, Laws in flux page (committed in 4e62907 and 04084d0; D-021)

**Task:** Replace the statute-table home page and its domain chips with a guide to the site, and put the NDAA tab back on the top bar.

**What changed**
- As recorded in D-021:
  - `index.qmd`: six cards and one block per domain, from the new `data/domains.yml`;
  - a generated `statutes/index.qmd`: a filterable, sortable table that keeps its filters in the URL (`assets/statute-table.js`);
  - `in-flux.qmd`;
  - a new navbar;
  - a Domain line in each statute's "Where it sits".
- 4e62907 was an intermediate version, a "How it works" menu and a domain dropdown, which 04084d0 replaced.
- `R/check_site.R`: the phone check covers `statutes/index.html` and `in-flux.html`.

**Open threads**
- Carried into the newest entry above.

### Glossary popups, licenses, and a note on using Claude (committed in 0c3db44 and fe2fc42; D-020)

**Task:** Add hover definitions for key terms, license the work, and add a short note on how the wiki was made.

**What changed**
- Glossary popups:
  - `data/glossary.yml` holds the NDAA and process terms not tied to a unit;
  - `load_glossary()` in `R/helpers.R`;
  - `_includes/site.html` marks the first use of each term on statute, case, unit, study, NDAA, Title 10 and 50, and Who's who pages, with a Tippy popup;
  - `hover: false` keeps misleading everyday words, such as Authorization and Mark, from popping up.
- Licenses (D-020): `LICENSE` (MIT, code) and `LICENSE-content.md` (CC BY 4.0, content), the footer, the README, and an About section with a suggested citation.
- About page: the owner's note that Claude drafted much of the text and code under the owner's direction and that all errors remain the owner's.
- fe2fc42: "nonpartisan" dropped from the home subtitle and the site description, at the owner's request; kept on the About page.

**Open threads**
- Carried into the newest entry above.

### Court cases lead with the question; NDAA page; citation and Year fixes (committed in 6138fa6; D-018, D-019)

**Task:** Show the question before the Court on every case, add a tab on how the NDAA is made, and act on outside reviewer comments.

**What changed**
- Cases (D-018). Every entry already had a `question`; it was shown after the holding on case pages and nowhere else. Now the question comes first everywhere:
  - `R/build_pages.R`: a `.case-brief` box on case pages (question, then holding), a "Question before the Court" column on the cases index inside a `.cases-table` wrapper, and question-then-holding on unit reading cards;
  - `study/flashcards.qmd`: the question on the card front, the holding on the back;
  - `graph.qmd` pop-ups and `study/timeline.qmd`: question, then holding;
  - `styles.scss`: `.case-brief`, `.stage`, and no wrapping in the first two columns of the cases table.
- NDAA (D-019): new `ndaa.qmd`, with an "NDAA" navbar tab after Court cases. Sections:
  - at a glance;
  - authorization and appropriation;
  - ten stages of the cycle;
  - how provisions get in;
  - anatomy of the act;
  - bills that ride along;
  - recent acts;
  - sources.
- What the NDAA page was checked against on GovInfo:

| Fact | Checked against |
|---|---|
| FY2020 to FY2026 bill numbers, public laws, dates | GovInfo MODS for each Pub. L. |
| FY2008 and FY2016 acts after vetoes (Pub. L. 110-181, 114-92) | GovInfo MODS |
| FY2021 veto override | Override text in Pub. L. 116-283 |
| Division and title structure, first section numbers, secs. 2 to 5, 4001, 8101 | Pub. L. 119-60 text |
| 10 U.S.C. 101(a)(16), 114 (including the Pub. L. 86-149 origin note), 115, 222a | GovInfo U.S. Code |
| 31 U.S.C. 1105(a) budget date, House Rule XXI cl. 2 | Not fetched; standard references |

- Not verified, but kept general (no dates or names):
  - descriptions of practice, such as open HASC and closed SASC markups, Rules Committee amendment volume, en bloc packages, and the move from formal conference to informal negotiation;
  - the FY2008 veto of H.R. 1585 and the FY2016 veto of H.R. 1735 (only the laws that followed were checked).
- `ndaa-annual`: the status note says the compromise text was released December 8, 2026 and not yet voted on, with a SpacePolicyOnline source (secondary).
- Reviewer comments:
  - `declarations-of-war` now has `stat` set to all eleven declarations, plus a provision listing them and nine GovInfo source links, each checked in GovInfo Statutes at Large metadata. These were 2 Stat. 755, 9 Stat. 9, 30 Stat. 364, 40 Stat. 1 and 429, 55 Stat. 795, 796 and 797, and 56 Stat. 307 (the three 1942 resolutions share one page).
  - `constitution-war-powers`: `usc` set to "U.S. Const. art. I, sec. 8; art. II, secs. 2-3".
  - These were the only two entries with no citation.
  - `index.qmd`: a note that Year is the enactment year. Its examples are the Millennium Challenge Act (signed January 23, 2004) and the Wiesel Act (signed January 14, 2019); both signing dates checked on GovInfo.
- `R/check_site.R`: the phone check now includes `ndaa.html` and `cases/index.html`.
- Build: "Built 102 statute pages, 12 case pages, 28 who's who entries, 12 study units, 202 edges, 331 source links (294 official)."
- Check: 139 pages, 0 broken internal links; 12 pages at 390px, 0 problems.

**Why / decisions**
- D-018: question before holding, the order of a case brief. This is an exception to the "bottom line first" rule (D-010) for cases only.
- D-019: a single hand-written page rather than a new data type.
- The tab is labeled "NDAA" because "The NDAA" made the navbar wrap at 1280px.

**What failed**
- Taking screenshots through `servr::httd` with chromote timed out on `Page.navigate`. Loading `file:///` URLs of `docs/` worked.
- The GovInfo API's `DEMO_KEY` ran out after a few calls (10 per hour). The keyless MODS files at `govinfo.gov/metadata/pkg/<package>/mods.xml` worked for public laws and for Statutes at Large volumes back to volume 2.

**Open threads**
- Author section on the About page: waiting on the owner's name, a two-line bio, and a LinkedIn link. The reviewer suggested it; it isn't decided.
- FY2027 NDAA: when it is enacted, update `ndaa-annual`, the Recent acts table, and the fiscal 2027 paragraph in `ndaa.qmd`.
- Send the new site link to anyone who has the old `house-knowledge` one.
- Suggested, not decided: the "Better know a district" tagline (README and the GitHub description).
- Review the 31 Issues for Congress for balance (owner).
- Unverified in the wiki:
  - Boland I's section number;
  - first enactment of Sec. 7008 and Sec. 8005;
  - the account that funds the Ukraine initiative;
  - Who's who role text.
- Review the layer assignments (D-005).
- Watch list in `natsec-wiki/CLAUDE_README.md`. The FY2027 continuing resolution expires December 11, 2026.
- Congress.gov and CRS links were never fetched; spot-check them by hand.
- Pages workflow: Node 20 deprecation warnings.
- Parked lenses: the items in `parked/members/README.md`.
- The local server isn't running.

**Notes for picking this up**
- GovInfo MODS metadata covers Statutes at Large volumes before 65, and `govinfo.gov/link/statute/<vol>/<page>` resolves for them. Use it to check old citations.

## 2026-11-24

### Repository renamed from house-knowledge to NatSecLaw (committed in ee8cf7b and cc9790b; D-001)

**Task:** Rename the GitHub repository and the local folder to NatSecLaw, because the old name no longer fit, and update every reference to it.

**What changed**
- On GitHub, the owner renamed the repository to `rickmorgan2/NatSecLaw`, and its homepage field is now `https://rickmorgan2.github.io/NatSecLaw/`.
- Locally, the folder is now `Documents\NatSecLaw`, and `origin` points at `https://github.com/rickmorgan2/NatSecLaw.git`.
- Replaced the old name and URL in:
  - `README.md`: title and site link;
  - `CLAUDE.md`: the Pages URL and the Actions API URL;
  - `natsec-wiki/README.md`: the one-time setup URL;
  - the close-up-shop skill description.
- `DECISIONS.md`: D-001's status line gives the new URL and records the old name.
- No re-render was needed. `docs/` has no absolute links to the repo or the Pages URL.
- Checked on 2026-11-24:

| Check | Result |
|---|---|
| New site: home, `study/`, `statutes/wpr-1973.html`, `cases/`, `v1/`, `search.json` | all 200 |
| Old site, `rickmorgan2.github.io/house-knowledge/` | 404 |
| GitHub API: name, homepage, `has_pages` | `NatSecLaw`, new URL, true |
| "house-knowledge" anywhere outside `archive/` | only the D-001 history note |

**Why / decisions**
- No new D-ID. D-001's status line records the rename.

**Open threads**
- Commit and push the rename edits and this entry (owner). The push won't start a Pages deploy, because `docs/` is unchanged.
- Send the new link to anyone who has the old one. GitHub doesn't redirect Pages URLs after a rename; git clone and push URLs do redirect.
- Suggested, not decided: the tagline "Better know a district" (README line 2 and the GitHub repo description) may no longer fit now that the member lenses are parked. The description can only be changed on github.com, because `gh` isn't installed.
- Review the 31 Issues for Congress for balance (owner).
- Unverified in the wiki:
  - Boland I's section number;
  - first enactment of Sec. 7008 and Sec. 8005;
  - the account that funds the Ukraine initiative;
  - Who's who role text.
- Review the layer assignments (D-005), which are editorial.
- Watch list in `natsec-wiki/CLAUDE_README.md`. The FY2027 continuing resolution expires December 11, 2026.
- Congress.gov and CRS links were never fetched (403 to scripts); spot-check them by hand.
- Pages workflow: Node 20 deprecation warnings, and one transient deploy failure on 8f9d9dd. Bump the action versions if it recurs.
- Parked lenses: the unverified Jacobs items and the 120th Congress committee assignments matter only if the lenses return. They're in the watch list and `parked/members/README.md`.
- The local server isn't running.

**Notes for picking this up**
- Don't rely on the git redirect from the old repo URL. GitHub drops it if a new repository is ever created under the name `house-knowledge`.

### Member lenses taken off the site (committed in 07faecc and 725feb6; D-017)

**Task:** Drop the Crow and Jacobs member lenses for now, at the owner's request, without losing them.

**What changed**
- Moved (`git mv`) `data/members/crow.yml`, `data/members/jacobs.yml`, `members/_lens.qmd` and `members/index.qmd` into `natsec-wiki/parked/members/`, with a README giving restore steps. Deleted the generated `members/crow.qmd` and `members/jacobs.qmd`.
- `_quarto.yml`: removed the Members menu and the `members/*.qmd` render pattern; added `"!parked/"` to the render list.
- `R/build_pages.R`: builds member pages and member source rows only when `data/members/` has files. The build line leaves out the member count when there are none.
- Removed links and mentions from:
  - the home page counts and the study guide tools;
  - the civilian harm unit: its links to member pages, and an answer that cited "both members' records";
  - Sources: the member section, and the Congress.gov note in `reference_sources.csv`;
  - About: the member section, the statute-page description, and the accuracy note. It adds "Member lenses withdrawn";
  - Manifest, both READMEs, `CLAUDE.md`, `CLAUDE_README.md`, and the close-up-shop skill.
- Kept: three source citations to Rep. Crow's office in statute entries (two on `wpr-1973`, one in `08_civilian_harm.yml`). They support specific facts and are not lens content.
- Build: "Built 102 statute pages, 12 case pages, 28 who's who entries, 12 study units, 202 edges, 320 source links (284 official)."
- Check: 138 pages, 0 broken internal links; 10 pages at phone width, 0 problems.
- Published: the run for 725feb6 succeeded, and `members/crow.html` now returns 404 on the live site.

**Why / decisions**
- D-017: the lenses are parked rather than deleted, so restoring them is a file move, not a rebuild. D-003 is marked paused.

**What failed**
- Quarto's `"*.qmd"` render pattern also matches files in subfolders, so the parked comparison page rendered and failed (`members[[1]]`). Fixed with `"!parked/"`.
- With no member files, `purrr::list_rbind()` returned NULL and `dplyr::transmute()` failed while building `all_sources.csv`. Fixed with a guard (`if (length(members))`).
- A failed full render leaves `docs/` partly emptied, because Quarto clears the output folder first. The next successful render restored it.

**Open threads**
- Review the 31 Issues for Congress for balance (owner).
- Unverified in the wiki:
  - Boland I's section number;
  - first enactment of Sec. 7008 and Sec. 8005;
  - the account that funds the Ukraine initiative;
  - Who's who role text.
- Review the layer assignments (D-005), which are editorial.
- Watch list in `natsec-wiki/CLAUDE_README.md` (November 10 list plus the November 24 additions). The FY2027 continuing resolution expires December 11, 2026.
- Congress.gov and CRS links were never fetched (403 to scripts); spot-check by hand.
- Pages workflow: Node 20 deprecation warnings, and one transient deploy failure on 8f9d9dd. Bump action versions if it recurs.
- Parked lenses: the unverified Jacobs items and the 120th Congress committee assignments matter only if the lenses return. They are in the watch list and `parked/members/README.md`.
- The local server is not running.

### Hill audience, power of the purse, programs, court cases, Who's who, study tools (committed in 8f9d9dd; D-010 to D-016)

**Task:** Retarget the wiki to congressional staff, members, and interns, and add appropriations, security assistance programs, Supreme Court cases, a Who's who page, and study and quality tools. Case studies were declined for now (D-016).

**What changed**
- Data:
  - `data/statutes/09_purse.yml`, new domain `purse`, 8 entries: `defense-approps-annual`, `sfops-approps-annual`, `sec8005-transfer`, `sec7008-coup`, `case-church-1973`, `boland-1982`, `impoundment-1974`, `antideficiency`.
  - `data/statutes/10_programs.yml`, 7 entries with a new `funding` field: `fms`, `fmf`, `imet`, `pko-551`, `pda-506`, `eda-516`, `usai-2016`.
  - 35 new edges, using the new relations `part_of` and `funded_by`.
  - `data/cases.yml`: 12 Supreme Court cases, each with a Wikipedia link (owner's request).
  - `data/institutions.yml`: 28 Who's who entries. An FFRDC entry was added, then dropped at the owner's request.
  - `units.yml`:
    - new Unit 4, "The power of the purse"; old units 4 to 11 are now 5 to 12;
    - programs added to the assistance and arms transfer units;
    - case readings in 5 units;
    - 13 new key terms;
    - 31 Issues for Congress across all 12 units.
  - Member lenses: Jacobs's House Foreign Affairs seat gains `fmf`, `imet`, `pko-551` and `sec7008-coup`. Crow's Armed Services seat gains `usai-2016`, and his No Funds for Iran War Act item gains `defense-approps-annual` and `case-church-1973`.
- Code:
  - `R/helpers.R`: case and Who's who loaders, `usreports_url()`, wiki links that resolve to cases, a `checked` date defaulting to `wiki_reviewed` (2026-11-10).
  - `R/build_pages.R`: funding, "In the courts", "Who's involved", and "Last checked" sections on statute pages; generated `cases/*.qmd` and `cases/index.qmd`; Issues for Congress on unit pages; new validation checks.
  - Graph (`graph.qmd`, `assets/graph.js`): cases drawn as diamonds, with a Court cases switch and their own band in the layers view.
  - Flashcards: case cards and 5-box spaced review (localStorage `wiki-box-<id>`; old `wiki-card-<id>` marks start in box 2).
  - Timeline: includes cases.
  - New files: `whos-who.qmd`, and `R/check_site.R` behind `Rscript R/deploy.R check`.
  - Styles: print layout.
  - Navbar: Court cases, plus a Reference menu.
- Tone rewrite (D-010): the home page, the study guide overview ("Studying as a group" became "Using this guide in an office", with units mapped to committees), and the About page.
- Build: "Built 102 statute pages, 12 case pages, 28 who's who entries, 2 member lenses, 12 study units, 202 edges, 370 source links (327 official)."
- Check: 141 pages, 0 broken internal links; 11 pages at 390px, 0 problems. A separate scan of 16 pages at 390 and 1280px found no JavaScript errors.

| New fact | Verified against |
|---|---|
| Program sections, Antideficiency Act, Impoundment Control Act | GovInfo U.S. Code text and source credits |
| Sec. 8005 ($6B cap), Sec. 7008 text, FY2026 act titles, IMET/FMF/PKO accounts | Pub. L. 119-75 on GovInfo |
| FY2027 continuing resolution through December 11, 2026 | Pub. L. 119-103 on GovInfo |
| Ukraine initiative extended to 2029 | Pub. L. 119-60, Sec. 1243, on GovInfo |
| Case-Church (87 Stat. 129), Boland II (98 Stat. 1935), series anchors (63 Stat. 987; 75 Stat. 717) | Statutes at Large PDFs on GovInfo |
| 12 case citations and holdings; quoted passages | U.S. Reports PDFs on GovInfo; Learning Resources slip opinion on supremecourt.gov |
| Niger coup determination (2023), 2025 rescissions, Learning Resources aftermath | Web search: VOA editorial, Supreme Court docket 25A269, GAO WatchBlog, news |
| 16 U.S. Code sections cited in Who's who; 12 Wikipedia URLs | Fetched; headings and titles match |

**Why / decisions**
- D-010 to D-016 record the owner's choices. D-014 was amended when FFRDCs were dropped.
- Programs enter through their authorizing sections (D-011), so the funding field ties them to an appropriations series without tracking dollars.
- The appropriations series are anchored to their first acts: 1949 for Defense, 1961 for foreign assistance. Sec. 7008 and Sec. 8005 are dated 2026, the act verified, because their first enactment wasn't found.
- Trump v. Hawaii was left out: it turns on the immigration act, which isn't in the wiki.
- "Issues for Congress" was Claude's framing of the approved "discussion prompts" for a Hill audience.

**What failed**
- The Library of Congress U.S. Reports pages and supremecourt.gov (with a plain user agent) block scripts. GovInfo's USREPORTS PDFs work, and supremecourt.gov answers a full browser user agent.
- whitehouse.gov/nsc/ and a State Department bureau path returned 404, so those Who's who entries cite the creating U.S. Code section instead.
- Three first-draft errors were caught by reading the opinions:
  - Youngstown's Defense Production Act point is in the majority opinion, not Jackson's concurrence.
  - The "first time" claims in Boumediene and Zivotofsky come from the dissents.
- The publish run for 8f9d9dd failed at `deploy-pages` ("No artifacts named github-pages"). A manual re-run succeeded.

**Open threads**
- Review the 31 Issues for Congress for balance (owner).
- Unverified in the wiki:
  - Boland I is cited by public law only (97-377); its section is not verified.
  - First enactment of Sec. 7008 and Sec. 8005.
  - The account that funds the Ukraine initiative; the FY2026 Defense act doesn't name it.
  - Who's who role text, written from reference knowledge.
- Review the layer assignments (D-005), which are editorial.
- Jacobs lens: the Security Sector Governance Compacts Act bill number, and whether the Upholding Human Rights Abroad Act's Leahy provision was enacted.
- Committee assignments for the 120th Congress, for both members.
- Watch list in `natsec-wiki/CLAUDE_README.md` (November 10 list plus the November 24 additions). The FY2027 continuing resolution expires December 11, 2026.
- Congress.gov and CRS links were never fetched (403 to scripts); spot-check by hand.
- Pages workflow: the actions target the deprecated Node 20, and one deploy failed transiently. Bump action versions if it recurs.
- The local server is not running.

**Notes for picking this up**
- For ad hoc phone testing, use chromote device emulation (`Emulation.setDeviceMetricsOverride`, `mobile = TRUE`). Desktop Chrome's window can't go below about 500px.
- `pdftotext` is available for reading Statutes at Large PDFs from the GovInfo statute link service.

### Dead graph links, phone layout, plain-language note (committed in 58a71ce)

**Task:** Fix a dead link on every statute page, make the site work on phones including the graph, and rewrite the Title 10/50 page's "Limits of this page" in plain language.

**What changed**
- All 87 statute pages linked `../graph.qmd?focus=<id>`, which 404s. `R/build_pages.R` now writes `graph.html`.
- Phone layout:
  - a short title in the top bar;
  - wide tables scroll inside their own box (`wrapTables()` in `_includes/site.html`);
  - columns hidden on phones in the statute list and the units table;
  - flashcards: a 2×2 button grid and swipe;
  - "hover" and "click" wording changed to work on touch screens.
- Graph:
  - the canvas sizes itself to the phone;
  - details open in a panel that slides up from the bottom;
  - selecting a line explains the link;
  - a full-screen button on the canvas;
  - the layers view uses 3 columns and fits to width on phones;
  - the connections table shows one sentence-style Connection column on phones, with the note in a tappable row (DT Responsive);
  - `net.fit` is patched so the graph refits only when the width changes, not when a phone's address bar shows or hides.
- Desktop fix: the Authority layers view resizes its container instead of spilling over the legend.
- Unit and member graphs show an "Open its page" caption under the graph.
- Title 10/50 page: "Limits of this page" became "Before you rely on this".
- Result: 14 pages at 390px with no overflow, and no JavaScript errors at 390 or 1280px.

**What failed**
- Desktop headless Chrome at `--window-size=390` gave misleading screenshots; phone emulation is required.
- DT Responsive at first dropped the Relationship column on phones; replaced with a single Connection column.

### Session log, decision record and close-up-shop skill (committed in 5b76350; D-009)

**Task:** Set the repo up with a log and decision files and adapt the owner's `close-up-shop` skill from another project.

**What changed**
- `.claude/skills/close-up-shop/SKILL.md`: rewritten for this repo. Removed the other project's data checks (Comtrade manifests, DuckDB) and its branding rule. Added: read commits with `natsec-wiki/docs` excluded; the list of source-of-truth versus generated files; evidence means the render build line and whether each fact was verified; keep `natsec-wiki/CLAUDE_README.md` current (watch list, candidates, inventory); never push or render.
- New `CLAUDE.md` (root): layout, run and publish, working rules, gotchas. Points to `natsec-wiki/CLAUDE_README.md` rather than repeating it.
- New `DECISIONS.md`: D-001 to D-008 recorded after the fact from the 2026-11-10 session, plus D-009.
- New `LOG.md`: this file, with the 2026-11-10 work reconstructed below.

**Why / decisions**
- The repo had no `CLAUDE.md`, and the skill keeps one current. It is kept short; the wiki detail already lives in `CLAUDE_README.md`, which is too long to load into every session.

**Open threads**
- Commit `.claude/`, `CLAUDE.md`, `DECISIONS.md` and `LOG.md`: waiting on the owner.
- Review the layer assignments (D-005): they are editorial and have not been checked one by one.
- Jacobs lens, unverified: the bill number for the Security Sector Governance Compacts Act, and whether the Upholding Human Rights Abroad Act's Leahy vetting provision was enacted. Both say so on her page.
- Committee assignments for the 120th Congress, for both members.
- Recheck the watch list in `natsec-wiki/CLAUDE_README.md` (as of 2026-11-10); several sunsets fall in December 2026.
- Congress.gov bill links follow the standard pattern but were never fetched (403 to scripts). Spot-check by hand.
- The Pages workflow's actions target Node 20, which GitHub has deprecated; runs still pass with a warning. Bump action versions when convenient.

## 2026-11-10

### Legends for the study unit graphs (committed in fa420ec)

**Task:** Add a legend to each study unit's "How they connect" graph.

**What changed**
- `mini_graph_legend()` in `natsec-wiki/R/helpers.R` returns HTML listing only the domains (color), statuses (shape) and relationships (line) present among a unit's statutes, with a note on reading arrow direction.
- `R/build_pages.R` writes a second, `results: asis` chunk after each unit's graph. `.mini-legend` styles in `styles.scss`.
- Rendered and checked in a headless Chrome screenshot of Unit 11. All 11 unit pages carry the legend.

**Notes for picking this up**
- The legend sits in its own chunk because printing an htmlwidget from a `results: asis` chunk is unreliable.
- The main graph page has its own, separate legend in `graph.qmd`.

### Stop tracking CO-06/ and archive/ (committed in d7b2464; D-008)

**Task:** Gitignore the district briefs and the version 1 archive.

**What changed**
- Root `.gitignore` gained `CO-06/`, `archive/` and `natsec-wiki/R/local_deploy.R`; 272 files removed from tracking with `git rm --cached` (still on disk).
- Root `README.md` now lists only `natsec-wiki/` and the site link.

### Version 2 of the wiki (committed in 2b4128a and c7defe2; D-002 to D-007)

**Task:** Restore Rep. Crow's name, add a lens for Rep. Jacobs, add a current-law switch, fix the Statutes filter and the graph-to-table link, add a study-guide hierarchy and civilian harm content, link everything to official sources, and archive version 1.

**What changed**
- Moved the wiki to `natsec-wiki/`; froze version 1 in `archive/natsec-wiki-v1/` and publish it under `v1/` via `R/post_render.R`.
- Rewrote `R/helpers.R` and `R/build_pages.R`: layers, eras, official link builders, validation, generated statute pages, member lens stubs, study units, source manifests.
- New pages: `members/` (two lenses and a comparison), `study/` (overview, 11 units, flashcards, timeline, glossary), `sources.qmd`. New `assets/graph.js` and `_includes/site.html`.
- Data: a `layer` on every statute; new `08_civilian_harm.yml` (5 statutes); 10 new edges; `data/members/crow.yml` and `jacobs.yml`; `data/study/units.yml`; `data/research_sources.csv`.
- Final build: 87 statute pages, 2 member lenses, 11 study units, 167 edges, 266 source links (235 official).
- Link check: 207 of 225 URLs returned 200. The 17 that returned 403 were Congress.gov (blocks scripts) and one news site; the one 404 (Crow press-release index) was fixed.

**Why / decisions**
- The "No Matching Items" bug: Quarto splits listing categories at commas, so "Foreign aid, fragility and sanctions" became two categories. Categories now use `domain_short`, which has no commas.
- The graph and the "Every connection" table were not linked at all. The table is now filtered from the graph's selection through a DataTables search function.

**What failed**
- vis.js hierarchical layout for the "Authority layers" view was unreadable; replaced with a hand-built band layout in `assets/graph.js`.
- Looking up the vis network on the widget object crashed the controller. It lives at `document.getElementById("graph" + el.id).chart`.
- `quarto preview --no-render` re-ran the pre-render build on every request; `serve` uses `servr::httd` on `docs/` instead.
- Sentence cuts at "U.S." and "U.N." in card blurbs; `first_sentence()` now skips abbreviations and requires 90 characters.

### Local runner and GitHub Pages publishing (committed in 2b4128a and c7defe2; D-001)

**Task:** One script to run the wiki locally, and a way to share it with people who won't run code.

**What changed**
- `natsec-wiki/R/deploy.R`: modes `preview`, `render`, `serve`, `zip`. It finds Quarto (PATH, `QUARTO_PATH`, the `quarto` package, RStudio and Positron bundles), requires Quarto 1.4 or later, and installs missing packages.
- `.github/workflows/pages.yml` publishes `natsec-wiki/docs`.

**What failed**
- `shQuote()` on the Quarto path breaks `system2()` on Windows; it now quotes only on other systems.
- The first Pages run failed at `configure-pages` ("Get Pages site failed ... Not Found") because the push came before Pages was set to "GitHub Actions". A manual re-run after the setting was changed succeeded.
