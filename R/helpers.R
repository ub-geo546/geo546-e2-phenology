# Helper functions for the GEO546 E2 phenology lab.
# Students do not need to edit this file. Read it if you are curious:
# every rule used to clean the data is written out here.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
})

# ---- 1. Check the choices in the notebook header -------------------------

check_params <- function(p, species_file = "reference/species.csv") {
  problems <- character()
  if (is.null(p$species_id) || is.na(p$species_id)) problems <- c(problems, "species_id is empty.")
  if (is.null(p$phenophase_id) || is.na(p$phenophase_id)) problems <- c(problems, "phenophase_id is empty.")
  if (!is.numeric(p$year_start) || !is.numeric(p$year_end) || p$year_end < p$year_start) {
    problems <- c(problems, "year_start and year_end must be years, with year_end after year_start.")
  } else if (p$year_start < 2009 || p$year_end > as.integer(format(Sys.Date(), "%Y")) - 1) {
    problems <- c(problems, "Use years from 2009 to last year; USA-NPN data before 2009 are sparse.")
  }
  if (length(p$states) == 0 && length(p$bbox) != 4) {
    problems <- c(problems, "Set states (e.g. [\"NY\", \"PA\"]) or a bbox with 4 numbers.")
  }
  if (length(problems)) {
    stop(paste(c("Please fix the notebook header (params):", problems), collapse = "\n  - "), call. = FALSE)
  }

  if (file.exists(species_file)) {
    sp <- read_csv(species_file, show_col_types = FALSE)
    if (!(p$species_id %in% sp$species_id)) {
      message("Note: species_id ", p$species_id, " is not in reference/species.csv. ",
              "That is allowed, but check the data summary in section 3 carefully.")
    }
  }
  invisible(TRUE)
}

# ---- 2. Make sure the hypothesis and prediction come first ----------------

check_filled <- function(x, what) {
  empty <- vapply(x, function(v) is.null(v) || !nzchar(trimws(v)), logical(1))
  if (any(empty)) {
    stop("Fill in your ", what, " before running the analysis. Missing: ",
         paste(names(x)[empty], collapse = ", "), call. = FALSE)
  }
  invisible(TRUE)
}

# ---- 3. Download USA-NPN data, with a saved copy -------------------------

read_npn_csv <- function(f) {
  # USA-NPN writes -9999 for missing values
  read_csv(f, na = c("-9999", "NA", ""), show_col_types = FALSE, guess_max = 100000)
}

get_npn <- function(p,
                    cache_dir = "data/cache",
                    example_file = "data/example/sugar_maple_leafout.csv") {
  if (isTRUE(p$offline)) {
    message("offline: true in the header, so using the saved example data.")
    return(read_npn_csv(example_file))
  }

  dir.create(cache_dir, showWarnings = FALSE, recursive = TRUE)
  region <- if (length(p$states)) paste(unlist(p$states), collapse = "-") else
    paste(round(unlist(p$bbox), 1), collapse = "_")
  f <- file.path(cache_dir, sprintf("sp%s_pp%s_%s_%s-%s.csv",
                                    p$species_id, p$phenophase_id, region,
                                    p$year_start, p$year_end))

  if (file.exists(f) && file.size(f) > 0) {
    message("Using your saved download: ", f)
    return(read_npn_csv(f))
  }

  n_years <- p$year_end - p$year_start + 1
  if (n_years > 20 || length(p$states) > 10) {
    warning("This is a large request and may be slow. Consider fewer years or states.", call. = FALSE)
  }

  args <- list(
    request_source = "GEO546 University at Buffalo",
    years          = as.character(p$year_start:p$year_end),
    species_ids    = p$species_id,
    phenophase_ids = p$phenophase_id,
    climate_data   = TRUE,
    download_path  = f
  )
  if (length(p$states)) args$states <- unlist(p$states) else args$coords <- unlist(p$bbox)

  message("Downloading from USA-NPN (this can take a minute)...")
  ok <- tryCatch({
    do.call(rnpn::npn_download_individual_phenometrics, args)
    file.exists(f) && file.size(f) > 0
  }, error = function(e) {
    message("USA-NPN download failed: ", conditionMessage(e))
    FALSE
  })

  if (!ok) {
    if (file.exists(f)) unlink(f)
    if (file.exists(example_file)) {
      warning("Download failed, so this run uses the saved example data (sugar maple). ",
              "Try again later; your own question needs your own data.", call. = FALSE)
      return(read_npn_csv(example_file))
    }
    stop("Download failed and no example data is available.", call. = FALSE)
  }
  read_npn_csv(f)
}

# ---- 3b. Daily weather from Daymet, for the sites in your NPN data -------
# Daymet (ORNL DAAC) gives daily 1-km gridded weather for North America.
# One request per site, saved in data/cache/daymet/ so it downloads only once.
# Daymet years have 365 days: in leap years December 31 is dropped.

read_daymet_csv <- function(f) {
  lines <- readLines(f, warn = FALSE)
  start <- grep("^year,yday", lines)          # skip Daymet's header block
  if (!length(start)) stop("Not a Daymet file: ", f, call. = FALSE)
  d <- read_csv(I(paste(lines[start[1]:length(lines)], collapse = "\n")),
                show_col_types = FALSE)
  names(d) <- sub(" .*$", "", names(d))       # "tmax (deg c)" -> "tmax"
  d
}

get_daymet <- function(d, year_start, year_end, offline = FALSE,
                       vars = c("tmax", "tmin"),
                       cache_dir = "data/cache/daymet",
                       example_file = "data/example/daymet_sugar_maple_sites.csv") {
  if (isTRUE(offline)) {
    message("offline: true, so using the saved example Daymet data.")
    return(read_csv(example_file, show_col_types = FALSE))
  }
  sites <- d |>
    distinct(site_id, latitude, longitude) |>
    filter(!is.na(latitude), !is.na(longitude))
  dir.create(cache_dir, showWarnings = FALSE, recursive = TRUE)
  message("Daily weather for ", nrow(sites), " sites (saved after the first download).")

  out <- vector("list", nrow(sites))
  for (i in seq_len(nrow(sites))) {
    f <- file.path(cache_dir, sprintf("site%s_%s-%s.csv", sites$site_id[i], year_start, year_end))
    if (!file.exists(f) || file.size(f) == 0) {
      url <- sprintf(
        "https://daymet.ornl.gov/single-pixel/api/data?lat=%.5f&lon=%.5f&vars=%s&years=%s",
        sites$latitude[i], sites$longitude[i], paste(vars, collapse = ","),
        paste(year_start:year_end, collapse = ","))
      ok <- tryCatch({ utils::download.file(url, f, quiet = TRUE); TRUE },
                     error = function(e) FALSE)
      if (!ok) { if (file.exists(f)) unlink(f); message("  site ", sites$site_id[i], ": download failed, skipped"); next }
    }
    out[[i]] <- tryCatch(read_daymet_csv(f) |> mutate(site_id = sites$site_id[i]),
                         error = function(e) NULL)
  }
  daily <- bind_rows(out)
  if (!nrow(daily)) stop("No Daymet data could be downloaded. Try again, or set offline: true.", call. = FALSE)
  missing_years <- setdiff(year_start:year_end, unique(daily$year))
  if (length(missing_years)) {
    message("Daymet has no data yet for: ", paste(missing_years, collapse = ", "),
            ". Those years drop out of the weather-based steps.")
  }
  daily |> select(site_id, year, yday, all_of(vars))
}

# ---- 4. One onset date per site per year ----------------------------------
# Rules (you may question any of them in your sanity checks):
#   a. Keep onsets known to within `max_gap` days: the plant was last seen
#      "no" at most `max_gap` days before its first "yes".
#   b. If a plant has several onsets in one year (e.g. leaf-out, frost,
#      leaf-out again), keep the earliest.
#   c. Average plants at the same site to one onset per site per year.
#   d. Drop years with fewer than `min_sites` sites.

first_event_by_year <- function(d, max_gap = 14, min_sites = 3) {
  needed <- c("site_id", "individual_id", "first_yes_year", "first_yes_doy", "numdays_since_prior_no")
  missing <- setdiff(needed, names(d))
  if (length(missing)) stop("Data are missing columns: ", paste(missing, collapse = ", "), call. = FALSE)

  plant_year <- d |>
    filter(!is.na(first_yes_doy), !is.na(numdays_since_prior_no),
           numdays_since_prior_no <= max_gap) |>
    group_by(site_id, individual_id, year = first_yes_year) |>
    summarise(onset_doy = min(first_yes_doy), .groups = "drop")

  site_year <- plant_year |>
    group_by(site_id, year) |>
    summarise(onset_doy = mean(onset_doy), n_plants = n(), .groups = "drop")

  enough <- site_year |>
    count(year, name = "n_sites") |>
    filter(n_sites >= min_sites)

  out <- site_year |> inner_join(enough, by = "year")
  message(nrow(out), " site-years kept from ", n_distinct(out$site_id), " sites in ",
          n_distinct(out$year), " years.")
  out
}

# Climate values (e.g. tmax_spring) are per observation; average them to site-year
climate_by_site_year <- function(d, driver) {
  if (!driver %in% names(d)) {
    stop("Climate field '", driver, "' is not in the data. Available: ",
         paste(grep("^(tmax|tmin|prcp|gdd|acc_prcp|daylength)", names(d), value = TRUE), collapse = ", "),
         call. = FALSE)
  }
  d |>
    filter(!is.na(.data[[driver]])) |>
    group_by(site_id, year = first_yes_year) |>
    summarise(driver_value = mean(.data[[driver]]), .groups = "drop")
}

# ---- 5. Submission checklist ----------------------------------------------

section_text <- function(lines, start_pattern) {
  start <- grep(start_pattern, lines)
  if (!length(start)) return("")
  heads <- grep("^## ", lines)
  end <- heads[heads > start[1]]
  end <- if (length(end)) end[1] - 1 else length(lines)
  body <- lines[(start[1] + 1):end]
  body <- body[!grepl("^\\s*(<!--|-->|```|#\\|)", body)]
  paste(body, collapse = " ")
}

word_count <- function(x) {
  x <- gsub("\\[[^]]*\\]", " ", x)   # ignore [placeholder] text
  length(strsplit(trimws(x), "\\s+")[[1]][nzchar(strsplit(trimws(x), "\\s+")[[1]])])
}

check_submission <- function(file, p, hypothesis, prediction,
                             example = list(species_id = 61, phenophase_id = 371)) {
  lines <- readLines(file, warn = FALSE)
  checks <- c(
    "Hypothesis has all five parts" =
      all(vapply(hypothesis, function(v) nzchar(trimws(v)), logical(1))),
    "Prediction is written" =
      nzchar(trimws(prediction)),
    "Your question differs from the worked example" =
      !(p$species_id == example$species_id && p$phenophase_id == example$phenophase_id),
    "Interpretation has at least 150 words" =
      word_count(section_text(lines, "^## 7\\.")) >= 150,
    "Sanity checks are answered" =
      word_count(section_text(lines, "^## 8\\.")) >= 60,
    "AI log has prompts and one Copilot error or check" =
      word_count(section_text(lines, "^## 9\\.")) >= 60
  )
  for (i in seq_along(checks)) {
    cat(if (checks[i]) "[ok]  " else "[fix] ", names(checks)[i], "\n", sep = "")
  }
  if (all(checks)) cat("\nAll set. Render the notebook and submit the HTML on UBLearns.\n")
  invisible(checks)
}
