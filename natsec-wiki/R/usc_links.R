# Writes data/usc_links.csv: where each part of a statute's U.S. Code cite should link.
# Run by hand after adding or changing a `usc` cite: Rscript R/usc_links.R
# (the site build reads the file and never calls GovInfo).
#
# A single section links to that section. A range ("50 U.S.C. 1541-1550") or an
# "et seq." cite links to the page that holds the whole chapter, subchapter, or part, so
# the reader gets every section, not only the first. GovInfo's link service says where a
# section sits: /link/uscode/50/1881a redirects to ...-title50-chap36-subchapVI-sec1881a.htm.
# Rows marked `hand` in the `source` column are kept as they are.

source("R/helpers.R")

out_path <- "data/usc_links.csv"

# the GovInfo page a section redirects to, or NA when GovInfo's Code does not have it
resolve <- local({
  seen <- list()
  function(title, sec) {
    key <- paste0(title, "/", sec)
    if (!is.null(seen[[key]])) return(seen[[key]])
    h <- curl::new_handle(followlocation = FALSE, nobody = TRUE)
    url <- paste0("https://www.govinfo.gov/link/uscode/", key, "?link-type=html")
    res <- NULL
    for (try in 1:4) {
      res <- tryCatch(curl::curl_fetch_memory(url, handle = h), error = \(e) NULL)
      if (!is.null(res) && res$status_code %in% c(302L, 400L, 404L)) break
      Sys.sleep(2)
    }
    loc <- if (!is.null(res) && res$status_code == 302L) {
      hd <- curl::parse_headers_list(res$headers)
      hd[["location"]]
    } else NA_character_
    if (is.null(loc) || !grepl("/USCODE-", loc)) loc <- NA_character_
    seen[[key]] <<- loc
    loc
  }
})

# the page for the smallest unit (chapter, subchapter, part) that holds every given section
scope_url <- function(urls, level = c("smallest", "chapter")) {
  level <- match.arg(level)
  parts <- strsplit(sub("\\.htm$", "", basename(urls)), "-")
  parts <- lapply(parts, \(p) p[seq_len(which(grepl("^sec", p))[1] - 1L)])
  n <- min(lengths(parts))
  same <- vapply(seq_len(n), \(i) length(unique(vapply(parts, `[`, "", i))) == 1L, logical(1))
  keep <- if (all(same)) n else which(!same)[1] - 1L
  p <- parts[[1]][seq_len(keep)]
  if (level == "chapter") p <- p[seq_len(max(which(grepl("^chap", p)), 3L))]
  # nothing below the title in common: no single page holds them
  if (!any(grepl("^chap", p))) return(NA_character_)
  paste0(dirname(urls[1]), "/", paste(p, collapse = "-"), ".htm")
}

# one cite part -> its link
part_link <- function(title, token) {
  token <- trimws(token)
  if (grepl("et seq", token)) {
    first <- resolve(title, sub("\\s*et seq\\.?.*$", "", token))
    return(if (is.na(first)) NA_character_ else scope_url(first, "chapter"))
  }
  sec <- sub("\\s+note$", "", sub("\\(.*$", "", token))
  whole <- resolve(title, sec)
  if (!is.na(whole)) return(whole)
  # a range: try each hyphen as the split between its two ends
  cuts <- gregexpr("-", sec)[[1]]
  for (cut in cuts[cuts > 0]) {
    ends <- c(resolve(title, substr(sec, 1, cut - 1)), resolve(title, substr(sec, cut + 1, nchar(sec))))
    if (!anyNA(ends)) return(scope_url(ends))
  }
  NA_character_
}

# split "28 U.S.C. 1330, 1602-1611; 18 U.S.C. 2333(d)" into parts, carrying the title forward
cite_parts <- function(usc) {
  pieces <- trimws(strsplit(usc, "[;,]")[[1]])
  title <- NA_character_
  purrr::map(pieces, \(p) {
    m <- stringr::str_match(p, "^(\\d+) U\\.S\\.C\\. (.+)$")
    if (!is.na(m[1, 1])) title <<- m[1, 2]
    token <- if (!is.na(m[1, 1])) m[1, 3] else p
    tibble::tibble(part = p, url = if (is.na(title) || !grepl("^\\d", token)) NA_character_ else part_link(title, token))
  }) |> purrr::list_rbind()
}

statutes <- load_statutes()
old <- if (file.exists(out_path)) readr::read_csv(out_path, col_types = "cccc") else NULL
hand <- if (!is.null(old)) old[old$source == "hand", ] else NULL

# the code title overview pages link to their title's contents instead
todo <- statutes[!is.na(statutes$usc) & !grepl("^formerly", statutes$usc) & statutes$layer != "code" & !statutes$id %in% hand$id, ]
auto <- purrr::map2(todo$id, todo$usc, \(id, usc) {
  message(id)
  dplyr::mutate(cite_parts(usc), id = id, source = "auto", .before = 1)
}) |> purrr::list_rbind()

dplyr::bind_rows(auto, hand) |>
  dplyr::select(id, part, url, source) |>
  readr::write_csv(out_path, na = "")
message("Wrote ", out_path, ": ", sum(!is.na(auto$url)), " linked parts, ", sum(is.na(auto$url)), " without a link")
