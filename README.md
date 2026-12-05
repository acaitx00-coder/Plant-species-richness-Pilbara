# Plant richness and foliage cover in the Pilbara

I compared 35 Western Australian monitoring plots using TERN voucher and point-intercept records. Some recent visits lacked usable species names. I compared two selection rules to see how including earlier surveys changed the richness and cover summaries.

[Read the report](https://acaitx00-coder.github.io/Plant-species-richness-Pilbara/)

**Reproduce the published figures.** Run `rmarkdown::render("Pilbara.Rmd", output_file="index.html")` in R from the repository root. The report reads the archived CSVs in `tables/`. These tables preserve the observations used in the report, aggregated by visit and species. The original November 2026 raw RDS is unavailable here.

**Refresh from TERN.** With ausplotsR installed, run `source("download.R")` to save current records in `data/pilbara.rds`, then `source("prepare_tables.R")` to produce new tables under `refresh/tables/`. Set `Sys.setenv(PILBARA_TABLES="refresh/tables")` and render to `refresh.html` to review the new survey coverage. Use `Sys.unsetenv("PILBARA_TABLES")` to return to the archived tables.

[TERN AusPlots data access](https://github.com/ternaustralia/ausplotsR)
