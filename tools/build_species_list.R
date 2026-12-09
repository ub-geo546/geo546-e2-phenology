# INSTRUCTOR TOOL (students can ignore this folder).
# 1. Looks up USA-NPN species and phenophase IDs for candidate species.
# 2. Scores data coverage in the Northeast and writes reference/species.csv.
# 3. Saves the worked-example datasets (USA-NPN + Daymet daily weather) to data/example/.
# Run inside the codespace:  Rscript tools/build_species_list.R

suppressPackageStartupMessages({ library(rnpn); library(dplyr); library(readr) })

states <- c("NY", "PA", "VT", "NH", "MA", "CT", "ME", "NJ")
years  <- as.character(2009:2025)
src    <- "GEO546 University at Buffalo"

# Candidate species: common in the Northeast and well observed in Nature's Notebook.
candidates <- c("sugar maple", "red maple", "American beech", "paper birch",
                "northern red oak", "white oak", "eastern white pine", "black cherry",
                "common lilac", "forsythia", "flowering dogwood", "American basswood",
                "trembling aspen", "white ash", "eastern redbud")

# Phenophases students may choose; names as USA-NPN uses them.
phases <- c("Breaking leaf buds", "Leaves", "Open flowers", "Colored leaves")

sp_all <- npn_species()
sp <- sp_all |>
  filter(tolower(common_name) %in% tolower(candidates)) |>
  select(species_id, common_name, genus, species)

rows <- list()
for (i in seq_len(nrow(sp))) {
  ph <- npn_phenophases_by_species(species_ids = sp$species_id[i], date = "2025-06-01")
  ph <- ph |> filter(phenophase_name %in% phases)
  for (j in seq_len(nrow(ph))) {
    message("Checking ", sp$common_name[i], " / ", ph$phenophase_name[j])
    tmp <- tempfile(fileext = ".csv")
    try(npn_download_individual_phenometrics(
      request_source = src, years = years, states = states,
      species_ids = sp$species_id[i], phenophase_ids = ph$phenophase_id[j],
      download_path = tmp), silent = TRUE)
    if (!file.exists(tmp) || file.size(tmp) == 0) next
    d <- read_csv(tmp, na = c("-9999", "NA", ""), show_col_types = FALSE)
    rows[[length(rows) + 1]] <- tibble(
      species_id = sp$species_id[i], common_name = sp$common_name[i],
      scientific_name = paste(sp$genus[i], sp$species[i]),
      phenophase_id = ph$phenophase_id[j], phenophase_name = ph$phenophase_name[j],
      sites_ne = n_distinct(d$site_id), years_ne = n_distinct(d$first_yes_year),
      verified = TRUE)
  }
}

out <- bind_rows(rows) |>
  filter(sites_ne >= 10, years_ne >= 10) |>
  arrange(common_name, phenophase_name)
write_csv(out, "reference/species.csv")
message("Wrote ", nrow(out), " rows to reference/species.csv")

# Worked-example data: sugar maple, breaking leaf buds, NY/PA/VT, with climate
ex <- out |> filter(common_name == "sugar maple", phenophase_name == "Breaking leaf buds")
if (nrow(ex) == 1) {
  dir.create("data/example", showWarnings = FALSE, recursive = TRUE)
  npn_download_individual_phenometrics(
    request_source = src, years = years, states = c("NY", "PA", "VT"),
    species_ids = ex$species_id, phenophase_ids = ex$phenophase_id,
    climate_data = TRUE, download_path = "data/example/sugar_maple_leafout.csv")
  message("Saved data/example/sugar_maple_leafout.csv. ",
          "Update species_id / phenophase_id in both notebooks' headers to ",
          ex$species_id, " / ", ex$phenophase_id, " if they differ, and in check_submission().")
}

# Worked-example daily weather: Daymet tmax/tmin at each example NPN site.
# Only January to early June is kept (the example needs Feb-Apr), to keep the file small.
if (file.exists("data/example/sugar_maple_leafout.csv")) {
  source("R/helpers.R")
  ex_npn <- read_npn_csv("data/example/sugar_maple_leafout.csv")
  daily <- get_daymet(ex_npn, min(as.integer(years)), max(as.integer(years)))
  daily <- daily |> filter(yday <= 160)
  write_csv(daily, "data/example/daymet_sugar_maple_sites.csv")
  message("Saved data/example/daymet_sugar_maple_sites.csv (", nrow(daily), " rows).")
}
