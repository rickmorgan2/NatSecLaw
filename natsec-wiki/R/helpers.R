# Shared helpers for R/build_pages.R and the Quarto pages.
# All paths are relative to the project root.

# controlled vocabularies ------------------------------------------------------

# Topics are subjects, in the order of the study units that teach them (D-026). Each
# statute and case lists its topics, lead topic first; the lead sets its color and badge.
topic_labels <- c(
  "foundations"      = "Constitution and the Code",
  "organization"     = "Defense organization",
  "use-of-force"     = "Use of force",
  "purse"            = "The power of the purse",
  "emergencies"      = "Emergency powers and sanctions",
  "intelligence"     = "Intelligence and surveillance",
  "military-at-home" = "The military at home",
  "diplomacy-aid"    = "Diplomacy and foreign assistance",
  "arms-technology"  = "Arms transfers and nonproliferation",
  "economic-security" = "Economic security and technology",
  "civilian-harm"    = "Civilian harm and protection"
)

# short names for chips, filters, and badges; never with a comma
topic_short <- c(
  "foundations"      = "Constitution and Code",
  "organization"     = "Defense organization",
  "use-of-force"     = "Use of force",
  "purse"            = "Power of the purse",
  "emergencies"      = "Emergency powers",
  "intelligence"     = "Intelligence",
  "military-at-home" = "Military at home",
  "diplomacy-aid"    = "Diplomacy and aid",
  "arms-technology"  = "Arms transfers",
  "economic-security" = "Economic security",
  "civilian-harm"    = "Civilian harm"
)

# chosen with the data-viz palette validator to keep every pair as far apart as ten
# hues allow (the eleventh, for economic security, was added December 15, 2026 with a
# script that maximized its distance from the other ten), for normal and red-green color vision; every colored element also
# carries its topic in text. Match the $topics map in styles.scss.
topic_colors <- c(
  "foundations"      = "#44505f",
  "organization"     = "#b28324",
  "use-of-force"     = "#9c1f43",
  "purse"            = "#617209",
  "emergencies"      = "#328173",
  "intelligence"     = "#2c5dae",
  "military-at-home" = "#713408",
  "diplomacy-aid"    = "#6c4289",
  "arms-technology"  = "#6690bb",
  "economic-security" = "#ba5a48",
  "civilian-harm"    = "#c54864"
)

status_labels <- c(
  "in-force"       = "In force",
  "partly-expired" = "Partly expired",
  "lapsed"         = "Lapsed",
  "repealed"       = "Repealed",
  "superseded"     = "Superseded"
)

# statuses the site-wide toggle hides
historic_status <- c("repealed", "superseded")

# authority layers: where a law sits between the Constitution and a single code section
layer_labels <- c(
  constitution = "Constitution",
  framework    = "Framework statute",
  authorizing  = "Specific authorization",
  provision    = "Targeted provision",
  order        = "Executive order",
  code         = "Code title overview"
)

layer_desc <- c(
  constitution = "The grants and limits every statute below draws on: Congress's war, money, and military powers in Article I and the President's command and foreign affairs powers in Article II.",
  framework    = "Standing laws that create institutions or general procedures other laws and executive actions plug into, such as the National Security Act, the War Powers Resolution, IEEPA, and FISA.",
  authorizing  = "Laws aimed at a particular conflict, country, program, or problem. Most work through a framework statute: an AUMF through the War Powers Resolution, a sanctions act through IEEPA.",
  provision    = "Single sections that grant a narrow authority, impose a condition, or require a report, often enacted in a defense authorization. Small in text, often decisive in practice.",
  order        = "The President's written directions for using powers that the Constitution or a statute grants. They bind the executive branch, and a later President can change or revoke them without Congress. Only a few have pages: those that carry out a law here, or cover a subject that no statute does.",
  code         = "Not a layer of authority but the shelf where enacted law is filed by subject. Titles 10 and 32 are themselves enacted law; Titles 22 and 50 are compilations."
)

# vertical position in the graph's layered view; code titles sit at the bottom as the filing system
layer_level <- c(constitution = 0, framework = 1, authorizing = 2, provision = 3, order = 4, code = 5)

# eras for the timeline
era_breaks <- tibble::tribble(
  ~era,                                   ~from, ~to,
  "Founding and the early republic",       1787, 1860,
  "Civil War to the First World War",      1861, 1918,
  "Interwar years and the Second World War", 1919, 1945,
  "Building the national security state",  1946, 1963,
  "Vietnam, Watergate, and reassertion",   1964, 1980,
  "End of the Cold War",                   1981, 2000,
  "After September 11",                    2001, 2010,
  "Sanctions, cyber, and great powers",    2011, 2100
)

era_of <- function(year) {
  idx <- findInterval(year, era_breaks$from)
  era_breaks$era[pmax(idx, 1)]
}

# relation read from the "from" side and from the "to" side
relation_labels <- c(
  amends = "amends", repeals = "repeals", succeeds = "succeeds",
  relies_on = "relies on", constrains = "constrains",
  enacted_in = "enacted in", part_of = "part of", funded_by = "funded through",
  related = "related to",
  # court cases to the statutes they decided; built from data/cases.yml, not edges.csv
  ruled_on = "ruled on"
)

relation_inverse <- c(
  amends = "amended by", repeals = "repealed by", succeeds = "succeeded by",
  relies_on = "relied on by", constrains = "constrained by",
  enacted_in = "vehicle for", part_of = "includes", funded_by = "funds",
  related = "related to", ruled_on = "decided in"
)

# one bright color for each relationship, so thin lines are easy to tell apart. Check any change
# with the data-viz palette validator (--pairs all); these eight hues pass, and court rulings
# and loose links take the two neutrals
relation_colors <- c(
  amends = "#3363f2", repeals = "#db3240", succeeds = "#cf811a",
  relies_on = "#208042", constrains = "#e850c4",
  enacted_in = "#7512b7", part_of = "#0191b2", funded_by = "#834400",
  related = "#a3abb5", ruled_on = "#1b2a41"
)

# the legend entries for these relationships: an arrow drawn as the graph draws it, then its name
relation_key <- function(rels) {
  arrow <- purrr::map_chr(rels, \(r) paste0(
    "<svg class=\"rel-arrow\" viewBox=\"0 0 54 18\" aria-hidden=\"true\">",
    if (r == "related") paste0("<path d=\"M1 9H53\" stroke=\"", relation_colors[[r]], "\" stroke-width=\"4\" stroke-dasharray=\"9 6\"/>")
    else paste0("<path d=\"M1 9H38\" stroke=\"", relation_colors[[r]], "\" stroke-width=\"4\"/>",
                "<path d=\"M34 1L53 9L34 17Z\" fill=\"", relation_colors[[r]], "\"/>"),
    "</svg>"))
  paste0("<span class=\"legend-item\">", arrow, relation_labels[rels], "</span>", collapse = " ")
}

# relations that express dependence of one law on another, used for "builds on"
dependency_relations <- c("relies_on", "amends", "enacted_in", "succeeds", "part_of", "funded_by")

# relations allowed in data/edges.csv (court case links come from data/cases.yml)
edge_relations <- setdiff(names(relation_labels), "ruled_on")

# date of the last full review; a statute without its own `checked` date was checked then
wiki_reviewed <- "2026-12-15"

# "2026-11-10" as "November 10, 2026"
long_date <- function(x) {
  d <- as.Date(x)
  dplyr::if_else(is.na(d), NA_character_,
                 paste0(month.name[as.integer(format(d, "%m"))], " ", as.integer(format(d, "%d")), ", ", format(d, "%Y")))
}

# field helpers ----------------------------------------------------------------

# pull an optional scalar field from a list of records
chr_field <- function(recs, field) {
  purrr::map_chr(recs, \(x) if (is.null(x[[field]])) NA_character_ else as.character(x[[field]]))
}

# pull an optional list field (character vector or list of records)
list_field <- function(recs, field) {
  purrr::map(recs, \(x) if (is.null(x[[field]])) list() else x[[field]])
}

# U.S. Code title numbers for one statute, e.g. "22 U.S.C. 2378d; 10 U.S.C. 362" gives 10, 22
code_titles <- function(cite, extra) {
  parsed <- stringr::str_match_all(dplyr::coalesce(cite, ""), "(\\d+) U\\.S\\.C\\.")[[1]][, 2]
  sort(unique(as.integer(c(parsed, unlist(extra)))))
}

# category label for a code title
title_label <- function(n) if (length(n)) paste("U.S. Code Title", n) else character(0)

# opening of a text for cards and tooltips: whole sentences, at least `min_chars`
# long. A period ends a sentence only when a capital letter follows and the word
# before it is not an abbreviation such as "U.S.", "U.N.", or "Pub. L."
first_sentence <- function(x, min_chars = 90) {
  abbrev <- "^(?:[A-Z](?:\\.[A-Z])*|Pub|Sec|Secs|Stat|No|Nos|Gen|St|Mr|Ms|Dr|Jr|Sr|Inc|Co|v|vs|Rep|Sen|Div|Ch|Res)$"
  purrr::map_chr(x, \(s) {
    if (is.na(s)) return(NA_character_)
    s <- gsub("\\s+", " ", trimws(s))
    ends <- gregexpr("[.!?](?= [A-Z\"'])", s, perl = TRUE)[[1]]
    for (e in ends[ends > 0]) {
      word <- sub(".*[ (]", "", substr(s, 1, e - 1))
      if (!grepl(abbrev, word, perl = TRUE) && e >= min_chars) return(substr(s, 1, e))
    }
    s
  })
}

# display names for every id a [[wiki link]] can point to: statutes, then court cases
wiki_labels <- function(statutes) {
  cases <- load_cases()
  c(stats::setNames(statutes$short, statutes$id), stats::setNames(cases$short, cases$id))
}

# "a", "a and b", "a, b, and c"
and_join <- function(x) if (length(x) <= 2) paste(x, collapse = " and ") else
  paste0(paste(x[-length(x)], collapse = ", "), ", and ", x[length(x)])

# strip [[wiki links]] down to their display text
plain_wiki <- function(text, statutes) {
  lookup <- wiki_labels(statutes)
  stringr::str_replace_all(text, wiki_pattern, \(m) {
    parts <- stringr::str_match(m, wiki_pattern)
    dplyr::coalesce(parts[, 3], unname(lookup[parts[, 2]]))
  })
}

# loaders ----------------------------------------------------------------------

# read every YAML file in data/statutes into one tibble
load_statutes <- function(dir = "data/statutes") {
  recs <- list.files(dir, pattern = "\\.ya?ml$", full.names = TRUE) |>
    purrr::map(yaml::read_yaml) |>
    purrr::list_flatten()

  tibble::tibble(
    id           = chr_field(recs, "id"),
    title        = chr_field(recs, "title"),
    short        = chr_field(recs, "short"),
    year         = as.integer(chr_field(recs, "year")),
    enacted      = chr_field(recs, "enacted"),
    # every topic, lead first
    topics       = purrr::map(list_field(recs, "topics"), as.character),
    layer        = chr_field(recs, "layer"),
    public_law   = chr_field(recs, "public_law"),
    stat         = chr_field(recs, "stat"),
    # an executive order's Federal Register cite
    fr           = chr_field(recs, "fr"),
    usc          = chr_field(recs, "usc"),
    usc_path     = chr_field(recs, "usc_path"),
    # set only on pages that describe a whole U.S. Code title
    code_title   = as.integer(chr_field(recs, "code_title")),
    status       = chr_field(recs, "status"),
    status_note  = chr_field(recs, "status_note"),
    summary      = chr_field(recs, "summary"),
    significance = chr_field(recs, "significance"),
    provisions   = purrr::map(list_field(recs, "provisions"), as.character),
    tags         = purrr::map(list_field(recs, "tags"), as.character),
    sources      = list_field(recs, "sources"),
    # programs: account, appropriations act, administering agency, committees
    funding      = list_field(recs, "funding"),
    # the President's statement on signing the law: text and url
    signing      = list_field(recs, "signing"),
    checked      = dplyr::coalesce(chr_field(recs, "checked"), wiki_reviewed),
    # U.S. Code titles: parsed from the usc cite, plus any listed under usc_titles
    usc_titles   = purrr::map2(usc, list_field(recs, "usc_titles"), code_titles)
  ) |>
    dplyr::mutate(
      topic        = purrr::map_chr(topics, \(x) if (length(x)) x[[1]] else NA_character_),
      topic_label  = unname(topic_labels[topic]),
      topic_name   = unname(topic_short[topic]),
      status_label = unname(status_labels[status]),
      layer_label  = unname(layer_labels[layer]),
      historic     = status %in% historic_status,
      is_order     = layer %in% "order",
      era          = era_of(year)
    ) |>
    dplyr::arrange(year, title)
}

load_edges <- function(path = "data/edges.csv") {
  readr::read_csv(path, col_types = "cccc")
}

# every member lens, named by slug
load_members <- function(dir = "data/members") {
  files <- list.files(dir, pattern = "\\.ya?ml$", full.names = TRUE)
  members <- purrr::map(files, yaml::read_yaml)
  stats::setNames(members, purrr::map_chr(members, "slug"))
}

# study units in curriculum order
load_units <- function(path = "data/study/units.yml") {
  units <- yaml::read_yaml(path)
  units[order(purrr::map_int(units, "number"))]
}

# what each topic covers (home page), in the order of topic_labels
load_topics <- function(path = "data/topics.yml") {
  recs <- yaml::read_yaml(path)
  recs[order(match(purrr::map_chr(recs, "id"), names(topic_labels)))]
}

# does each row's topic list include topic k (lead or other)?
has_topic <- function(topics, k) purrr::map_lgl(topics, \(x) k %in% x)

# a term's id on the glossary page
gloss_anchor <- function(term) {
  paste0("g-", stringr::str_remove_all(stringr::str_replace_all(tolower(term), "[^a-z0-9]+", "-"), "^-|-$"))
}

# every glossary term: unit key terms, then the extra terms in data/glossary.yml.
# `definition` is the short form the popups show; `more` is the fuller explanation on the
# glossary page and flashcards. href is relative to the site root
load_glossary <- function(units = load_units(), path = "data/glossary.yml") {
  row <- \(t, source, href, unit = NA_character_) tibble::tibble(
    term = t$term, definition = t$definition, more = t$more %||% NA_character_,
    aliases = list(as.character(unlist(t$aliases))),
    hover = !isFALSE(t$hover), source = source, href = href, unit = unit
  )
  from_units <- purrr::map(units, \(u) purrr::map(u$terms, \(t)
    row(t, paste0("Unit ", u$number, ": ", u$title), paste0("study/units/", u$id, ".qmd"), u$id)))
  extra <- if (file.exists(path)) purrr::map(yaml::read_yaml(path), \(t) row(t, t$source, t$href)) else list()
  dplyr::bind_rows(purrr::list_flatten(from_units), extra) |>
    dplyr::mutate(anchor = gloss_anchor(term))
}

# one row per term, in alphabetical order: a term two units list keeps its first definition
# and both sources
merge_glossary <- function(g) {
  g |>
    dplyr::summarise(
      term = dplyr::first(term), definition = dplyr::first(definition),
      more = dplyr::first(more[!is.na(more)], default = NA_character_),
      sources = list(source), hrefs = list(href), units = list(unit[!is.na(unit)]),
      .by = anchor
    ) |>
    dplyr::arrange(tolower(term))
}

# court cases, one row each; `statutes` holds the statutes each case decided
load_cases <- function(path = "data/cases.yml") {
  recs <- if (file.exists(path)) yaml::read_yaml(path) else list()
  tibble::tibble(
    id           = chr_field(recs, "id"),
    name         = chr_field(recs, "name"),
    short        = chr_field(recs, "short"),
    citation     = chr_field(recs, "citation"),
    year         = as.integer(chr_field(recs, "year")),
    decided      = chr_field(recs, "decided"),
    vote         = chr_field(recs, "vote"),
    topics       = purrr::map(list_field(recs, "topics"), as.character),
    question     = chr_field(recs, "question"),
    holding      = chr_field(recs, "holding"),
    significance = chr_field(recs, "significance"),
    response     = chr_field(recs, "response"),
    standing     = chr_field(recs, "standing"),
    opinion      = chr_field(recs, "opinion"),
    wikipedia    = chr_field(recs, "wikipedia"),
    statutes     = list_field(recs, "statutes"),
    sources      = list_field(recs, "sources"),
    tags         = purrr::map(list_field(recs, "tags"), as.character)
  ) |>
    dplyr::mutate(
      topic        = purrr::map_chr(topics, \(x) if (length(x)) x[[1]] else NA_character_),
      topic_label  = unname(topic_labels[topic]),
      topic_name   = unname(topic_short[topic]),
      era          = era_of(year),
      # official text: the bound U.S. Reports on GovInfo, else the listed slip opinion
      opinion_url  = dplyr::coalesce(usreports_url(citation), opinion)
    ) |>
    dplyr::arrange(year, name)
}

# later laws that changed a statute (data/changes.yml) ------------------------------

# an action read from the changed law's side, and from the changing law's side
change_actions <- c(
  enacted = "Enacted", amended = "Amended", extended = "Extended", codified = "Codified",
  restated = "Restated", repealed = "Repealed", superseded = "Superseded", clarified = "Clarified"
)

# how a defense authorization provision got into the act; defined on ndaa.qmd#routes
route_labels <- c(house = "House bill", senate = "Senate bill", both = "Both bills", final = "Final agreement")

# the annual defense authorization acts that changes.yml cites, one row per fiscal year
load_ndaa_acts <- function(path = "data/ndaa_acts.yml") {
  recs <- yaml::read_yaml(path)
  tibble::tibble(
    fy              = purrr::map_int(recs, "fy"),
    title           = chr_field(recs, "title"),
    bill            = chr_field(recs, "bill"),
    public_law      = chr_field(recs, "public_law"),
    stat            = chr_field(recs, "stat"),
    enacted         = chr_field(recs, "enacted"),
    statement_label = purrr::map_chr(recs, \(x) x$statement$label %||% NA_character_),
    statement_url   = purrr::map_chr(recs, \(x) x$statement$url %||% NA_character_),
    note            = chr_field(recs, "note"),
    highlights      = chr_field(recs, "highlights")
  ) |>
    dplyr::mutate(act_url = dplyr::coalesce(plaw_url(public_law), stat_url(stat))) |>
    dplyr::arrange(fy)
}

# NDAA signing-statement objections (D-032): labels for what happened next, in the order shown
objection_status <- c(
  "not-done"       = "Not carried out",
  "likely-overdue" = "Likely overdue",
  "untested"       = "Not tested so far",
  "under-way"      = "Under way",
  "followed"       = "Followed so far"
)
objection_meaning <- c(
  "not-done"       = "An official source says the section was not followed.",
  "likely-overdue" = "The deadline has passed, and a bill in Congress would hold back money until the section is carried out.",
  "untested"       = "The section limits an action that, on the public record, has not been taken.",
  "under-way"      = "The government is carrying out the section, and parts of it are not due yet.",
  "followed"       = "We found no public report that the section was broken."
)

load_objections <- function(path = "data/objections.yml") yaml::read_yaml(path)

# one row per change, dated by the NDAA's enactment or else the changing law's. The changing
# law is an entry here (`by`) or, if it has no page, is named in the record (`law`)
load_changes <- function(path = "data/changes.yml", statutes = load_statutes(), acts = load_ndaa_acts()) {
  recs <- yaml::read_yaml(path)
  tibble::tibble(
    statute    = chr_field(recs, "statute"),
    by         = chr_field(recs, "by"),
    law        = chr_field(recs, "law"),
    law_no     = chr_field(recs, "public_law"),
    fy         = suppressWarnings(as.integer(chr_field(recs, "fy"))),
    section    = chr_field(recs, "section"),
    stat       = chr_field(recs, "stat"),
    action     = chr_field(recs, "action"),
    what       = chr_field(recs, "what"),
    route      = chr_field(recs, "route"),
    route_note = chr_field(recs, "route_note"),
    signing     = chr_field(recs, "signing"),
    signing_url = chr_field(recs, "signing_url"),
    date       = chr_field(recs, "date")
  ) |>
    dplyr::left_join(dplyr::select(acts, fy, act_enacted = enacted, act_law = public_law, statement_url),
                     by = "fy", na_matches = "never") |>
    dplyr::left_join(dplyr::select(statutes, by = id, by_enacted = enacted, by_year = year, by_short = short,
                                   by_layer = layer, by_law = public_law), by = "by", na_matches = "never") |>
    dplyr::mutate(
      date      = dplyr::coalesce(date, act_enacted, by_enacted),
      year      = dplyr::coalesce(as.integer(substr(date, 1, 4)), by_year),
      stat_link = stat_url(stat),
      # the same page as readable text, for changes made since 1995
      text_link = dplyr::if_else(is.na(stat), NA_character_, plaw_text_url(dplyr::coalesce(act_law, by_law, law_no), stat))
    ) |>
    dplyr::arrange(year, date, fy)
}

# agencies, offices, committees, and courts for the Who's who page
load_institutions <- function(path = "data/institutions.yml") {
  if (!file.exists(path)) return(list())
  yaml::read_yaml(path)
}

# links to official sources ------------------------------------------------------

# GovInfo public law link; the link service covers the 104th Congress onward
plaw_url <- function(public_law) {
  parts <- stringr::str_split_fixed(dplyr::coalesce(public_law, ""), "-", 2)
  congress <- suppressWarnings(as.integer(parts[, 1]))
  dplyr::if_else(
    !is.na(congress) & congress >= 104,
    paste0("https://www.govinfo.gov/link/plaw/", congress, "/public/", parts[, 2]),
    NA_character_
  )
}

# Statutes at Large pages the GovInfo link service cannot open: volumes it has not posted
# yet, and pages inside the Goldwater-Nichols Act. Each row is a PDF that holds the pages;
# `first` is the Stat page on its first page
stat_pdfs <- tibble::tribble(
  ~volume, ~first, ~last, ~pdf,
  100L,  992L, 1077L, "STATUTE-100/pdf/STATUTE-100-Pg992.pdf",
  139L,   71L,  401L, "PLAW-119publ21/pdf/PLAW-119publ21.pdf",
  139L,  717L, 1976L, "PLAW-119publ60/pdf/PLAW-119publ60.pdf",
  140L,  173L,  739L, "PLAW-119publ75/pdf/PLAW-119publ75.pdf",
  140L,  987L, 1010L, "PLAW-119publ103/pdf/PLAW-119publ103.pdf",
  140L, 1025L, 1049L, "PLAW-119publ111/pdf/PLAW-119publ111.pdf"
)

# GovInfo's web-page text of a public law, 104th Congress onward. The text marks each
# Statutes at Large page ("[[Page 139 STAT. 1920]]"), so given a page the link scrolls to it
plaw_text_url <- function(public_law, stat = NA_character_) {
  parts <- stringr::str_split_fixed(dplyr::coalesce(public_law, ""), "-", 2)
  congress <- suppressWarnings(as.integer(parts[, 1]))
  page <- stringr::str_match(dplyr::coalesce(stat, ""), "^(\\d+) Stat\\. ([0-9A-Z-]+)")
  name <- paste0("PLAW-", parts[, 1], "publ", parts[, 2])
  jump <- dplyr::if_else(is.na(page[, 1]), "",
                         paste0("#:~:text=Page%20", page[, 2], "%20STAT.%20", gsub("-", "%2D", page[, 3])))
  dplyr::if_else(!is.na(congress) & congress >= 104,
                 paste0("https://www.govinfo.gov/content/pkg/", name, "/html/", name, ".htm", jump), NA_character_)
}

# GovInfo Federal Register link, from a cite like "46 Fed. Reg. 59941"
fr_url <- function(fr) {
  m <- stringr::str_match(dplyr::coalesce(fr, ""), "^(\\d+) Fed\\. Reg\\. ([0-9,]+)")
  dplyr::if_else(is.na(m[, 1]), NA_character_,
                 paste0("https://www.govinfo.gov/link/fr/", m[, 2], "/", gsub(",", "", m[, 3])))
}

# readable text for laws whose official copy is a scan: one row per link (id, label, url),
# or, for a law inside a big act, the Stat page where it begins (page)
load_text_links <- function(path = "data/text_links.csv") readr::read_csv(path, col_types = "cccc")

# one law's readable text: the sources listed for it, or else GovInfo's web page
readable_text <- function(id, public_law, stat, text_links) {
  rows <- text_links[text_links$id == id, ]
  listed <- rows[!is.na(rows$url), c("label", "url")]
  if (nrow(listed)) return(listed)
  url <- plaw_text_url(public_law, dplyr::coalesce(rows$page[1], stat))
  if (is.na(url)) return(tibble::tibble(label = character(0), url = character(0)))
  tibble::tibble(label = "GovInfo web page", url = url)
}

# GovInfo Statutes at Large link. GovInfo holds every volume from 1789; the link
# service needs a numeric volume and the law's first page, so cites like
# "70A Stat. 1" or "112 Stat. 2681-761" fall back to the volume's page.
stat_url <- function(stat) {
  m <- stringr::str_match(dplyr::coalesce(stat, ""), "^(\\d+A?) Stat\\. ([0-9A-Z-]+)")
  vol <- m[, 2]
  page <- m[, 3]
  n_page <- suppressWarnings(as.integer(page))
  pdf <- purrr::map2_int(suppressWarnings(as.integer(vol)), n_page, \(v, p) {
    which(stat_pdfs$volume == v & stat_pdfs$first <= p & stat_pdfs$last >= p)[1]
  })
  dplyr::case_when(
    is.na(vol) ~ NA_character_,
    !is.na(pdf) ~ paste0("https://www.govinfo.gov/content/pkg/", stat_pdfs$pdf[pdf], "#page=", n_page - stat_pdfs$first[pdf] + 1L),
    grepl("^\\d+$", vol) & grepl("^\\d+$", page) ~ paste0("https://www.govinfo.gov/link/statute/", vol, "/", page),
    .default = paste0("https://www.govinfo.gov/app/details/STATUTE-", vol)
  )
}

# title and section for the codified text: usc_path when given, else the first plain cite
usc_target <- function(usc, usc_path) {
  parsed <- stringr::str_match(dplyr::coalesce(usc, ""), "^(\\d+) U\\.S\\.C\\. (\\d+[a-z0-9-]*)")
  from_cite <- dplyr::if_else(is.na(parsed[, 1]), NA_character_, paste0(parsed[, 2], "/", parsed[, 3]))
  dplyr::coalesce(usc_path, from_cite)
}

# GovInfo U.S. Code link (GPO's official edition); a bare title goes to the title's contents
usc_url <- function(target) {
  dplyr::case_when(
    is.na(target) ~ NA_character_,
    # a full link, for sections the link service cannot reach, such as 18 U.S.C. App. 3
    grepl("^https://", target) ~ target,
    grepl("^\\d+$", target) ~ paste0("https://www.govinfo.gov/app/collection/uscode/2024/title", target),
    .default = paste0("https://www.govinfo.gov/link/uscode/", target, "?link-type=html")
  )
}

# Congress.gov page for a bill or resolution, e.g. bill_url(117, "hr", 7625)
bill_url <- function(congress, type, number) {
  suffix <- dplyr::case_when(
    congress %% 100 %in% 11:13 ~ "th",
    congress %% 10 == 1 ~ "st",
    congress %% 10 == 2 ~ "nd",
    congress %% 10 == 3 ~ "rd",
    .default = "th"
  )
  kind <- c(
    hr = "house-bill", s = "senate-bill", hres = "house-resolution", sres = "senate-resolution",
    hjres = "house-joint-resolution", sjres = "senate-joint-resolution",
    hconres = "house-concurrent-resolution", sconres = "senate-concurrent-resolution"
  )
  paste0("https://www.congress.gov/bill/", congress, suffix, "-congress/", kind[[tolower(type)]], "/", number)
}

bill_label <- function(type, number) {
  prefix <- c(hr = "H.R.", s = "S.", hres = "H.Res.", sres = "S.Res.", hjres = "H.J.Res.",
              sjres = "S.J.Res.", hconres = "H.Con.Res.", sconres = "S.Con.Res.")
  paste(prefix[[tolower(type)]], number)
}

# GovInfo PDF of a decision in the bound United States Reports, from a cite like "343 U.S. 579"
usreports_url <- function(citation) {
  m <- stringr::str_match(dplyr::coalesce(citation, ""), "^(\\d+) U\\.S\\. (\\d+)$")
  dplyr::if_else(is.na(m[, 1]), NA_character_,
                 paste0("https://www.govinfo.gov/content/pkg/USREPORTS-", m[, 2], "/pdf/USREPORTS-", m[, 2], "-", m[, 3], ".pdf"))
}

# a URL is official when it is served by a federal government domain
is_official <- function(url) {
  host <- stringr::str_match(url, "^https?://([^/]+)")[, 2]
  !is.na(host) & grepl("\\.(gov|mil)$", host)
}

# links for one statute row: enacted text first, then the current code, and the readable
# text (`texts`, a label and URL per row)
official_links <- function(statutes, text_links = load_text_links(), usc_links = load_usc_links()) {
  statutes |>
    dplyr::mutate(
      plaw_link  = plaw_url(public_law),
      stat_link  = stat_url(stat),
      fr_link    = fr_url(fr),
      enact_link = dplyr::coalesce(plaw_link, stat_link, fr_link),
      enact_label = dplyr::case_when(
        !is.na(plaw_link) ~ paste("Pub. L.", public_law),
        !is.na(stat_link) ~ stat,
        !is.na(fr_link) ~ fr,
        .default = NA_character_
      ),
      # page images: the Statutes at Large before 1995, and the Federal Register before 1994
      scanned = is.na(plaw_link) &
        (!is.na(stat_link) | dplyr::coalesce(as.integer(stringr::str_extract(fr, "^\\d+")), 99L) < 59L),
      texts = purrr::pmap(list(id, public_law, stat), \(i, law, pg) readable_text(i, law, pg, text_links)),
      code_target = dplyr::if_else(grepl("^formerly", dplyr::coalesce(usc, "")), NA_character_, usc_target(usc, usc_path)),
      # each part of the cite has its own link in data/usc_links.csv: a section, or the page
      # with the whole chapter or subchapter for a range. Without one, link the first section
      code_texts  = purrr::pmap(list(id, usc, usc_url(code_target)), \(i, cite, fallback) code_texts(i, cite, fallback, usc_links)),
      code_link   = purrr::map_chr(code_texts, \(x) if (nrow(x)) x$url[1] else NA_character_),
      code_label  = dplyr::if_else(is.na(code_link), NA_character_,
                                   dplyr::coalesce(usc, paste0("Title ", code_target, ", U.S. Code")))
    )
}

# where each part of a U.S. Code cite links, written by R/usc_links.R
load_usc_links <- function(path = "data/usc_links.csv") readr::read_csv(path, col_types = "cccc")

# one statute's Code links, a label and URL per row. The label of a later part gets its
# title back: "1602-1611" in "28 U.S.C. 1330, 1602-1611" becomes "28 U.S.C. 1602-1611"
code_texts <- function(id, cite, fallback, usc_links) {
  rows <- usc_links[usc_links$id == id, ]
  if (!nrow(rows) || all(is.na(rows$url))) {
    if (is.na(fallback)) return(tibble::tibble(label = character(0), url = character(0)))
    return(tibble::tibble(label = dplyr::coalesce(cite, "U.S. Code"), url = fallback))
  }
  title <- stringr::str_extract(rows$part, "^\\d+ U\\.S\\.C\\. ")
  title <- title[cummax(seq_along(title) * !is.na(title))]
  rows |>
    dplyr::mutate(label = dplyr::if_else(grepl("U\\.S\\.C\\.", part), part, paste0(title, part))) |>
    dplyr::filter(!is.na(url)) |>
    dplyr::select(label, url)
}

# the cite as shown in the bar under the title, each part linked to its own page
code_cite_md <- function(id, cite, fallback, tip, usc_links) {
  rows <- usc_links[usc_links$id == id, ]
  # GovInfo's edition runs a year or more behind, so a recent law links the House's own Code
  tip_for <- \(url) if (grepl("uscode.house.gov", url, fixed = TRUE)) "Current U.S. Code, Office of the Law Revision Counsel (official)" else tip
  link <- \(text, url) if (is.na(url)) paste0("[", text, "]{.cite}") else paste0("[", text, "](", url, " \"", tip_for(url), "\"){.cite .cite-link}")
  if (!nrow(rows) || all(is.na(rows$url))) return(link(cite, fallback))
  seps <- c(regmatches(cite, gregexpr("[;,]", cite))[[1]], "")
  paste0(purrr::map2_chr(rows$part, rows$url, link), seps[seq_len(nrow(rows))], collapse = " ")
}

# one row per source link: official links derived from citations, then the listed extras
build_sources <- function(statutes) {
  links <- official_links(statutes)

  primary_long <- dplyr::bind_rows(
    links |> dplyr::transmute(statute_id = id, label = enact_label, url = enact_link,
                              source_type = dplyr::if_else(is_order, "Order as issued (GovInfo, official)",
                                                           "Enacted text (GovInfo, official)")),
    purrr::map2(links$id, links$code_texts, \(i, x) dplyr::mutate(x, statute_id = i, source_type = dplyr::if_else(
      grepl("uscode.house.gov", url, fixed = TRUE), "Current U.S. Code (House Law Revision Counsel, official)", "Current U.S. Code (GovInfo, official)"))) |>
      purrr::list_rbind(),
    purrr::map2(links$id, links$texts, \(i, x) dplyr::mutate(x, statute_id = i, source_type = "Readable text")) |>
      purrr::list_rbind()
  ) |>
    dplyr::filter(!is.na(url))

  # sources listed by hand in the YAML
  extra <- purrr::map2(statutes$id, statutes$sources, \(id, src) {
    tibble::tibble(
      statute_id  = id,
      source_type = "Listed source",
      label       = purrr::map_chr(src, "label"),
      url         = purrr::map_chr(src, "url")
    )
  }) |>
    purrr::list_rbind()

  dplyr::bind_rows(primary_long, extra) |>
    dplyr::mutate(
      official = is_official(url),
      source_type = dplyr::if_else(source_type == "Listed source",
                                   dplyr::if_else(official, "Official government source", "Secondary or status source"),
                                   source_type)
    ) |>
    dplyr::arrange(statute_id, dplyr::desc(official), source_type)
}

# every source a member lens cites, one row per link
member_sources <- function(m) {
  item_rows <- function(items, kind) {
    purrr::map(items, \(x) {
      rows <- tibble::tibble(member = m$name, kind = kind, item = x$title %||% x$name,
                             label = x$source$label, url = x$source$url)
      if (!is.null(x$bill)) {
        rows <- dplyr::bind_rows(rows, tibble::tibble(
          member = m$name, kind = kind, item = x$title %||% x$name,
          label = paste0("Congress.gov, ", bill_label(x$bill$type, x$bill$number), " (", x$bill$congress, "th Congress)"),
          url = bill_url(x$bill$congress, x$bill$type, x$bill$number)
        ))
      }
      rows
    }) |>
      purrr::list_rbind()
  }
  dplyr::bind_rows(
    purrr::map(m$profile_sources, \(s) tibble::tibble(member = m$name, kind = "Profile", item = "Profile",
                                                      label = s$label, url = s$url)) |> purrr::list_rbind(),
    item_rows(m$committees, "Committee"),
    item_rows(m$initiatives, "Record"),
    item_rows(m$equities, "District interest")
  ) |>
    dplyr::mutate(official = is_official(url))
}

# wiki links -------------------------------------------------------------------

# turn [[id]] or [[id|display text]] into markdown links to statute pages
wiki_pattern <- "\\[\\[([a-z0-9-]+)(?:\\|([^\\]]+))?\\]\\]"

# `prefix` is the path from the current page to the statutes folder; court cases
# sit beside it in cases/
link_wiki <- function(text, statutes, prefix = "") {
  lookup <- wiki_labels(statutes)
  case_prefix <- if (prefix == "") "../cases/" else sub("statutes/$", "cases/", prefix)
  stringr::str_replace_all(text, wiki_pattern, \(m) {
    parts <- stringr::str_match(m, wiki_pattern)
    label <- dplyr::coalesce(parts[, 3], unname(lookup[parts[, 2]]))
    dir <- dplyr::if_else(parts[, 2] %in% statutes$id, prefix, case_prefix)
    paste0("[", label, "](", dir, parts[, 2], ".qmd)")
  })
}

# ids referenced by wiki links anywhere in a character vector
wiki_ids <- function(text) {
  stringr::str_match_all(stats::na.omit(text), wiki_pattern) |>
    purrr::map(\(m) m[, 2]) |>
    unlist() |>
    unique()
}

# markdown link to a statute page from a page at `prefix` depth, marked so the
# site-wide toggle can hide the row or item it heads
statute_md <- function(id, short_of, prefix = "statutes/", subject = TRUE) {
  cls <- if (subject) "{.subj}" else ""
  paste0("[", short_of[id], "](", prefix, id, ".qmd)", cls)
}

# graphs -----------------------------------------------------------------------

# the popup shown on hovering over a node or line, above the panels beside the graph. It
# ignores the pointer, so it never gets in the way of a click
graph_tip_style <- paste0(
  "position: fixed; visibility: hidden; z-index: 1080; pointer-events: none; width: max-content; max-width: 21rem; ",
  "padding: 0.4rem 0.6rem; font-family: 'Segoe UI', 'Helvetica Neue', Arial, sans-serif; font-size: 0.85rem; line-height: 1.35; ",
  "color: #1b2a41; background: #ffffff; border: 1px solid #cdd2d9; border-radius: 4px; box-shadow: 0 2px 10px rgba(27, 42, 65, 0.2)"
)

# a small network of a set of statutes and the edges among them, for unit and lens pages
# HTML legend for a mini_graph: only the lead topics, statuses and relationships
# that actually appear among these ids. Print it from a results: asis chunk.
mini_graph_legend <- function(ids, statutes, edges) {
  s <- statutes[statutes$id %in% ids, ]
  rel <- unique(edges$relation[edges$from %in% ids & edges$to %in% ids])
  rel <- names(relation_labels)[names(relation_labels) %in% rel]
  tops <- names(topic_labels)[names(topic_labels) %in% s$topic]
  item <- function(inner, label) {
    paste0("<span class=\"legend-item\">", inner, label, "</span>")
  }
  rows <- c(
    paste0("<div><strong>Lead topic (color)</strong>",
           paste0(item(paste0("<span class=\"swatch\" style=\"background:", topic_colors[tops], "\"></span>"),
                       topic_short[tops]), collapse = " "),
           "</div>"),
    paste0("<div><strong>Status (shape)</strong>",
           if (any(!s$historic)) item("<span class=\"shape shape-dot\"></span>", "In force or partly lapsed"),
           if (any(s$historic)) item("<span class=\"shape shape-triangle\"></span>", "Repealed or superseded"),
           "</div>"),
    if (length(rel)) paste0(
      "<div><strong>Relationship (arrow)</strong>", relation_key(rel), "</div>")
  )
  paste0("<div class=\"graph-legend mini-legend\">\n", paste(rows, collapse = "\n"),
         "\n<p class=\"legend-note\">Read an arrow as a sentence: the law at the tail amends, relies on ",
         "(and so on) the law at the head. Select a line for the details.</p>\n</div>\n")
}

mini_graph <- function(ids, statutes, edges, prefix = "../statutes/", height = "460px") {
  short_of <- stats::setNames(statutes$short, statutes$id)
  nodes <- statutes |>
    dplyr::filter(id %in% ids) |>
    dplyr::transmute(
      id, label = short, color = unname(topic_colors[topic]),
      shape = dplyr::if_else(historic, "triangleDown", "dot"),
      historic,
      title = paste0("<b>", title, "</b><br>", year, " | ", status_label, " | ", layer_label,
                     "<br><i>Double-click to open</i>"),
      url = paste0(prefix, id, ".html")
    )
  e <- edges |>
    dplyr::filter(from %in% ids, to %in% ids) |>
    dplyr::transmute(
      from, to,
      arrows = dplyr::if_else(relation == "related", "", "to"),
      dashes = relation == "related",
      color = unname(relation_colors[relation]),
      title = paste0(short_of[from], " <b>", relation_labels[relation], "</b> ", short_of[to], "<br>", note)
    )
  visNetwork::visNetwork(nodes, e, width = "100%", height = height) |>
    visNetwork::visNodes(size = 16, font = list(size = 18, color = "#1b2a41", strokeWidth = 4, strokeColor = "#ffffff")) |>
    visNetwork::visEdges(width = 2.4, smooth = list(type = "continuous")) |>
    visNetwork::visOptions(highlightNearest = list(enabled = TRUE, degree = 1)) |>
    visNetwork::visPhysics(solver = "forceAtlas2Based", forceAtlas2Based = list(gravitationalConstant = -80),
                           stabilization = list(iterations = 300)) |>
    visNetwork::visLayout(randomSeed = 7) |>
    visNetwork::visInteraction(tooltipDelay = 120, tooltipStyle = graph_tip_style) |>
    visNetwork::visEvents(
      doubleClick = "function(p) {
        if (p.nodes.length) { window.location.href = this.body.data.nodes.get(p.nodes[0]).url; }
      }",
      # lay out once, then hold still: only the reader moves nodes or the view
      stabilizationIterationsDone = "function() { this.setOptions({ physics: { enabled: false } }); }"
    ) |>
    # hide repealed and superseded nodes when the site-wide toggle is on
    htmlwidgets::onRender("function(el) { if (window.wikiWatchGraph) window.wikiWatchGraph(el); }")
}
