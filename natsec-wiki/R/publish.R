# Publish the wiki: check the build, commit it to the gh-pages branch, and record the
# publish in natsec-wiki/.published on main, which starts the Pages workflow
# (.github/workflows/pages.yml). Called by `Rscript R/deploy.R publish`; see deploy.R.
#
# The build lives on gh-pages so main holds only sources. A git worktree at <repo>/.site
# (ignored) keeps the gh-pages checkout; it is created the first time.

# run git in a folder and return its output; stop with the output when git fails
git_in <- function(dir, ...) {
  out <- suppressWarnings(system2("git", c("-C", shQuote(dir), ...), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status")) && attr(out, "status") != 0) {
    stop("git ", paste(c(...), collapse = " "), " failed:\n", paste(out, collapse = "\n"), call. = FALSE)
  }
  out
}

# owner and repository from the origin URL, for the Actions API and the site address
github_repo <- function(repo) {
  url <- git_in(repo, "remote", "get-url", "origin")
  m <- regmatches(url, regexec("github\\.com[:/]([^/]+)/([^/.]+)", url))[[1]]
  if (length(m) < 3) stop("origin is not a GitHub repository: ", url, call. = FALSE)
  list(owner = m[2], name = m[3], site = paste0("https://", tolower(m[2]), ".github.io/", m[3], "/"))
}

# the gh-pages worktree: reuse it, or check out the branch, or start it empty
site_worktree <- function(repo) {
  dir <- file.path(repo, ".site")
  remote <- length(git_in(repo, "ls-remote", "--heads", "origin", "gh-pages")) > 0
  # in a worktree, .git is a file pointing back to the main repository, not a folder
  if (file.exists(file.path(dir, ".git"))) {
    if (remote) git_in(dir, "pull", "--ff-only", "origin", "gh-pages")
    return(dir)
  }
  local <- length(git_in(repo, "branch", "--list", "gh-pages")) > 0
  if (!local && remote) git_in(repo, "fetch", "origin", "gh-pages:gh-pages")
  if (local || remote) git_in(repo, "worktree", "add", shQuote(dir), "gh-pages")
  else git_in(repo, "worktree", "add", "--orphan", "-b", "gh-pages", shQuote(dir))
  dir
}

# make the worktree an exact copy of docs/, leaving its .git file alone
mirror_build <- function(docs, dir) {
  old <- setdiff(list.files(dir, all.files = TRUE, no.. = TRUE), ".git")
  unlink(file.path(dir, old), recursive = TRUE, force = TRUE)
  new <- list.files(docs, all.files = TRUE, no.. = TRUE, full.names = TRUE)
  ok <- file.copy(new, dir, recursive = TRUE, copy.date = TRUE)
  if (!all(ok)) stop("Could not copy ", sum(!ok), " items from docs/ to ", dir, call. = FALSE)
}

# wait for the workflow run started by a commit, then for the site to answer
wait_for_deploy <- function(gh, sha, minutes = 12) {
  api <- paste0("https://api.github.com/repos/", gh$owner, "/", gh$name, "/actions/runs?head_sha=", sha)
  message("Waiting for the Pages workflow (up to ", minutes, " minutes)...")
  deadline <- Sys.time() + minutes * 60
  run <- NULL
  while (Sys.time() < deadline) {
    Sys.sleep(20)
    runs <- tryCatch(jsonlite::fromJSON(paste(readLines(url(api), warn = FALSE), collapse = ""))$workflow_runs,
                     error = function(e) NULL)
    if (length(runs) && NROW(runs)) {
      run <- runs[1, ]
      if (identical(run$status, "completed")) break
    }
  }
  if (is.null(run) || !identical(run$status, "completed")) {
    message("The workflow has not finished yet. Check it at https://github.com/", gh$owner, "/", gh$name, "/actions")
    return(invisible(FALSE))
  }
  if (!identical(run$conclusion, "success")) {
    message("The Pages workflow ended with '", run$conclusion, "': ", run$html_url,
            "\nThe previous version of the site stays live. Re-run the job there, or publish again.")
    return(invisible(FALSE))
  }
  live <- tryCatch({ readLines(url(paste0(gh$site, "?published=", sha)), n = 1, warn = FALSE); TRUE },
                   error = function(e) FALSE)
  message(if (live) "Published: " else "Deployed; the site may take a minute to update: ", gh$site)
  invisible(TRUE)
}

# check, commit sources if asked, commit the build to gh-pages, push, and record the publish
publish_site <- function(root, msg = NA_character_, dry_run = FALSE, render = function() NULL) {
  repo <- normalizePath(git_in(root, "rev-parse", "--show-toplevel"))
  branch <- git_in(repo, "rev-parse", "--abbrev-ref", "HEAD")
  if (!dry_run && branch != "main") {
    stop("Publishing goes from main; this is '", branch, "'. Merge it first, or open it locally with ",
         "`Rscript R/deploy.R open` (or Open wiki.cmd).", call. = FALSE)
  }
  pending <- git_in(repo, "status", "--porcelain")
  if (!dry_run && length(pending) && is.na(msg)) {
    stop("Uncommitted changes:\n  ", paste(pending, collapse = "\n  "),
         "\nCommit them first, or give a message to commit them with:\n",
         "  Rscript R/deploy.R publish \"what changed\"", call. = FALSE)
  }

  # 1. build and check; nothing is committed or pushed unless this passes
  render()
  source(file.path(root, "R", "check_site.R"))
  check_site(root)
  docs <- file.path(root, "docs")
  if (!dir.exists(file.path(docs, "v1"))) {
    stop("docs/v1 is missing (no ../archive/ on this computer?); publishing would drop version 1 from the site.",
         call. = FALSE)
  }

  # 2. commit the sources (double quotes in the message would break the git command line)
  if (!dry_run && length(pending)) {
    msg <- gsub('"', "'", msg)
    message("Committing:\n  ", paste(pending, collapse = "\n  "))
    git_in(repo, "add", "-A")
    git_in(repo, "commit", "-q", "-m", shQuote(msg))
    message("Committed the sources: ", msg)
  }
  source_sha <- git_in(repo, "rev-parse", "--short", "HEAD")

  # 3. copy the build into the gh-pages worktree and commit it there
  site <- site_worktree(repo)
  mirror_build(docs, site)
  git_in(site, "add", "-A")
  changed <- git_in(site, "status", "--porcelain")
  if (dry_run) {
    git_in(site, "reset", "-q")
    message("Dry run: the build would change ", length(changed), " files on gh-pages (built from ", source_sha,
            "). Nothing was committed or pushed.")
    return(invisible(NULL))
  }
  if (length(changed)) {
    git_in(site, "commit", "-q", "-m", shQuote(paste0("Site built from ", source_sha)))
  } else {
    message("The built site is the same as the last one on gh-pages.")
  }
  site_sha <- git_in(site, "rev-parse", "HEAD")
  git_in(site, "push", "-q", "-u", "origin", "gh-pages")

  # 4. record the publish on main; pushing that change starts the Pages workflow
  writeLines(c(
    "# Written by `Rscript R/deploy.R publish`. A change to this file starts the Pages",
    "# workflow (.github/workflows/pages.yml), which deploys the gh-pages branch.",
    paste0("site: ", site_sha),
    paste0("source: ", source_sha),
    paste0("published: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"))
  ), file.path(root, ".published"))
  git_in(repo, "add", file.path("natsec-wiki", ".published"))
  git_in(repo, "commit", "-q", "-m", shQuote(paste0("Publish site ", substr(site_sha, 1, 7))))
  git_in(repo, "push", "-q", "origin", "main")
  marker_sha <- git_in(repo, "rev-parse", "HEAD")
  message("Pushed the sources and the build (gh-pages ", substr(site_sha, 1, 7), ").")

  wait_for_deploy(github_repo(repo), marker_sha)
}
