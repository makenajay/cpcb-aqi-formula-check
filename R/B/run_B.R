# Version B: Delhi's daily city figures from CPCB's hourly station readings.
# Follows METHOD.md sections 3 to 8 and writes results/B/daily_city_figures.csv.
#
# Set the environment variable RUN_YEARS (for example "2024" or "2019,2020")
# to work out only those years; the output then goes to
# results/B/daily_city_figures_<years>.csv.

started <- Sys.time()

script_dir <- local({
  args <- commandArgs(trailingOnly = FALSE)
  hit <- grep("^--file=", args, value = TRUE)
  if (length(hit) > 0) dirname(normalizePath(sub("^--file=", "", hit[1]), mustWork = TRUE))
  else normalizePath(file.path("R", "B"), mustWork = TRUE)
})
source(file.path(script_dir, "common_B.R"))

pkg_dir <- normalizePath(file.path(script_dir, "..", ".."), mustWork = TRUE)
readings_dir <- file.path(pkg_dir, "data", "readings")
out_dir <- file.path(pkg_dir, "results", "B")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

FIRST_DAY <- day_number("2017-01-01")
LAST_DAY <- day_number("2026-11-15")

# Window day of an hour number: day D runs from the hour starting 16:00 on
# D - 1 to the hour starting 15:00 on D (section 5).
window_day <- function(hour) (hour - 16L) %/% 24L + 1L

# Position of an hour inside its day's window: 0 for 16:00 on D - 1, up to
# 23 for 15:00 on D.
window_slot <- function(hour) (hour - 16L) %% 24L

# Adds whole-number sub-indices under both forms to a table that has the
# columns pollutant and the value column named in 'col'. The calculator form
# here is held at 500.
add_sub_indices <- function(tab, col) {
  tab[, si_p37 := round(index_of_reading(get(col), .BY$pollutant, "p37")), by = pollutant]
  tab[, si_calc := round(index_of_reading(get(col), .BY$pollutant, "calc", held = TRUE)),
      by = pollutant]
  tab
}

# Section 7: station figures and the city figure for one form. 'subs' has
# one row per station, day and pollutant that has a sub-index.
city_figure <- function(subs, col) {
  st <- subs[, .(fig = max(get(col)), n_pol = .N,
                 has_pm = any(pollutant %chin% PM_POLLUTANTS)),
             by = .(station_id, wday)]
  st <- st[n_pol >= 3 & has_pm]
  st[, .(n = .N, city = mean(fig)), by = wday]
}

# Works out every day of year Y from year Y's readings (section 3, last
# paragraph) and returns one row per worked-out day.
work_out_year <- function(rd, year) {
  max_hour <- max(rd$hour)
  days <- seq(max(day_number(sprintf("%d-01-01", year)), FIRST_DAY),
              min(day_number(sprintf("%d-12-31", year)), LAST_DAY))
  # Section 5: a day is worked out only if the readings reach at least the
  # hour starting 15:00 on that day.
  days <- days[max_hour >= days * 24L + 15L]

  rd[, wday := window_day(hour)]

  # Each station's hourly value for each pollutant: the mean of that hour's
  # readings (sections 4 and 6).
  hourly <- rd[, .(hval = mean(value)), by = .(station_id, pollutant, hour)]
  hourly[, wday := window_day(hour)]
  # Number of different hours with readings in each day's 24 hours.
  hours_in_day <- hourly[wday %in% days, .(n_hours = .N), by = .(station_id, pollutant, wday)]

  # ---- Section 4: 8-hour averages of carbon monoxide and ozone ----------
  # The run of hours goes from the first to the last hour with a reading of
  # that pollutant at any station in year Y's readings, and the same run is
  # used for every station that has a reading of that pollutant. A station
  # whose own readings stop early therefore still gets an 8-hour average for
  # each later hour of the run, valid or not by the 6-of-8 rule. Seven empty
  # hours are put in front of the run so that the averages ending in its
  # first seven hours look back over empty hours, as the definition (mean of
  # the values present in h - 7 to h) implies.
  eh <- hourly[pollutant %chin% EIGHT_HOUR_POLLUTANTS]
  run_span <- eh[, .(first_h = min(hour), last_h = max(hour)), by = pollutant]
  station_pols <- unique(eh[, .(station_id, pollutant)])
  span <- run_span[station_pols, on = "pollutant"]
  grid <- span[, .(hour = (first_h - 7L):last_h, first_h = first_h),
               by = .(station_id, pollutant)]
  grid[eh, on = c("station_id", "pollutant", "hour"), hval := i.hval]
  setorder(grid, station_id, pollutant, hour)
  grid[, `:=`(
    sum8 = frollsum(fifelse(is.na(hval), 0, hval), 8L, algo = "exact"),
    cnt8 = frollsum(as.integer(!is.na(hval)), 8L, algo = "exact")
  ), by = .(station_id, pollutant)]
  grid <- grid[hour >= first_h & cnt8 >= 6L]          # valid averages only
  grid[, avg8 := sum8 / cnt8]
  grid[, `:=`(wday = window_day(hour), slot = window_slot(hour))]
  grid <- grid[wday %in% days, .(station_id, pollutant, hour, wday, slot, avg8)]

  # ---- Section 5: the written order, station values ---------------------
  # PM2.5, PM10, NO2 and SO2: mean of all readings, reading by reading,
  # counted only with readings in at least 16 different hours.
  w_mean <- rd[pollutant %chin% MEAN_POLLUTANTS & wday %in% days,
               .(sval = mean(value)), by = .(station_id, pollutant, wday)]
  # CO and ozone: the highest valid 8-hour average whose 8 hours all lie in
  # the day's 24 hours (averages ending 23:00 on D - 1 to 15:00 on D).
  w_eight <- grid[slot >= 7L, .(sval = max(avg8)), by = .(station_id, pollutant, wday)]
  written <- rbind(w_mean, w_eight)
  written <- written[hours_in_day, on = c("station_id", "pollutant", "wday"), nomatch = NULL]
  written <- written[n_hours >= 16L]
  add_sub_indices(written, "sval")

  # ---- Section 6: the hour-by-hour order --------------------------------
  # PM2.5, PM10, NO2 and SO2: each hour converted to a whole number (the
  # calculator form held at 500 per hour), the mean rounded, at least 16 hours.
  hm <- hourly[pollutant %chin% MEAN_POLLUTANTS & wday %in% days]
  add_sub_indices(hm, "hval")
  r_mean <- hm[, .(n_hours = .N, si_p37 = round(mean(si_p37)), si_calc = round(mean(si_calc))),
               by = .(station_id, pollutant, wday)]
  r_mean <- r_mean[n_hours >= 16L, .(station_id, pollutant, wday, si_p37, si_calc)]
  # CO and ozone: the valid 8-hour average ending at the hour starting 15:00
  # on D, converted once, with readings in at least 16 hours of the 24.
  r_eight <- grid[slot == 23L, .(station_id, pollutant, wday, avg8)]
  r_eight <- r_eight[hours_in_day, on = c("station_id", "pollutant", "wday"), nomatch = NULL]
  r_eight <- r_eight[n_hours >= 16L]
  add_sub_indices(r_eight, "avg8")
  hour_by_hour <- rbind(r_mean, r_eight[, .(station_id, pollutant, wday, si_p37, si_calc)])

  # ---- Section 7: city figures ------------------------------------------
  doc_p37 <- city_figure(written, "si_p37")
  doc_calc <- city_figure(written, "si_calc")
  rec_p37 <- city_figure(hour_by_hour, "si_p37")
  rec_calc <- city_figure(hour_by_hour, "si_calc")

  # ---- Section 8: the United States method on India's index -------------
  tops <- written[, .(top = max(sval)), by = .(wday, pollutant)]
  tops[, si := round(index_of_reading(top, .BY$pollutant, "calc", held = TRUE)), by = pollutant]
  usa <- tops[, .(usa_all = max(si)), by = wday]
  n_pm <- written[pollutant %chin% PM_POLLUTANTS, .(n_pm_stations = uniqueN(station_id)), by = wday]

  # ---- Assemble one row per worked-out day ------------------------------
  out <- data.table(wday = days)
  out[n_pm, on = "wday", n_pm_stations := i.n_pm_stations]
  out[usa, on = "wday", usa_all := i.usa_all]
  out[doc_p37, on = "wday", `:=`(n_doc_page37 = i.n, doc_page37 = i.city)]
  out[rec_p37, on = "wday", `:=`(n_rec_page37 = i.n, rec_page37 = i.city)]
  out[doc_calc, on = "wday", `:=`(n_doc_calc = i.n, doc_calc_held = i.city)]
  out[rec_calc, on = "wday", `:=`(n_rec_calc = i.n, rec_calc_hour = i.city)]
  for (cl in c("n_pm_stations", "n_doc_page37", "n_rec_page37", "n_doc_calc", "n_rec_calc")) {
    if (!cl %in% names(out)) out[, (cl) := NA_integer_]
    set(out, which(is.na(out[[cl]])), cl, 0L)
  }
  for (cl in c("usa_all", "doc_page37", "rec_page37", "doc_calc_held", "rec_calc_hour")) {
    if (!cl %in% names(out)) out[, (cl) := NA_real_]
  }
  # Section 7: the four city figures are filled only when both page 37
  # figures have at least one station that counts. On a day when they are
  # not filled, the four station count columns are left blank too. The
  # count n_pm_stations belongs to section 8 and is kept on every day.
  out[n_doc_page37 == 0L | n_rec_page37 == 0L,
      `:=`(doc_page37 = NA_real_, rec_page37 = NA_real_,
           doc_calc_held = NA_real_, rec_calc_hour = NA_real_,
           n_doc_page37 = NA_integer_, n_rec_page37 = NA_integer_,
           n_doc_calc = NA_integer_, n_rec_calc = NA_integer_)]
  out[, date := as.IDate(wday)]
  out[, .(date, n_pm_stations, usa_all, n_doc_page37, doc_page37, n_rec_page37, rec_page37,
          n_doc_calc, doc_calc_held, n_rec_calc, rec_calc_hour)]
}

# ---------------------------------------------------------------------------
# Main loop over the years. Each file is cleaned on its own and kept only as
# long as the next year still needs its 31 December readings.
# ---------------------------------------------------------------------------
run_years <- Sys.getenv("RUN_YEARS", "")
years <- if (nzchar(run_years)) {
  sort(unique(as.integer(trimws(strsplit(run_years, ",")[[1]]))))
} else {
  2017:2026
}
if (anyNA(years) || any(years < 2017 | years > 2026)) stop("RUN_YEARS must name years 2017 to 2026")

cleaned <- list()
get_cleaned <- function(y) {
  key <- as.character(y)
  if (is.null(cleaned[[key]])) {
    t0 <- Sys.time()
    cleaned[[key]] <<- read_and_clean(readings_file_for_year(readings_dir, y))
    message(sprintf("  cleaned file %d: %d readings, %.1f s", y, nrow(cleaned[[key]]),
                    as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  }
  cleaned[[key]]
}

results <- list()
for (y in years) {
  t0 <- Sys.time()
  message(sprintf("year %d", y))
  this_file <- get_cleaned(y)
  prev_file <- get_cleaned(y - 1L)
  dec31 <- day_number(sprintf("%d-12-31", y - 1L))
  # Year Y's readings: file Y plus file Y - 1 from 00:00 on 31 December Y - 1.
  rd <- rbind(prev_file[day >= dec31], this_file)
  cleaned[[as.character(y - 1L)]] <- NULL
  results[[as.character(y)]] <- work_out_year(rd, y)
  message(sprintf("  year %d done: %d days, %.1f s", y, nrow(results[[as.character(y)]]),
                  as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  rm(rd)
  invisible(gc(verbose = FALSE))
}

daily <- rbindlist(results)
setorder(daily, date)
out_name <- if (nzchar(run_years)) {
  sprintf("daily_city_figures_%s.csv", paste(years, collapse = "_"))
} else {
  "daily_city_figures.csv"
}
fwrite(daily, file.path(out_dir, out_name))
message(sprintf("wrote %s: %d rows, total %.1f s", out_name, nrow(daily),
                as.numeric(difftime(Sys.time(), started, units = "secs"))))
