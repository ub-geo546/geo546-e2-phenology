Saved data for the worked example and for `offline: true`:

- `sugar_maple_leafout.csv`: USA-NPN individual phenometrics for sugar maple, breaking
  leaf buds, NY/PA/VT, 2009-2025, with climate fields.
- `daymet_sugar_maple_sites.csv`: Daymet daily tmax and tmin (deg C) at each of those
  sites, days 1-160 of each year. Used by the worked example's sugar-season analysis.

Both are created by `Rscript tools/build_species_list.R`. The NPN file is also used when
the notebook header says `offline: true` or when the USA-NPN download fails.
