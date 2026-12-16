# Generate the statute and case pages, member pages (when data/members has any), study units,
# site data, and manifests.
# Run from the project root: Rscript R/build_pages.R
# Quarto also runs this before every render (see _quarto.yml).

source("R/helpers.R")

statutes <- load_statutes()
usc_links <- load_usc_links()
edges    <- load_edges()
members  <- load_members()
units    <- load_units()
cases    <- load_cases()
insts    <- load_institutions()
topics   <- load_topics()
acts     <- load_ndaa_acts()
changes  <- load_changes(statutes = statutes, acts = acts)

# validation -------------------------------------------------------------------

member_ids <- purrr::map(members, \(m) unlist(purrr::map(c(m$committees, m$initiatives, m$equities), "statutes")))
unit_ids   <- unlist(purrr::map(units, \(u) c(u$core, u$further)))
unit_cases <- unlist(purrr::map(units, "cases"))
answer_txt <- unlist(purrr::map(units, \(u) purrr::map_chr(u$questions, "a")))
prov_txt   <- unlist(statutes$provisions)
sign_txt   <- c(unlist(purrr::map(statutes$signing, "text")), changes$signing)
issue_txt  <- unlist(purrr::map(units, \(u) purrr::map(u$issues, \(i) c(i$context, unlist(i$sides)))))
unit_txt   <- unlist(purrr::map(units, \(u) c(u$overview, unlist(u$notes))))
gloss      <- load_glossary(units)
# study notes belong to readings on the unit's path
notes_ok   <- purrr::map_lgl(units, \(u) all(names(u$notes) %in% u$core))
case_stat  <- unlist(purrr::map(cases$statutes, \(x) purrr::map_chr(x, "id")))
inst_stat  <- unlist(purrr::map(insts, "statutes"))
fund_acts  <- purrr::map2(statutes$id, statutes$funding, \(id, f) if (length(f$act)) c(id = id, act = f$act))
fund_acts  <- purrr::compact(fund_acts)
fund_ok    <- purrr::map_lgl(fund_acts, \(x) any(edges$from == x[["id"]] & edges$to == x[["act"]] & edges$relation == "funded_by"))

# changes: NDAA records need an act; superseded and repealed laws need the law that did it;
# every record needs an edge between the two laws, except a code title page restating it or
# a changing law that has no page
is_ndaa    <- changes$by %in% "ndaa-annual"
no_page    <- is.na(changes$by)
gone       <- statutes$id[statutes$status %in% c("superseded", "repealed")]
gone_named <- changes$statute[changes$action %in% c("superseded", "repealed")]
pair_ok    <- purrr::pmap_lgl(list(changes$by, changes$statute, changes$by_layer), \(b, t, layer)
  is.na(b) || identical(layer, "code") || any((edges$from == b & edges$to == t) | (edges$from == t & edges$to == b)))
if (!all(gone %in% gone_named)) message("No superseding or repealing record for: ", paste(setdiff(gone, gone_named), collapse = ", "))
if (!all(pair_ok)) message("Changes without an edge: ", paste(changes$by[!pair_ok], "->", changes$statute[!pair_ok], collapse = "; "))

# public laws cited in entry text that are not entries themselves (NDAAs are covered by the
# NDAA page): a to-do list for the rule that a law which changed an entry is in the wiki
# a status note that says "Check current status" goes stale fast: name the ones last
# checked more than two weeks ago, so they are rechecked before the next publish
stale <- statutes[grepl("Check current status", statutes$status_note) & as.Date(statutes$checked) < Sys.Date() - 14, ]
if (nrow(stale)) message("Laws in flux last checked more than 14 days ago (recheck before publishing): ",
                         paste0(stale$id, " (", stale$checked, ")", collapse = ", "))

cited <- stringr::str_extract_all(paste(statutes$status_note, statutes$summary, statutes$significance,
                                        purrr::map_chr(statutes$provisions, paste, collapse = " ")),
                                  "Pub[.] L[.] [0-9]+-[0-9]+") |> unlist() |> unique()
not_in_wiki <- setdiff(sub("Pub[.] L[.] ", "", cited), c(statutes$public_law, acts$public_law))
if (length(not_in_wiki)) message("Public laws cited in entries but not in the wiki: ", paste(sort(not_in_wiki), collapse = ", "))
if (any(no_page)) message(dplyr::n_distinct(changes$law[no_page]), " laws in changes.yml have no page of their own (records with `law` in place of `by`).")

stopifnot(
  "duplicate statute ids"         = !anyDuplicated(statutes$id),
  "statute without topics, or an unknown or repeated topic" =
    all(purrr::map_lgl(statutes$topics, \(x) length(x) > 0 && all(x %in% names(topic_labels)) && !anyDuplicated(x))),
  "unknown status in statutes"    = all(statutes$status %in% names(status_labels)),
  "missing or unknown layer"      = all(statutes$layer %in% names(layer_labels)),
  "edge points to unknown id"     = all(c(edges$from, edges$to) %in% statutes$id),
  "unknown relation in edges"     = all(edges$relation %in% edge_relations),
  "[[wiki link]] to unknown id"   = all(wiki_ids(c(statutes$summary, statutes$significance, prov_txt, sign_txt, answer_txt, issue_txt,
                                                   unit_txt, cases$holding, cases$significance, cases$response,
                                                   cases$standing)) %in% c(statutes$id, cases$id)),
  "[[wiki link]] in a glossary term to unknown id" = all(wiki_ids(c(gloss$definition, gloss$more)) %in% c(statutes$id, cases$id)),
  "study note for a statute not on the unit's reading path" = all(notes_ok),
  "case id clashes with a statute" = !any(cases$id %in% statutes$id) && !anyDuplicated(cases$id),
  "case without topics, or an unknown or repeated topic" =
    all(purrr::map_lgl(cases$topics, \(x) length(x) > 0 && all(x %in% names(topic_labels)) && !anyDuplicated(x))),
  "case points to unknown statute" = all(case_stat %in% statutes$id),
  "case without official opinion" = all(!is.na(cases$opinion_url)),
  "wikipedia link not on en.wikipedia.org" = all(is.na(cases$wikipedia) | grepl("^https://en\\.wikipedia\\.org/wiki/", cases$wikipedia)),
  "study unit points to unknown case" = all(unit_cases %in% cases$id),
  "who's who points to unknown id" = all(inst_stat %in% statutes$id),
  "duplicate who's who ids"       = !anyDuplicated(purrr::map_chr(insts, "id")),
  "funding act is not a statute"  = all(purrr::map_chr(fund_acts, "act") %in% statutes$id),
  "funding act without funded_by edge" = all(fund_ok),
  "member file points to unknown id" = all(unlist(member_ids) %in% statutes$id),
  "study unit points to unknown id"  = all(unit_ids %in% statutes$id),
  "duplicate unit ids"            = !anyDuplicated(purrr::map_chr(units, "id")),
  "topics.yml must list every topic once" = setequal(purrr::map_chr(topics, "id"), names(topic_labels)) &&
                                            length(topics) == length(topic_labels),
  "topics.yml points to unknown unit" = all(unlist(purrr::map(topics, "units")) %in% purrr::map_chr(units, "id")),
  "[[wiki link]] in topics.yml to unknown id" = all(wiki_ids(purrr::map_chr(topics, "summary")) %in% c(statutes$id, cases$id)),
  "text_links.csv points to unknown statute" = all(load_text_links()$id %in% statutes$id),
  "usc_links.csv points to unknown statute" = all(usc_links$id %in% statutes$id),
  # a changed `usc` cite needs its links rebuilt: Rscript R/usc_links.R
  "usc_links.csv is out of date; run Rscript R/usc_links.R" = all(purrr::map_lgl(
    which(!is.na(statutes$usc) & !grepl("^formerly", statutes$usc) & statutes$layer != "code"),
    \(i) identical(usc_links$part[usc_links$id == statutes$id[i]], trimws(strsplit(statutes$usc[i], "[;,]")[[1]])))),
  "executive order without a Federal Register cite" = all(!is.na(statutes$fr[statutes$is_order])),
  "signing statement without text or a link" =
    all(purrr::map_lgl(purrr::compact(statutes$signing), \(x) all(c("text", "url") %in% names(x)))) &&
    all(is.na(changes$signing) == is.na(changes$signing_url)),
  "unknown status in objections.yml" =
    all(purrr::map_chr(load_objections()$followups, "status") %in% names(objection_status)),
  "[[wiki link]] in objections.yml to unknown id" =
    all(wiki_ids(readLines("data/objections.yml", encoding = "UTF-8")[!grepl("^#", readLines("data/objections.yml", encoding = "UTF-8"))]) %in%
          c(statutes$id, cases$id)),
  "duplicate fiscal year in ndaa_acts.yml" = !anyDuplicated(acts$fy),
  "change to an unknown statute"  = all(changes$statute %in% statutes$id),
  "change by an unknown law"      = all(changes$by[!no_page] %in% statutes$id),
  "change needs a wiki id (by) or the law's name (law), not both" = all(no_page != is.na(changes$law)),
  "change by a law with no page needs its date and a public law number or Statutes at Large cite" =
    all(!is.na(changes$date[no_page]) & (!is.na(changes$law_no[no_page]) | !is.na(changes$stat[no_page]))),
  "change names a law that has a page; use its wiki id" = 
    # the 1994 nuclear act is one title of Pub. L. 103-236, whose other titles have no page
    !any(stats::na.omit(changes$law_no) %in% setdiff(c(statutes$public_law[statutes$layer != "provision"], acts$public_law), "103-236")),
  "unknown action in changes.yml" = all(changes$action %in% names(change_actions)),
  "NDAA change without a fiscal year in ndaa_acts.yml" = all(changes$fy[is_ndaa] %in% acts$fy),
  "fiscal year or route on a change that is not an NDAA" = all(is.na(changes$fy[!is_ndaa]) & is.na(changes$route[!is_ndaa])),
  "unknown route in changes.yml"  = all(is.na(changes$route) | changes$route %in% names(route_labels)),
  "[[wiki link]] in changes.yml to unknown id" = all(wiki_ids(c(changes$what, changes$route_note)) %in% c(statutes$id, cases$id)),
  "superseded or repealed law without a record naming what did it" = all(gone %in% gone_named),
  "change without an edge between the two laws" = all(pair_ok)
)

# popups need short definitions, and the glossary page a fuller explanation of each term
wordy <- gloss$term[stringr::str_count(gloss$definition, "\\S+") > 30]
if (length(wordy)) message("Glossary definitions too long for a popup: ", paste(wordy, collapse = ", "))
bare <- merge_glossary(gloss) |> dplyr::filter(is.na(more)) |> dplyr::pull(term)
if (length(bare)) message("Glossary terms with no fuller explanation: ", paste(bare, collapse = ", "))

# statutes no unit covers are allowed, but worth knowing about
uncovered <- setdiff(statutes$id, unit_ids)
if (length(uncovered)) message("Not in any study unit: ", paste(uncovered, collapse = ", "))

short_of <- stats::setNames(statutes$short, statutes$id)
sources  <- build_sources(statutes)
links    <- official_links(statutes, usc_links = usc_links)

# helpers for page text --------------------------------------------------------

# comma-separated links to statute pages from inside statutes/
sib_links <- function(ids) paste0("[", short_of[ids], "](", ids, ".qmd)", collapse = ", ")

# markdown table of every edge touching one statute
connections_md <- function(id) {
  out <- edges |>
    dplyr::filter(from == id) |>
    dplyr::transmute(rel = relation_labels[relation], other = to, note)
  inc <- edges |>
    dplyr::filter(to == id) |>
    dplyr::transmute(rel = relation_inverse[relation], other = from, note)
  rows <- dplyr::bind_rows(out, inc)
  if (nrow(rows) == 0) return("No connections recorded yet.")

  c(
    "| This statute | Other statute | Note |",
    "|---|---|---|",
    paste0("| ", rows$rel, " | [", short_of[rows$other], "](", rows$other, ".qmd){.subj} | ", rows$note, " |")
  )
}

# A statute's own knowledge graph: the law, every law and court case linked to it, and
# the links among them. Written into the page as data for assets/statute-graph.js, which
# draws it with assets/vis/vis-network.min.js, so statute pages run no R at render time.
statute_graph_md <- function(id) {
  # inside tibble(), `id` would mean the new column, so name the page's own law apart
  focal_id <- id
  html <- \(x) htmltools::htmlEscape(dplyr::coalesce(as.character(x), ""))
  st_ids <- c(id, setdiff(unique(c(edges$to[edges$from == id], edges$from[edges$to == id])), id))
  cs <- cases[purrr::map_lgl(cases$statutes, \(x) id %in% purrr::map_chr(x, "id")), ]
  if (length(st_ids) + nrow(cs) < 2) return(character(0))

  s <- statutes[match(st_ids, statutes$id), ]
  nodes <- dplyr::bind_rows(
    tibble::tibble(
      id = s$id, label = s$short, color = unname(topic_colors[s$topic]),
      # shape encodes legal status, as in the main graph
      shape = dplyr::case_when(s$status == "in-force" ~ "dot",
                               s$status %in% c("partly-expired", "lapsed") ~ "square", .default = "triangleDown"),
      size = dplyr::if_else(s$id == focal_id, 24, 14), focal = s$id == focal_id, historic = s$historic,
      url = paste0(s$id, ".html"),
      title = paste0("<b>", html(s$title), "</b><br>", s$year, " | ", s$status_label, " | ", s$layer_label)
    ),
    tibble::tibble(
      id = cs$id, label = cs$short, color = unname(topic_colors[cs$topic]), shape = rep("diamond", nrow(cs)),
      size = 14, focal = FALSE, historic = FALSE, url = paste0("../cases/", cs$id, ".html"),
      title = paste0("<b>", html(cs$name), "</b><br>", cs$citation, " (", cs$year, ")")
    )
  )

  # the recorded links among these laws, and each case's rulings on them
  rulings <- purrr::map2(cs$id, cs$statutes, \(cid, x) tibble::tibble(
    from = cid, to = purrr::map_chr(x, "id"), relation = "ruled_on", note = purrr::map_chr(x, "effect")
  )) |> purrr::list_rbind()
  graph_edges <- dplyr::bind_rows(edges |> dplyr::filter(from %in% st_ids, to %in% st_ids), rulings) |>
    dplyr::filter(to %in% st_ids)
  name_of <- c(stats::setNames(statutes$short, statutes$id), stats::setNames(cases$short, cases$id))
  vis_edges <- graph_edges |>
    dplyr::transmute(
      from, to, arrows = dplyr::if_else(relation == "related", "", "to"), dashes = relation == "related",
      color = unname(relation_colors[relation]),
      title = paste0(html(name_of[from]), " <b>", relation_labels[relation], "</b> ", html(name_of[to]), "<br>", html(note))
    )
  # "</" inside a script element is written "<\/", which JSON reads the same
  json <- gsub("</", "<\\/", jsonlite::toJSON(list(nodes = nodes, edges = vis_edges), auto_unbox = TRUE), fixed = TRUE)

  # legend: only the lead topics, shapes, and relationships that appear
  item <- \(inner, label) paste0("<span class=\"legend-item\">", inner, label, "</span>")
  tops <- names(topic_labels)[names(topic_labels) %in% c(s$topic, cs$topic)]
  shapes <- c(dot = "In force", square = "Partly expired or lapsed", triangleDown = "Repealed or superseded", diamond = "Supreme Court case")
  css <- c(dot = "shape-dot", square = "shape-square", triangleDown = "shape-triangle", diamond = "shape-diamond")
  used <- names(shapes)[names(shapes) %in% nodes$shape]
  rels <- names(relation_labels)[names(relation_labels) %in% graph_edges$relation]

  c(
    "## Knowledge graph",
    "",
    paste0("This law, every law and court case linked to it, and the links among them. Select a law for a link to its page, ",
           "or a line to see why two laws connect; drag to rearrange. ",
           # graph.html, not graph.qmd: Quarto leaves .qmd links that carry a query string unconverted
           "[Open it in the full knowledge graph](../graph.html?focus=", id, ")."),
    "",
    "```{=html}",
    "<div class=\"statute-graph\"></div>",
    "<p class=\"graph-pick\" aria-live=\"polite\">Select a law for a link to its page, or a line to see why two laws connect.</p>",
    "<div class=\"graph-legend mini-legend\">",
    paste0("<div><strong>Lead topic (color)</strong>",
           paste0(item(paste0("<span class=\"swatch\" style=\"background:", topic_colors[tops], "\"></span>"), topic_short[tops]),
                  collapse = " "), "</div>"),
    paste0("<div><strong>Status (shape)</strong>",
           paste0(item(paste0("<span class=\"shape ", css[used], "\"></span>"), shapes[used]), collapse = " "), "</div>"),
    if (length(rels)) paste0("<div><strong>Relationship (arrow)</strong>", relation_key(rels), "</div>"),
    "</div>",
    paste0("<script type=\"application/json\" id=\"statute-graph-data\">", json, "</script>"),
    "<script src=\"../assets/vis/vis-network.min.js\"></script>",
    "<script src=\"../assets/statute-graph.js\"></script>",
    "```",
    ""
  )
}

# for a code-title page: every other statute in the wiki codified in that title
members_md <- function(s) {
  if (is.na(s$code_title)) return(character(0))
  m <- statutes |>
    dplyr::filter(purrr::map_lgl(usc_titles, \(x) s$code_title %in% x), id != s$id) |>
    dplyr::arrange(year)
  c(
    "## Statutes in this wiki codified here",
    "",
    "| Statute | Year | Citation | Status |",
    "|---|---|---|---|",
    paste0("| [", m$short, "](", m$id, ".qmd){.subj} | ", m$year, " | ", m$usc, " | ", m$status_label, " |"),
    ""
  )
}

# "Topics." line: each topic links to the statute list filtered to it, lead topic first
topics_md <- function(tops) {
  n <- purrr::map_int(tops, \(k) sum(has_topic(statutes$topics, k)))
  links <- paste0("[", topic_labels[tops], "](index.html?topic=", tops, ") (",
                  if (length(tops) > 1) c("lead topic, ", rep("", length(tops) - 1)) else "", n, " statutes)")
  paste0("- **", if (length(tops) > 1) "Topics" else "Topic", ".** ", and_join(links),
         ". Each link lists the statutes under that topic; see also [what each topic covers](../index.qmd#what-this-guide-covers).")
}

# where a statute sits: topics, layer, dependencies, code titles, study units, member lenses
position_md <- function(s) {
  builds_on  <- edges |> dplyr::filter(from == s$id, relation %in% dependency_relations) |> dplyr::pull(to) |> unique()
  built_upon <- edges |> dplyr::filter(to == s$id, relation %in% dependency_relations) |> dplyr::pull(from) |> unique()
  titles     <- s$usc_titles[[1]]
  title_pages <- intersect(paste0("title", titles, "-usc"), statutes$id)

  in_units <- purrr::keep(units, \(u) s$id %in% c(u$core, u$further))
  unit_md <- purrr::map_chr(in_units, \(u) {
    role <- if (s$id %in% u$core) "core reading" else "further reading"
    paste0("[Unit ", u$number, ": ", u$title, "](../study/units/", u$id, ".qmd) (", role, ")")
  })

  inst_hits <- purrr::keep(insts, \(x) s$id %in% x$statutes)
  inst_md <- purrr::map_chr(inst_hits, \(x) paste0("[", x$short, "](../whos-who.qmd#", x$id, ")"))

  lens_md <- purrr::map_chr(members, \(m) {
    hits <- c(
      purrr::map_chr(purrr::keep(m$committees, \(x) s$id %in% x$statutes), "short"),
      purrr::map_chr(purrr::keep(m$initiatives, \(x) s$id %in% x$statutes), "short"),
      purrr::map_chr(purrr::keep(m$equities, \(x) s$id %in% x$statutes), "short")
    )
    if (!length(hits)) return(NA_character_)
    paste0("[", m$name, "](../members/", m$slug, ".qmd): ", paste(unique(hits), collapse = "; "))
  }) |>
    stats::na.omit()

  c(
    "## Where it sits",
    "",
    # index.html, not index.qmd: Quarto leaves .qmd links that carry a query string unconverted
    topics_md(s$topics[[1]]),
    paste0("- **Layer.** ", s$layer_label, ". ", layer_desc[[s$layer]], " ([How the layers work](../study/index.qmd#the-authority-stack))"),
    if (length(builds_on)) paste0("- **Builds on.** ", sib_links(builds_on), "."),
    if (length(built_upon)) paste0("- **Built upon by.** ", sib_links(built_upon), "."),
    if (length(title_pages)) paste0("- **Codified in.** ", sib_links(title_pages), "."),
    paste0("- **Era.** ", s$era, " ([timeline](../study/timeline.qmd))."),
    if (length(unit_md)) paste0("- **Study.** ", paste(unit_md, collapse = "; "), "."),
    if (length(inst_md)) paste0("- **Who's involved.** ", paste(inst_md, collapse = ", "), "."),
    if (length(lens_md)) paste0("- **Member lenses.** ", paste(lens_md, collapse = ". "), "."),
    ""
  )
}

# for a program: the account, the act that funds it, who runs it, and the committees
funding_md <- function(s) {
  f <- s$funding[[1]]
  if (!length(f)) return(character(0))
  cap <- function(x) paste0(toupper(substr(x, 1, 1)), substring(x, 2))
  act <- if (length(f$act)) paste0(" in the [", short_of[[f$act]], "](", f$act, ".qmd)") else ""
  c(
    "## Funding and administration",
    "",
    if (length(f$account)) paste0("- **Account.** ", cap(f$account), if (length(f$where)) paste0(", ", f$where), act, "."),
    if (length(f$agency)) paste0("- **Run by.** ", cap(f$agency), "."),
    if (length(f$committees)) paste0("- **Committees.** ", cap(f$committees), "."),
    if (length(f$note)) paste0("- **Note.** ", cap(f$note)),
    ""
  )
}

# the President's statement on signing the law, where it speaks to something on this page
signing_md <- function(s) {
  g <- s$signing[[1]]
  if (!length(g)) return(character(0))
  c(
    "## Signing statement",
    "",
    paste0(link_wiki(g$text, statutes), " ([Read the statement](", g$url, ").)"),
    "",
    paste0("A signing statement gives the President's view of a law. It is not part of the law. See ",
           "[what these statements do](../orders-statements.qmd#signing-statements)."),
    ""
  )
}

# court cases that decided questions about this statute
courts_md <- function(id) {
  hits <- purrr::keep(seq_len(nrow(cases)), \(i) id %in% purrr::map_chr(cases$statutes[[i]], "id"))
  if (!length(hits)) return(character(0))
  lines <- purrr::map_chr(hits, \(i) {
    eff <- purrr::keep(cases$statutes[[i]], \(x) x$id == id)[[1]]$effect
    paste0("- [", cases$short[i], "](../cases/", cases$id[i], ".qmd) (", cases$year[i], "). ", eff)
  })
  c("## In the courts", "", lines, "")
}

# changes by later laws -------------------------------------------------------------

# "sec. 1045", "secs. 101-103"; a cite that names its own unit ("Titles I to V") takes none
sec_word <- function(x) {
  if (grepl("^(Title|Chapter|Division|Subtitle)", x)) "" else if (grepl("[,-]| and | to |following", x)) "secs. " else "sec. "
}

# the changing law, linked from a statute page; an NDAA links to its act on the NDAA page
law_link <- function(r, article = FALSE) {
  the <- if (article) "the " else ""
  # a law with no page is named in full, with its number
  if (is.na(r$by)) return(paste0(the, r$law, if (!is.na(r$law_no)) paste0(" (Pub. L. ", r$law_no, ")")))
  if (r$by == "ndaa-annual") return(paste0(the, "[FY", r$fy, " NDAA](../ndaa-history.qmd#fy", r$fy, ")"))
  if (identical(r$by_layer, "code")) return(paste0(the, r$by_year, " enactment of [", r$by_short, "](", r$by, ".qmd)"))
  paste0(the, "[", r$by_short, "](", r$by, ".qmd)")
}

# Each page links a document once. `seen` is an environment holding the URLs a page has
# already linked; link_once() links a URL the first time and returns plain text after.
new_seen <- function(urls = character(0)) { e <- new.env(); e$urls <- stats::na.omit(urls); e }
link_once <- function(text, url, seen, tip = NULL) {
  if (is.na(url) || sub("/$", "", url) %in% sub("/$", "", seen$urls)) return(text)
  seen$urls <- c(seen$urls, url)
  paste0("[", text, "](", url, if (length(tip)) paste0(" \"", tip, "\""), ")")
}

# "sec. 1203 (130 Stat. 2474, readable text)", linked to the page where the section begins;
# for a change made by a whole law, just the page
section_md <- function(r, seen) {
  spot <- if (is.na(r$section)) "law" else "section"
  text <- if (!is.na(r$text_link) && !r$text_link %in% seen$urls)
    paste0(", ", link_once("readable text", r$text_link, seen, paste0("GovInfo web page, opened where the ", spot, " begins")))
  pg <- if (!is.na(r$stat)) paste0(link_once(r$stat, r$stat_link, seen,
                                             paste0("Enacted text on GovInfo, at the page where the ", spot, " begins")), text)
  if (is.na(r$section)) return(if (length(pg)) pg else "")
  paste(c(paste0(sec_word(r$section), r$section), if (length(pg)) paste0("(", pg, ")")), collapse = " ")
}

# one change as a card: year, action, the law and section, what changed, and for an
# NDAA the route it took. side "target" is the changed law's page, "source" the changer's
change_md <- function(r, seen, side = "target") {
  badge <- paste0("[", r$year, "]{.change-year} [", change_actions[[r$action]], "]{.change-action .action-", r$action, "}")
  head <- if (side == "target") {
    paste(c(paste0(badge, if (r$action == "enacted") " in " else " by ", law_link(r, article = TRUE)), section_md(r, seen)) |>
            purrr::discard(\(x) !nzchar(x)), collapse = ", ")
  } else {
    paste(c(paste0(badge, " [", short_of[[r$statute]], "](", r$statute, ".qmd)"), section_md(r, seen)) |>
            purrr::discard(\(x) !nzchar(x)), collapse = if (is.na(r$section)) ", " else ", by ")
  }
  statement <- if (!is.na(r$statement_url)) {
    s_link <- link_once("explanatory statement", r$statement_url, seen)
    paste0(" (", if (s_link == "explanatory statement") "explanatory statement, linked above" else s_link, ")")
  }
  route <- if (!is.na(r$route)) paste0(
    "[How it got in:]{.change-label} ", link_once(route_labels[[r$route]], "../ndaa.qmd#routes", seen), ". ",
    link_wiki(dplyr::coalesce(r$route_note, ""), statutes), statement)
  signing <- if (!is.na(r$signing)) paste0("[Signing statement:]{.change-label} ", link_wiki(r$signing, statutes),
                                           " ([read it](", r$signing_url, "))")
  open <- if (side == "source") paste0("::: {.change data-statute=\"", r$statute, "\"}") else "::: {.change}"
  c(open, head, "", link_wiki(r$what, statutes), "", if (length(route)) c(route, ""), if (length(signing)) c(signing, ""), ":::", "")
}

# later laws that changed this statute, oldest first, under a line saying the list is partial
changes_md <- function(s, l, seen) {
  rows <- changes |> dplyr::filter(statute == s$id)
  scope <- changes_scope(s, l, nrow(rows))
  if (!nrow(rows) && !length(scope)) return(character(0))
  c("## Changes by later laws", "", if (length(scope)) c(scope, ""),
    unlist(purrr::map(seq_len(nrow(rows)), \(i) change_md(rows[i, ], seen))))
}

# what the list leaves out, and where GovInfo lists every amendment: the notes after each
# section of the Code. Orders, the Constitution, Code titles, and the annual series have none
changes_scope <- function(s, l, n) {
  if (s$is_order || s$layer %in% c("constitution", "code") || grepl("-annual$", s$id)) return(NULL)
  notes <- if (!is.na(l$code_link)) paste0("notes after each section in [GovInfo's U.S. Code](", l$code_link, ")")
  if (n) paste0(if (n == 1) "This is the main change" else "These are the main changes", ", not every amendment.",
                if (length(notes)) paste0(" The ", notes, " list them all."))
  else if (length(notes)) paste0("No major changes are recorded here. The ", notes, " list every amendment.")
}

# what this law changed in other statutes; the NDAA's own page points to the NDAA page
changes_made_md <- function(s, seen) {
  if (s$id == "ndaa-annual") {
    n <- sum(is_ndaa)
    return(c("## Changes it made to other laws", "",
             paste0("This wiki records ", n, " changes that defense authorization acts made to its entries, ",
                    "each with the section, what it did, and how it got into the act. They are listed by act on ",
                    "[What each NDAA changed](../ndaa-history.qmd) and on each entry's page."), ""))
  }
  rows <- changes |> dplyr::filter(by %in% s$id)
  if (!nrow(rows)) return(character(0))
  c("## Changes it made to other laws", "", unlist(purrr::map(seq_len(nrow(rows)), \(i) change_md(rows[i, ], seen, "source"))))
}

# "sec. 10 of the Militia Act of 1795 (1795)", for the banner on a superseded or repealed law
replaced_by_md <- function(id) {
  rows <- changes |> dplyr::filter(statute == id, action %in% c("superseded", "repealed"))
  purrr::map_chr(seq_len(nrow(rows)), \(i) {
    r <- rows[i, ]
    # a code title's link already names its year ("the 1956 enactment of Title 10")
    paste0(if (!is.na(r$section)) paste0(sec_word(r$section), r$section, " of ") else "", law_link(r, article = TRUE),
           if (!identical(r$by_layer, "code")) paste0(" (", r$year, ")"))
  })
}

# sources for one statute. The official text is linked once, in the bar under the
# title, so the list holds only the other sources.
sources_md <- function(s, l, seen) {
  # listed sources the page has not already linked, in the bar or a change card
  src <- sources |>
    dplyr::filter(statute_id == s$id, source_type %in% c("Official government source", "Secondary or status source"),
                  !sub("/$", "", url) %in% sub("/$", "", seen$urls)) |>
    dplyr::distinct(url, .keep_all = TRUE)
  have <- c(if (!is.na(l$enact_link)) if (s$is_order) "order as issued" else "enacted text",
            if (!is.na(l$code_link)) "current U.S. Code")
  c(
    if (length(have)) c(paste0("The ", paste(have, collapse = " and "), " (GovInfo, official) ",
                               if (length(have) == 2) "are" else "is", " linked at the top of the page."), ""),
    if (nrow(src)) paste0("- ", src$source_type, ": [", src$label, "](", src$url, ")")
  )
}

# a labeled citation in the bar under the title, linked when there is official text
law_md <- function(label, text, url, tip) {
  if (is.na(text) || !nzchar(text)) return(NULL)
  cite <- if (is.na(url)) paste0("[", text, "]{.cite}") else paste0("[", text, "](", url, " \"", tip, "\"){.cite .cite-link}")
  cite_group(label, cite)
}

# a label and its links, kept together when the bar wraps
cite_group <- function(label, cites) paste0("[[", label, "]{.cite-label} ", paste(cites, collapse = " "), "]{.cite-group}")

# the bar under the title: lead topic, status, and layer, then the enacted law and its
# place in the U.S. Code, each linked once to its official text
header_md <- function(s, l) {
  enacted <- paste(stats::na.omit(c(if (!is.na(s$public_law)) paste("Pub. L.", s$public_law), s$stat, s$fr)), collapse = ", ")
  texts <- l$texts[[1]]
  # one "Readable text" label, then a link for each source
  readable <- if (nrow(texts)) cite_group("Readable text", paste0(
    "[", texts$label, "](", texts$url, " \"Text that is easier to read and search\"){.cite .cite-link}"))
  law <- c(
    law_md(paste0(if (s$is_order) "Issued" else "Enacted", if (l$scanned) " (scan)"), enacted, l$enact_link,
           paste0(if (s$is_order) "The order" else "Enacted text", " on GovInfo (official)", if (l$scanned) ", as page images")),
    readable,
    # with no other readable text, a linked section of the current Code is it; the pages for
    # whole Code titles link to a contents list, so they do not say so
    if (!is.na(s$usc) && nzchar(s$usc)) cite_group(
      if (nrow(texts) || is.na(l$code_link) || !is.na(s$code_title)) "Codified" else "Codified (readable text)",
      code_cite_md(s$id, s$usc, l$code_link, "Current U.S. Code on GovInfo (official)", usc_links))
  )
  c(
    paste0(":::: {.cite-bar .topic-", s$topic, "}"),
    "::: {.cite-badges}",
    paste0("[", s$topic_name, "]{.topic-badge .topic-", s$topic, "} [", s$status_label, "]{.status .status-", s$status,
           "} [", s$layer_label, "]{.layer-badge}"),
    ":::",
    if (length(law)) c("::: {.cite-law}", paste(law, collapse = " "), ":::"),
    "::::",
    ""
  )
}

# full .qmd text for one statute (s and l are one-row tibbles)
page_md <- function(s, l) {
  cites <- c(
    if (!is.na(s$public_law)) paste("Pub. L.", s$public_law),
    stats::na.omit(c(s$stat, s$fr, s$usc))
  )

  # no categories: the bar under the title shows the lead topic, status, and layer once
  front <- list(
    title      = s$title,
    year       = s$year,
    topic      = s$topic_name,
    layer      = s$layer_label,
    status     = s$status_label,
    cite       = paste(cites, collapse = "; ")
  )

  # name the law that superseded or repealed it; build validation guarantees there is one
  historic_note <- if (s$historic) c(
    "::: {.callout-warning .historic-banner}",
    paste0("This law was **", tolower(s$status_label), "** by ", and_join(replaced_by_md(s$id)), ". ",
           "It is kept for its history and its links to current law. ",
           "The site-wide switch in the top bar hides repealed and superseded laws from lists, tables, and graphs."),
    ":::",
    ""
  )

  # an order is not a statute, so say what it is
  order_note <- if (s$is_order) c(
    "::: {.callout-note appearance=\"simple\" icon=\"false\"}",
    paste0("This is an executive order, not a statute. The President issued it under powers that the Constitution or a statute ",
           "grants; it binds the executive branch, and a later President can change or revoke it without Congress. See ",
           "[how orders relate to laws](../orders-statements.qmd#orders-rest-on-laws)."),
    ":::",
    ""
  )

  # link each document once: the bar's links first, then change cards, then sources
  seen <- new_seen(c(l$enact_link, l$code_texts[[1]]$url, l$texts[[1]]$url))
  changes_part <- c(changes_md(s, l, seen), changes_made_md(s, seen))
  sources_part <- sources_md(s, l, seen)

  c(
    "---",
    trimws(yaml::as.yaml(front)),
    "---",
    "",
    "<!-- Generated by R/build_pages.R from data/. Edit the YAML, not this file. -->",
    "",
    header_md(s, l),
    historic_note,
    order_note,
    link_wiki(s$summary, statutes),
    "",
    "## Key provisions",
    "",
    paste0("- ", link_wiki(s$provisions[[1]], statutes)),
    "",
    "## Why it matters",
    "",
    link_wiki(s$significance, statutes),
    "",
    "## Current status",
    "",
    s$status_note,
    "",
    paste0("[Last checked ", long_date(s$checked), ".]{.checked}"),
    "",
    signing_md(s),
    funding_md(s),
    changes_part,
    courts_md(s$id),
    members_md(s),
    position_md(s),
    "## Connections",
    "",
    connections_md(s$id),
    "",
    statute_graph_md(s$id),
    "## Sources",
    "",
    sources_part,
    "",
    paste0("Tags: ", paste(s$tags[[1]], collapse = ", ")),
    ""
  )
}

# write a file only when its content changed, so Quarto can skip unchanged pages
write_if_changed <- function(lines, path) {
  if (!file.exists(path) || !identical(readLines(path, warn = FALSE), lines)) {
    writeLines(lines, path, useBytes = TRUE)
  }
}

# drop generated pages whose source was removed
prune <- function(dir, keep) {
  stale <- setdiff(list.files(dir, pattern = "\\.qmd$"), c(keep, list.files(dir, pattern = "^_")))
  invisible(file.remove(file.path(dir, stale)))
}

# statute pages ----------------------------------------------------------------

dir.create("statutes", showWarnings = FALSE)
prune("statutes", c(paste0(statutes$id, ".qmd"), "index.qmd"))
for (i in seq_len(nrow(statutes))) {
  write_if_changed(page_md(statutes[i, ], links[i, ]), file.path("statutes", paste0(statutes$id[i], ".qmd")))
}

# statute list: one table with filters, sorting, and a shareable URL -------------
# Written as raw HTML so each row can carry the data attributes that
# assets/statute-table.js filters and sorts on; ?topic=, ?layer=, ?status=,
# ?title=, and ?q= in the URL preset the filters.

esc <- \(x) htmltools::htmlEscape(dplyr::coalesce(as.character(x), ""))
code_nums <- purrr::map(statutes$usc_titles, \(x) sort(as.integer(x)))
cite_txt <- purrr::pmap_chr(list(statutes$public_law, statutes$stat, statutes$fr, statutes$usc), \(p, st, f, u)
  paste(stats::na.omit(c(if (!is.na(p)) paste("Pub. L.", p), st, f, u)), collapse = "; "))

select_md <- function(id, label, all, values, labels, counts) {
  c(paste0("<label for=\"sf-", id, "\">", label),
    paste0("<select id=\"sf-", id, "\"><option value=\"\">", all, "</option>"),
    paste0("<option value=\"", values, "\">", esc(labels), " (", counts, ")</option>"),
    "</select></label>")
}
count_in <- \(x, levels) as.integer(table(factor(x, levels = levels)))
all_titles <- sort(unique(unlist(code_nums)))
# laws under each topic, counting other topics as well as leads
topic_counts <- purrr::map_int(names(topic_labels), \(k) sum(has_topic(statutes$topics, k)))
# the lead topic, then the others in smaller type
topic_cell <- purrr::map2_chr(statutes$topic, statutes$topics, \(lead, all) {
  also <- setdiff(all, lead)
  paste0("<span class=\"sf-dot topic-", lead, "\"></span>", esc(topic_short[[lead]]),
         if (length(also)) paste0("<span class=\"sf-also\">also ", esc(paste(topic_short[also], collapse = ", ")), "</span>"))
})

# a core reading is on some study unit's reading path; the rest are the laws that changed
# them, the related laws, and the further reading
core_ids <- unique(unlist(purrr::map(units, "core")))
reading <- dplyr::if_else(statutes$id %in% core_ids, "core", "other")

rows <- paste0(
  "<tr data-statute=\"", statutes$id, "\" data-topics=\" ", purrr::map_chr(statutes$topics, paste, collapse = " "),
  " \" data-reading=\"", reading,
  "\" data-layer=\"", statutes$layer,
  "\" data-status=\"", statutes$status, "\" data-titles=\" ", purrr::map_chr(code_nums, paste, collapse = " "), " \"",
  " data-year=\"", statutes$year, "\" data-name=\"", esc(tolower(statutes$title)), "\"",
  " data-topic-rank=\"", match(statutes$topic, names(topic_labels)), "\"",
  " data-layer-rank=\"", match(statutes$layer, names(layer_labels)), "\"",
  " data-status-rank=\"", match(statutes$status, names(status_labels)), "\"",
  " data-tags=\"", esc(purrr::map_chr(statutes$tags, paste, collapse = " ")), "\">",
  "<td class=\"sf-name\"><a href=\"", statutes$id, ".html\">", esc(statutes$title), "</a>",
  dplyr::if_else(reading == "core", "<span class=\"sf-core\" title=\"On a study unit's core reading path\">Core</span>", ""),
  "<span class=\"sf-sum\">", esc(plain_wiki(first_sentence(statutes$summary), statutes)), "</span></td>",
  "<td class=\"sf-year\">", statutes$year, "</td>",
  "<td class=\"sf-topic\">", topic_cell, "</td>",
  "<td class=\"sf-layer\">", esc(statutes$layer_label), "</td>",
  "<td class=\"sf-status\"><span class=\"status status-", statutes$status, "\">", esc(statutes$status_label), "</span></td>",
  "<td class=\"sf-cite\">", esc(cite_txt), "</td></tr>"
)

sort_th <- \(key, label, cls) paste0("<th class=\"", cls, "\" data-sort=\"", key, "\" aria-sort=\"none\"><button type=\"button\">", label, "</button></th>")

write_if_changed(c(
  "---",
  "title: \"Statutes\"",
  paste0("subtitle: \"All ", sum(!statutes$is_order), " laws in the wiki, and ", sum(statutes$is_order),
         " executive orders that carry out those laws or fill gaps they leave, each with its bottom line. Start with the core readings, or filter by topic, layer, status, or U.S. Code title, or search by name, citation, or subject.\""),
  "toc: false",
  "page-layout: full",
  "---",
  "",
  "<!-- Generated by R/build_pages.R from data/statutes. Behavior is in assets/statute-table.js. -->",
  "",
  "```{=html}",
  "<div class=\"statute-filters\" role=\"search\">",
  "<label for=\"sf-q\" class=\"sf-search\">Search",
  "<input type=\"search\" id=\"sf-q\" placeholder=\"Name, citation, or subject\" autocomplete=\"off\"></label>",
  select_md("reading", "Show", "All laws", c("core", "other"), c("Core readings", "Amending and related laws"),
            count_in(reading, c("core", "other"))),
  select_md("topic", "Topic", "All topics", names(topic_labels), topic_labels, topic_counts),
  select_md("layer", "Layer", "All layers", names(layer_labels), layer_labels, count_in(statutes$layer, names(layer_labels))),
  select_md("status", "Status", "All statuses", names(status_labels), status_labels, count_in(statutes$status, names(status_labels))),
  select_md("title", "U.S. Code title", "All titles", all_titles, paste("Title", all_titles),
            purrr::map_int(all_titles, \(n) sum(purrr::map_lgl(code_nums, \(x) n %in% x)))),
  "<label class=\"sf-toggle\"><input type=\"checkbox\" data-wiki-toggle> Current law only</label>",
  "<button type=\"button\" id=\"sf-reset\" class=\"link-button\">Clear filters</button>",
  "</div>",
  "<p id=\"sf-count\" class=\"sf-count\" aria-live=\"polite\"></p>",
  "<table class=\"table statute-table\">",
  paste0("<thead><tr>", sort_th("name", "Statute", "sf-name"), sort_th("year", "Year", "sf-year"),
         sort_th("topic", "Topic", "sf-topic"), sort_th("layer", "Layer", "sf-layer"),
         sort_th("status", "Status", "sf-status"), "<th class=\"sf-cite\">Citation</th></tr></thead>"),
  "<tbody>",
  rows,
  "</tbody></table>",
  "<p id=\"sf-empty\" class=\"sf-count\" hidden>No statutes match these filters.</p>",
  "<script>",
  readLines("assets/statute-table.js", warn = FALSE),
  "</script>",
  "```",
  "",
  "**About this list.** Laws marked *Core* are on the core reading path of a [study unit](../study/index.qmd); the rest are the laws that amended them, related laws, and further reading. *Year* is the year a law was enacted, which can differ from the year in its title: the Millennium Challenge Act of 2003 and the Elie Wiesel Genocide and Atrocities Prevention Act of 2018 were signed into law in January 2004 and January 2019. Laws marked with a dagger (†) have been repealed or superseded. The [layers](../study/index.qmd#the-authority-stack) place each law between the Constitution and a single code section; the [home page](../index.qmd#what-this-guide-covers) says what each topic covers. A law can have several topics: the first, its lead topic, sets its color, and the topic filter finds it under any of them.",
  ""
), "statutes/index.qmd")

# member pages: a stub per member that includes the shared lens body -----------

# member lenses are parked in parked/members (D-017); with none in data/members this is skipped
if (length(members)) dir.create("members", showWarnings = FALSE)
for (m in members) {
  write_if_changed(c(
    "---",
    paste0("title: \"", m$name, " (", m$district, ")\""),
    "subtitle: \"Member lens: committees, record, and district interests mapped onto the statutes.\"",
    "toc: true",
    "page-layout: full",
    "params:",
    paste0("  slug: ", m$slug),
    "---",
    "",
    "<!-- Generated by R/build_pages.R from data/members. -->",
    "",
    "{{< include _lens.qmd >}}"
  ), file.path("members", paste0(m$slug, ".qmd")))
}

# study units --------------------------------------------------------------------

dir.create("study/units", showWarnings = FALSE, recursive = TRUE)
prune("study/units", paste0(purrr::map_chr(units, "id"), ".qmd"))

# a reading on a unit's path: what the law does (its full summary), then the unit's
# study note on what to read in it and how it connects
reading_card <- function(id, core = TRUE, note = NULL) {
  s <- statutes[statutes$id == id, ]
  l <- links[links$id == id, ]
  text <- l$texts[[1]]$url[1]
  read <- c(
    if (!is.na(l$enact_link)) paste0("[", if (s$is_order) "the order" else "enacted text", "](", l$enact_link, ")",
                                     if (l$scanned) " (scan)"),
    if (!is.na(text)) paste0("[readable text](", text, ")"),
    if (!is.na(l$code_link)) paste0("[current code](", l$code_link, ")")
  )
  c(
    paste0("::: {.reading-card .topic-", s$topic, " data-statute=\"", id, "\"}"),
    paste0("[", s$short, "](../../statutes/", id, ".qmd) [", s$year, "]{.reading-year} ",
           "[", s$status_label, "]{.status .status-", s$status, "} [", s$layer_label, "]{.layer-badge}"),
    "",
    plain_wiki(s$summary, statutes),
    "",
    if (length(note)) c(paste0("[Study note.]{.reading-note-label} ", link_wiki(note, statutes, prefix = "../../statutes/")), ""),
    paste0("[Read it: ", paste(read, collapse = ", "), "]{.reading-links} ",
           if (core) paste0("<label class=\"read-check\"><input type=\"checkbox\" data-read=\"", id, "\"> I have read this</label>")),
    ":::",
    ""
  )
}

# a reading card for a court case
case_card <- function(id) {
  cs <- cases[cases$id == id, ]
  c(
    paste0("::: {.reading-card .case-card .topic-", cs$topic, "}"),
    paste0("[", cs$short, "](../../cases/", id, ".qmd) [", cs$citation, " (", cs$year, ")]{.reading-year} [Court case]{.layer-badge}"),
    "",
    paste0("*Question:* ", cs$question),
    "",
    paste0("*Held:* ", plain_wiki(first_sentence(cs$holding), statutes)),
    "",
    paste0("[Read it: [opinion](", cs$opinion_url, ")]{.reading-links} ",
           "<label class=\"read-check\"><input type=\"checkbox\" data-read=\"", id, "\"> I have read this</label>"),
    ":::",
    ""
  )
}

# open questions for oversight and legislation, with the main arguments on each side
issues_md <- function(u) {
  if (!length(u$issues)) return(character(0))
  c(
    "## Issues for Congress",
    "",
    "Questions that recur in oversight and legislation, with the main arguments on each side. There is no answer key; they are for discussion and briefing preparation.",
    "",
    unlist(purrr::imap(u$issues, \(i, n) c(
      paste0("### ", n, ". ", i$q),
      "",
      link_wiki(i$context, statutes, prefix = "../../statutes/"),
      "",
      paste0("- ", link_wiki(unlist(i$sides), statutes, prefix = "../../statutes/")),
      ""
    )))
  )
}

for (k in seq_along(units)) {
  u <- units[[k]]
  prev_u <- if (k > 1) units[[k - 1]]
  next_u <- if (k < length(units)) units[[k + 1]]
  nav <- c(
    "::: {.unit-nav}",
    paste(c(
      if (!is.null(prev_u)) paste0("[Previous: Unit ", prev_u$number, ". ", prev_u$title, "](", prev_u$id, ".qmd)"),
      "[All units](../index.qmd#the-units)",
      if (!is.null(next_u)) paste0("[Next: Unit ", next_u$number, ". ", next_u$title, "](", next_u$id, ".qmd)")
    ), collapse = " | "),
    ":::",
    ""
  )
  questions <- purrr::imap(u$questions, \(q, i) c(
    paste0("::: {.callout-tip collapse=\"true\" icon=\"false\"}"),
    paste0("## ", i, ". ", q$q),
    "",
    link_wiki(q$a, statutes, prefix = "../../statutes/"),
    ":::",
    ""
  )) |>
    unlist()

  write_if_changed(c(
    "---",
    paste0("title: \"Unit ", u$number, ": ", u$title, "\""),
    paste0("subtitle: \"", u$question, "\""),
    "toc: true",
    "---",
    "",
    "<!-- Generated by R/build_pages.R from data/study/units.yml. -->",
    "",
    nav,
    # a blank line between paragraphs in the YAML arrives as one newline; make it a markdown break
    gsub("\n+", "\n\n", link_wiki(u$overview, statutes, prefix = "../../statutes/")),
    "",
    "## What you should be able to do",
    "",
    paste0("- ", unlist(u$objectives)),
    "",
    "## Reading path",
    "",
    "Read these in order. Each card says what the law does and, in a study note, what to read in it and how it connects to the rest of the unit. Each links to the wiki page and to the official text. Ticking a box saves your progress in this browser only.",
    "",
    unlist(purrr::map(u$core, \(id) reading_card(id, note = u$notes[[id]]))),
    if (length(u$cases)) c("### Court cases", "", unlist(purrr::map(unlist(u$cases), case_card))),
    if (length(u$pages)) c(
      paste0("Also read: ", paste0("[", purrr::map_chr(u$pages, "label"), "](", purrr::map_chr(u$pages, "href"), ")", collapse = "; "), "."),
      ""
    ),
    "## How they connect",
    "",
    "Core and further readings with the relationships recorded between them. Select a statute to highlight its links and get a link to its page; select a line to see why the two laws connect.",
    "",
    "```{r}",
    "source(\"R/helpers.R\")",
    paste0("unit_ids <- c(\"", paste(c(u$core, u$further), collapse = "\", \""), "\")"),
    "mini_graph(unit_ids, load_statutes(), load_edges(), prefix = \"../../statutes/\")",
    "```",
    "",
    "```{r}",
    "#| results: asis",
    "cat(mini_graph_legend(unit_ids, load_statutes(), load_edges()))",
    "```",
    "",
    if (length(u$further)) c(
      "## Further reading",
      "",
      paste0("- ", statute_md(unlist(u$further), short_of, prefix = "../../statutes/"), ": ",
             plain_wiki(first_sentence(statutes$summary[match(unlist(u$further), statutes$id)]), statutes)),
      ""
    ),
    "## Key terms",
    "",
    "Each term links to a fuller explanation in the glossary.",
    "",
    unlist(purrr::map(u$terms, \(t) c(paste0("[", t$term, "](../glossary.qmd#", gloss_anchor(t$term), ")"),
                                      paste0(":   ", t$definition), ""))),
    issues_md(u),
    "## Check yourself",
    "",
    "Try to answer each question before opening it.",
    "",
    questions,
    nav
  ), file.path("study/units", paste0(u$id, ".qmd")))
}

# court case pages -----------------------------------------------------------------

case_md <- function(cs) {
  st <- cs$statutes[[1]]
  st_lines <- purrr::map_chr(st, \(x) paste0("- [", short_of[[x$id]], "](../statutes/", x$id, ".qmd){.subj}. ", x$effect))
  in_units <- purrr::keep(units, \(u) cs$id %in% unlist(u$cases))
  src <- purrr::map_chr(cs$sources[[1]], \(x) paste0("- [", x$label, "](", x$url, ")"))
  # no subtitle or categories: the bar under the title carries the citation, lead topic, and date
  front <- list(
    title = cs$name,
    year = cs$year,
    topic = cs$topic_name
  )
  c(
    "---",
    trimws(yaml::as.yaml(front)),
    "---",
    "",
    "<!-- Generated by R/build_pages.R from data/cases.yml. Edit the YAML, not this file. -->",
    "",
    paste0(":::: {.cite-bar .topic-", cs$topic, "}"),
    "::: {.cite-badges}",
    paste0("[", cs$topic_name, "]{.topic-badge .topic-", cs$topic, "} [Supreme Court]{.status .status-case} ",
           "[Decided ", long_date(cs$decided), "]{.cite} [", cs$vote, "]{.cite}"),
    ":::",
    "::: {.cite-law}",
    law_md("Opinion", cs$citation, cs$opinion_url, "Official opinion"),
    ":::",
    "::::",
    "",
    # question before the court first, then the answer (D-018)
    "::: {.case-brief}",
    paste0("**Question before the Court.** ", cs$question),
    "",
    paste0("**Holding.** ", link_wiki(cs$holding, statutes, prefix = "../statutes/")),
    ":::",
    "",
    "## Why it matters",
    "",
    link_wiki(cs$significance, statutes, prefix = "../statutes/"),
    "",
    if (!is.na(cs$response)) c("## How Congress responded", "", link_wiki(cs$response, statutes, prefix = "../statutes/"), ""),
    if (!is.na(cs$standing)) c("## Status", "", link_wiki(cs$standing, statutes, prefix = "../statutes/"), ""),
    "## Statutes at issue",
    "",
    st_lines,
    "",
    if (length(in_units)) c(paste0("Studied in ", paste0("[Unit ", purrr::map_int(in_units, "number"), ": ",
                                     purrr::map_chr(in_units, "title"), "](../study/units/", purrr::map_chr(in_units, "id"), ".qmd)",
                                     collapse = "; "), "."), ""),
    paste0("[See this case in the knowledge graph](../graph.html?focus=", cs$id, ")"),
    "",
    "## Sources",
    "",
    "The official opinion is linked at the top of the page.",
    "",
    if (!is.na(cs$wikipedia)) paste0("- Background reading (secondary): [Wikipedia, ", cs$name, "](", cs$wikipedia, ")"),
    src,
    ""
  )
}

dir.create("cases", showWarnings = FALSE)
prune("cases", c(paste0(cases$id, ".qmd"), "index.qmd"))
for (i in seq_len(nrow(cases))) {
  write_if_changed(case_md(cases[i, ]), file.path("cases", paste0(cases$id[i], ".qmd")))
}

write_if_changed(c(
  "---",
  "title: \"Court cases\"",
  "subtitle: \"Supreme Court decisions that define how the national security statutes work, linked to the statutes they decided.\"",
  "toc: false",
  "---",
  "",
  "<!-- Generated by R/build_pages.R from data/cases.yml. -->",
  "",
  "Each page gives the question before the Court, then the holding, why the case matters, how Congress responded, and the statutes at issue. Every case links to the official opinion: the bound *United States Reports* on GovInfo, or the Supreme Court's slip opinion for recent decisions.",
  "",
  "::: {.cases-table}",
  "",
  "| Case | Year | Question before the Court | Holding | Statutes at issue |",
  "|---|---|---|---|---|",
  paste0("| [", cases$short, "](", cases$id, ".qmd) | ", cases$year, " | ",
         cases$question, " | ",
         plain_wiki(first_sentence(cases$holding), statutes), " | ",
         purrr::map_chr(cases$statutes, \(st) paste0("[", short_of[purrr::map_chr(st, "id")], "](../statutes/",
                                                     purrr::map_chr(st, "id"), ".qmd)", collapse = ", ")), " |"),
  "",
  ":::",
  ""
), "cases/index.qmd")

# site-wide data for the status toggle and link marking ---------------------------

dir.create("_includes", showWarnings = FALSE)
wiki_map <- purrr::set_names(
  purrr::pmap(list(statutes$status, statutes$historic, statutes$short, statutes$topic),
              \(st, h, sh, d) list(s = st, h = h, n = sh, d = d)),
  statutes$id
)
# glossary terms for the popups: first definition of each term, popups allowed
gloss_terms <- gloss |>
  dplyr::filter(!duplicated(anchor), hover) |>
  dplyr::transmute(t = term, a = aliases, d = plain_wiki(definition, statutes), g = anchor)

write_if_changed(c(
  "<!-- Generated by R/build_pages.R. Statute status for the site-wide toggle. -->",
  "<script>",
  paste0("window.WIKI = ", jsonlite::toJSON(wiki_map, auto_unbox = TRUE), ";"),
  paste0("window.WIKI_TERMS = ", jsonlite::toJSON(gloss_terms, auto_unbox = TRUE), ";"),
  "</script>"
), "_includes/wiki-data.html")

# manifests ------------------------------------------------------------------------

statutes |>
  dplyr::transmute(
    id, title, year, enacted, topic = topic_label,
    other_topics = purrr::map_chr(topics, \(x) paste(topic_labels[x[-1]], collapse = "; ")),
    layer = layer_label, status = status_label,
    public_law, statutes_at_large = stat, federal_register = fr, us_code = usc,
    readable_text = purrr::map_chr(links$texts[match(id, links$id)], \(x) paste(x$url, collapse = "; ")),
    usc_titles = purrr::map_chr(usc_titles, \(x) paste(x, collapse = "; ")),
    wiki_page = paste0("statutes/", id, ".html")
  ) |>
  readr::write_csv("data/manifest_documents.csv", na = "")

readr::write_csv(sources, "data/manifest_sources.csv", na = "")

cases |>
  dplyr::transmute(id, name, citation, year, decided, vote, topic = topic_label,
                   statutes = purrr::map_chr(statutes, \(x) paste(purrr::map_chr(x, "id"), collapse = "; ")),
                   opinion = opinion_url, wiki_page = paste0("cases/", id, ".html")) |>
  readr::write_csv("data/manifest_cases.csv", na = "")

# every source the wiki draws on, in one file
refs     <- readr::read_csv("data/reference_sources.csv", col_types = "cccc")
research <- readr::read_csv("data/research_sources.csv", col_types = "cccc")
all_sources <- dplyr::bind_rows(
  sources |>
    dplyr::transmute(group = "Statute", context = short_of[statute_id], type = source_type, label, url),
  if (length(members)) purrr::map(members, member_sources) |>
    purrr::list_rbind() |>
    dplyr::transmute(group = "Member lens", context = paste0(member, ": ", item), type = kind, label, url),
  refs |> dplyr::transmute(group = "Reference", context = used_for, type = type, label = name, url),
  research |> dplyr::transmute(group = "Research for this edition", context = used_for, type = type, label = name, url),
  cases |> dplyr::transmute(group = "Court case", context = short, type = "Opinion (official)", label = citation, url = opinion_url),
  cases |> dplyr::filter(!is.na(wikipedia)) |>
    dplyr::transmute(group = "Court case", context = short, type = "Background (secondary)", label = paste("Wikipedia,", name), url = wikipedia),
  purrr::map(seq_len(nrow(cases)), \(i) purrr::map(cases$sources[[i]], \(x) tibble::tibble(
    group = "Court case", context = cases$short[i], type = "Listed source", label = x$label, url = x$url)) |>
      purrr::list_rbind()) |> purrr::list_rbind(),
  purrr::map(insts, \(x) tibble::tibble(group = "Who's who", context = x$short, type = "Listed source",
                                       label = x$source$label, url = x$source$url)) |> purrr::list_rbind()
) |>
  dplyr::mutate(official = is_official(url)) |>
  dplyr::distinct(group, context, label, url, .keep_all = TRUE)
readr::write_csv(all_sources, "data/all_sources.csv", na = "")

message(
  "Built ", sum(!statutes$is_order), " statute pages, ", sum(statutes$is_order), " executive order pages, ",
  nrow(cases), " case pages, ", length(insts), " who's who entries, ",
  if (length(members)) paste0(length(members), " member lenses, "),
  length(units), " study units, ", nrow(edges), " edges, ",
  nrow(all_sources), " source links (", sum(all_sources$official), " official)."
)
