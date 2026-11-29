# Version B: shared pieces used by run_B.R and figures_B.R.
# This file holds the breakpoints and the two forms of the conversion
# (METHOD.md section 2) and the reading and cleaning of one yearly file of
# hourly readings (METHOD.md section 3).

suppressPackageStartupMessages(library(data.table))

# ---------------------------------------------------------------------------
# Section 2.1: the breakpoints. Carbon monoxide edges are in mg/m3.
# ---------------------------------------------------------------------------
POLLUTANTS <- c("pm25", "pm10", "no2", "so2", "co", "o3")
MEAN_POLLUTANTS <- c("pm25", "pm10", "no2", "so2")   # 24-hour mean pollutants
EIGHT_HOUR_POLLUTANTS <- c("co", "o3")                # 8-hour average pollutants
PM_POLLUTANTS <- c("pm25", "pm10")

BAND_TOPS <- list(
  pm25 = c(30, 60, 90, 120, 250, 380),
  pm10 = c(50, 100, 250, 350, 430, 510),
  no2  = c(40, 80, 180, 280, 400, 500),
  so2  = c(40, 80, 380, 800, 1600, 2000),
  co   = c(1, 2, 10, 17, 34, 50),
  o3   = c(50, 100, 168, 208, 748, 1000)
)
INDEX_TOPS <- c(50, 100, 200, 300, 400, 500)
INDEX_BOTTOMS <- list(
  calc = c(0, 50, 100, 200, 300, 400),   # section 2.2, calculator form
  p37  = c(0, 51, 101, 201, 301, 401)    # section 2.3, page 37 form
)

# Unrounded index of a concentration that is already in the conversion unit
# (mg/m3 for carbon monoxide, ug/m3 for the rest). 'pollutant' is one name.
# form is "calc" (calculator form, not held) or "p37" (page 37 form).
index_of_conc <- function(conc, pollutant, form) {
  tops <- BAND_TOPS[[pollutant]]
  bottoms <- c(0, tops[1:5])
  # Band number: the first band whose upper edge is at or above the value.
  # left.open = TRUE puts a value exactly on an edge into the lower band.
  # A result of 7 means the value is above the top band's upper edge.
  band <- findInterval(conc, tops, left.open = TRUE) + 1L
  use <- pmin(band, 6L)                  # above the top: carry on the top line
  i_lo <- INDEX_BOTTOMS[[form]][use]
  i_hi <- INDEX_TOPS[use]
  c_lo <- bottoms[use]
  c_hi <- tops[use]
  out <- i_lo + (i_hi - i_lo) / (c_hi - c_lo) * (conc - c_lo)
  if (form == "p37") {
    # At or above the top band's upper edge the page 37 index is 500.
    out[!is.na(conc) & conc >= tops[6]] <- 500
  }
  # A negative value has no index.
  out[is.na(conc) | conc < 0] <- NA_real_
  out
}

# Unrounded index of a value as stored in the readings (ug/m3 for every
# pollutant, carbon monoxide included). held = TRUE replaces anything above
# 500 by 500 (only meaningful for the calculator form).
index_of_reading <- function(value, pollutant, form, held = FALSE) {
  conc <- if (pollutant == "co") value / 1000 else value
  out <- index_of_conc(conc, pollutant, form)
  if (held) out <- pmin(out, 500)
  out
}

# Concentration at which the calculator form reaches a given index on the
# top band's line (used for the scale figures of section 11).
conc_at_index_top_line <- function(target, pollutant) {
  tops <- BAND_TOPS[[pollutant]]
  c_lo <- tops[5]
  c_hi <- tops[6]
  i_lo <- INDEX_BOTTOMS$calc[6]
  i_hi <- INDEX_TOPS[6]
  c_lo + (target - i_lo) * (c_hi - c_lo) / (i_hi - i_lo)
}

# Section 11: the category of a whole number.
category_of <- function(x) {
  cut(x, breaks = c(-Inf, 50, 100, 200, 300, 400, Inf),
      labels = c("Good", "Satisfactory", "Moderate", "Poor", "Very Poor", "Severe"),
      right = TRUE)
}

# ---------------------------------------------------------------------------
# Section 1 and 3: finding, reading and cleaning one yearly file.
# ---------------------------------------------------------------------------
readings_file_for_year <- function(readings_dir, year) {
  hits <- list.files(readings_dir,
                     pattern = sprintf("^readings_%d(_.*)?\\.csv\\.gz$", year),
                     full.names = TRUE)
  if (length(hits) != 1) {
    stop(sprintf("expected one readings file for %d, found %d", year, length(hits)))
  }
  hits
}

# Day number (days since 1970-01-01) of an ISO date string.
day_number <- function(iso) as.integer(as.IDate(iso))

UNIT_FAULT_STATIONS <- c("site_1434", "site_1432", "kg_DL020", "kg_DL023")
UNIT_FAULT_END_DAY <- day_number("2026-06-29")

# Reads one file and applies the five cleaning steps of section 3, in order.
# Returns station_id, pollutant, value, day (calendar day of the reading's
# time) and hour (hour number counted from 1970-01-01 00:00 on the IST clock).
read_and_clean <- function(path) {
  dt <- fread(path, colClasses = c("character", "character", "character", "numeric"),
              showProgress = FALSE)
  setnames(dt, c("datetime_ist", "station_id", "pollutant", "value"))

  # Step 1: map each pollutant code to its pollutant (the codes in the files
  # are already the pollutant names; anything else is not a pollutant this
  # method uses) and read each time as an IST clock time. Times are parsed
  # once per distinct string. IST has no daylight saving, so counting hours
  # on the IST clock is exact.
  dt[, pollutant := tolower(trimws(pollutant))]
  dt <- dt[pollutant %chin% POLLUTANTS]
  stamps <- unique(dt$datetime_ist)
  ok <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$", stamps)
  if (!all(ok)) stop("unexpected time format in ", basename(path), ": ", stamps[!ok][1])
  stamp_day <- day_number(substr(stamps, 1, 10))
  stamp_hour <- stamp_day * 24L + as.integer(substr(stamps, 12, 13))
  pos <- chmatch(dt$datetime_ist, stamps)
  dt[, `:=`(day = stamp_day[pos], hour = stamp_hour[pos])]
  dt[, datetime_ist := NULL]

  # Step 2: carbon monoxide stored in milligrams at the two stations under
  # their four ids, for readings timed before 00:00 on 29 June 2026.
  dt[pollutant == "co" & station_id %chin% UNIT_FAULT_STATIONS & day < UNIT_FAULT_END_DAY,
     value := value * 1000]

  # Step 3: on a station-day with at least 6 carbon monoxide readings above 0
  # whose median is below 50, remove every carbon monoxide reading of that
  # station-day that is below 50.
  faulty <- dt[pollutant == "co" & !is.na(value) & value > 0,
               .(n = .N, med = median(value)), by = .(station_id, day)][n >= 6 & med < 50]
  if (nrow(faulty) > 0) {
    faulty[, flag := TRUE]
    dt[, flag := FALSE]
    dt[faulty, on = c("station_id", "day"), flag := i.flag]
    dt <- dt[!(flag & pollutant == "co" & !is.na(value) & value < 50)]
    dt[, flag := NULL]
  }

  # Step 4: keep a reading only if it is above 0 and below 1,000 (50,000 for
  # carbon monoxide).
  dt <- dt[!is.na(value) & value > 0 & value < fifelse(pollutant == "co", 50000, 1000)]

  # Step 5: each reading belongs to the hour in which it was taken. The hour
  # number above already ignores minutes and seconds, so it is the hour.
  dt[]
}
