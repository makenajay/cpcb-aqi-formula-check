#!/usr/bin/env Rscript
# run_A.R: version A, step 1. Works out Delhi's daily city figures for every day from 1 January 2017 to
# 15 November 2026, and the Bawana example of 20 October 2026, from the files in data/.
#
#   Rscript R/A/run_A.R            (run from the top folder of the package)
#
# Writes results/A/daily_city_figures.csv and results/A/bawana_2026-10-20_hours.csv.
# Takes about 15 to 30 minutes on an ordinary desktop computer.
args <- commandArgs(FALSE)
here <- dirname(normalizePath(sub("^--file=", "", args[grep("^--file=", args)])))
source(file.path(here, "functions_A.R"))
root <- normalizePath(file.path(here, "..", ".."))
RD <- file.path(root, "data", "readings")
OUT <- file.path(root, "results", "A")
dir.create(OUT, showWarnings = FALSE, recursive = TRUE)
setDTthreads(2)

years <- 2017:2026
only <- Sys.getenv("RUN_YEARS")
if (nzchar(only)) years <- as.integer(strsplit(only, ",")[[1]])
res <- list()
for (y in years) {
  t0 <- Sys.time()
  res[[as.character(y)]] <- run_year(y, RD, last_day = "2026-11-15")
  cat(sprintf("[A] %d: %d days in %.1f min\n", y, nrow(res[[as.character(y)]]),
              as.numeric(difftime(Sys.time(), t0, units = "mins"))))
}
daily <- rbindlist(res, fill = TRUE)
cols <- c("date", "n_pm_stations", "usa_all", "n_doc_page37", "doc_page37", "n_rec_page37", "rec_page37",
          "n_doc_calc", "doc_calc_held", "n_rec_calc", "rec_calc_hour")
for (cc in setdiff(cols, names(daily))) daily[, (cc) := NA_real_]
setcolorder(daily, cols)
outfile <- if (nzchar(only)) file.path(OUT, sprintf("daily_city_figures_%s.csv", gsub(",", "_", only))) else file.path(OUT, "daily_city_figures.csv")
fwrite(daily[, ..cols], outfile)
cat("[A] wrote", outfile, "\n")

# The Bawana example (METHOD.md section 9): Bawana's hourly PM2.5 in the 24 hours to 4 PM on 20 October 2026.
if (!nzchar(only) || "2026" %in% strsplit(only, ",")[[1]]) {
  h <- read_readings(READINGS_FILE(2026, RD))
  b <- window_of(as.Date("2026-10-20"))
  x <- h[station_id == BAWANA_ID & pollutant == "PM2.5" & hour >= b$ws & hour < b$we,
         .(value = mean(value)), by = hour]
  setorder(x, hour)
  x[, si_page37 := si_p37("PM2.5", value)]
  x[, si_calc := si_calc("PM2.5", value)]
  x[, hour := format(hour, "%Y-%m-%d %H:%M", tz = TZ)]
  fwrite(x, file.path(OUT, "bawana_2026-10-20_hours.csv"))
  cat("[A] wrote bawana_2026-10-20_hours.csv:", nrow(x), "hours\n")
}
