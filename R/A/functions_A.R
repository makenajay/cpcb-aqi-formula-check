# functions_A.R
# Version A of the calculation. It follows, step by step, the R code with which the figures in the
# representation were first worked out, rewritten here so that it reads only the files in data/ and needs
# nothing but the R packages data.table and lubridate.
#
# Every step is described in METHOD.md. The comments below give the METHOD.md section for each step.

suppressPackageStartupMessages({ library(data.table); library(lubridate) })
TZ <- "Asia/Kolkata"

# ---------------------------------------------------------------------------------------------------------
# METHOD.md section 2. CPCB's breakpoints. One row per band: concentration from Clo to Chi gives index from
# Ilo to Ihi. CO is in mg/m3; every other pollutant is in micrograms per cubic metre.
# ---------------------------------------------------------------------------------------------------------
.bands <- function(C, I = c(0, 50, 100, 200, 300, 400, 500)) {
  data.frame(Clo = C[-length(C)], Chi = C[-1], Ihi = I[-1])
}
BREAKPOINTS <- list(
  PM2.5 = .bands(c(0, 30, 60, 90, 120, 250, 380)),
  PM10  = .bands(c(0, 50, 100, 250, 350, 430, 510)),
  NO2   = .bands(c(0, 40, 80, 180, 280, 400, 500)),
  SO2   = .bands(c(0, 40, 80, 380, 800, 1600, 2000)),
  CO    = .bands(c(0, 1, 2, 10, 17, 34, 50)),
  Ozone = .bands(c(0, 50, 100, 168, 208, 748, 1000))
)
POLLUTANT_NAME <- c(pm25 = "PM2.5", pm10 = "PM10", no2 = "NO2", so2 = "SO2", co = "CO", o3 = "Ozone")
PM <- c("PM2.5", "PM10")
POL_24H <- c("PM2.5", "PM10", "NO2", "SO2")   # averaged over 24 hours
POL_8H  <- c("CO", "Ozone")                    # 8-hour averages
QC_TOP  <- c(PM2.5 = 1000, PM10 = 1000, NO2 = 1000, SO2 = 1000, CO = 50000, Ozone = 1000)
to_index_unit <- function(pol, x) if (pol == "CO") x / 1000 else x

# Which band a concentration falls in: the first band whose upper edge is at or above it. Above the top
# edge, the top band.
.band_of <- function(bp, x) pmin(findInterval(x, bp$Chi, left.open = TRUE) + 1L, nrow(bp))

# The calculator form (METHOD.md 2.2): index bands start at 0, 50, 100, 200, 300, 400; above the top edge
# the top straight line carries on. hold = TRUE holds the result at 500. The result is rounded.
si_calc <- function(pol, x, hold = TRUE, digits = 0) {
  bp <- BREAKPOINTS[[pol]]
  out <- rep(NA_real_, length(x))
  ok <- !is.na(x) & x >= 0
  if (!any(ok)) return(out)
  ilo <- c(0, bp$Ihi[-nrow(bp)])
  b <- .band_of(bp, x[ok])
  v <- ilo[b] + (bp$Ihi[b] - ilo[b]) / (bp$Chi[b] - bp$Clo[b]) * (x[ok] - bp$Clo[b])
  if (hold) v <- pmin(v, 500)
  out[ok] <- if (is.na(digits)) v else round(v, digits)
  out
}

# The page 37 form (METHOD.md 2.3): index bands start at 0, 51, 101, 201, 301, 401; at or above the top
# edge the index is 500. The result is rounded.
si_p37 <- function(pol, x, digits = 0) {
  bp <- BREAKPOINTS[[pol]]
  out <- rep(NA_real_, length(x))
  ok <- !is.na(x) & x >= 0
  if (!any(ok)) return(out)
  ilo <- c(0, 51, 101, 201, 301, 401)
  xx <- x[ok]
  b <- .band_of(bp, xx)
  v <- ilo[b] + (bp$Ihi[b] - ilo[b]) / (bp$Chi[b] - bp$Clo[b]) * (xx - bp$Clo[b])
  v[xx >= bp$Chi[nrow(bp)]] <- 500
  out[ok] <- if (is.na(digits)) v else round(v, digits)
  out
}

# ---------------------------------------------------------------------------------------------------------
# METHOD.md section 3. Reading and cleaning the hourly readings.
# ---------------------------------------------------------------------------------------------------------
CO_LABEL_FIX_STATIONS <- c("site_1434", "site_1432", "kg_DL020", "kg_DL023")   # Wazirpur, Sonia Vihar
CO_LABEL_FIX_UNTIL <- as.POSIXct("2026-06-29 00:00:00", tz = TZ)
BAWANA_ID <- "site_1560"   # "Bawana, Delhi - DPCC" in data/readings/readings_2026_to_2026-11-15.stations.csv

read_readings <- function(path, from = NULL) {
  d <- fread(path, colClasses = list(character = c("datetime_ist", "station_id", "pollutant"), numeric = "value"))
  d[, dt := as.POSIXct(datetime_ist, format = "%Y-%m-%d %H:%M:%S", tz = TZ)]
  if (anyNA(d$dt)) stop("unreadable time in ", path)
  d[, pollutant := unname(POLLUTANT_NAME[pollutant])]
  # 3.2: CO at two stations was stored in mg/m3 under a ug/m3 label until 29 June 2026
  fix <- d$pollutant == "CO" & d$station_id %in% CO_LABEL_FIX_STATIONS & d$dt < CO_LABEL_FIX_UNTIL
  d[fix, value := value * 1000]
  # 3.3: on any station-day with at least 6 CO readings and a median below 50, the CO readings below 50
  # are set aside
  co <- d[pollutant == "CO" & value > 0]
  co[, day := as.Date(dt, tz = TZ)]
  bad <- co[, .(n = .N, med = median(value)), by = .(station_id, day)][n >= 6 & med < 50]
  if (nrow(bad)) {
    d[, day := as.Date(dt, tz = TZ)]
    d <- d[!(pollutant == "CO" & value < 50 & paste(station_id, day) %chin% paste(bad$station_id, bad$day))]
    d[, day := NULL]
  }
  # 3.4: keep values above 0 and below the top of the range
  d <- d[value > 0 & value < QC_TOP[pollutant]]
  d[, hour := floor_date(dt, "hour")]
  if (!is.null(from)) d <- d[hour >= as.POSIXct(from, tz = TZ)]
  d[, .(station_id, pollutant, hour, value)]
}

# 3.5: the readings for the run of year Y: the whole file for year Y, and from the file for the year before
# only the readings from 00:00 on 31 December of that year (each file cleaned on its own first).
READINGS_FILE <- function(y, dir) {
  f <- if (y == 2016) "readings_2016_from_dec31.csv.gz" else if (y == 2026) "readings_2026_to_2026-11-15.csv.gz" else sprintf("readings_%d.csv.gz", y)
  file.path(dir, f)
}
load_run_year <- function(y, dir) {
  h <- read_readings(READINGS_FILE(y, dir))
  hp <- read_readings(READINGS_FILE(y - 1, dir), from = sprintf("%d-12-31 00:00:00", y - 1))
  rbind(hp, h)
}

# ---------------------------------------------------------------------------------------------------------
# METHOD.md section 4. The 8-hour averages of CO and ozone.
# ---------------------------------------------------------------------------------------------------------
grid_8h <- function(d, pol) {
  s <- d[pollutant == pol]
  if (!nrow(s)) return(NULL)
  hrs <- seq(min(s$hour), max(s$hour), by = "hour")
  hv <- s[, .(value = mean(value)), by = .(station_id, hour)]
  g <- CJ(station_id = unique(s$station_id), hour = hrs)
  g <- merge(g, hv, by = c("station_id", "hour"), all.x = TRUE)
  setorder(g, station_id, hour)
  g[, roll8 := frollmean(value, 8, align = "right", na.rm = TRUE), by = station_id]
  g[, n8 := frollsum(as.integer(!is.na(value)), 8, align = "right"), by = station_id]
  g[is.na(n8) | n8 < 6, roll8 := NA_real_]
  g[, .(station_id, hour, roll8)]
}

# ---------------------------------------------------------------------------------------------------------
# METHOD.md sections 5 to 8. One day's figures.
# ---------------------------------------------------------------------------------------------------------
window_of <- function(day) {
  we <- as.POSIXct(paste(day, "16:00:00"), tz = TZ)
  list(ws = we - hours(24), we = we)
}

# 5: each station's value for each pollutant in the documented order (24-hour mean; for CO and ozone the
# highest 8-hour average whose 8 hours lie inside the window). At least 16 hours of readings are needed.
station_values <- function(w, g8, ws, we) {
  v24 <- w[pollutant %in% POL_24H, .(n_hours = uniqueN(hour), value = mean(value)),
           by = .(station_id, pollutant)][n_hours >= 16, .(station_id, pollutant, value)]
  out <- list(v24)
  for (pol in POL_8H) {
    g <- g8[[pol]]
    if (is.null(g)) next
    m <- g[hour >= ws + hours(7) & hour < we & !is.na(roll8)]
    if (!nrow(m)) next   # no valid 8-hour average in the window, so this pollutant has no station value
    m <- m[, .(value = max(roll8)), by = station_id]
    n <- w[pollutant == pol, .(n_hours = uniqueN(hour)), by = station_id][n_hours >= 16]
    m <- m[station_id %in% n$station_id]
    if (nrow(m)) out[[pol]] <- m[, .(station_id, pollutant = pol, value)]
  }
  rbindlist(out, use.names = TRUE)
}

# 6: each station's sub-indices in the hour-by-hour order. siform is the conversion applied to each hour.
station_hourly <- function(w, g8, we, siform) {
  h24 <- w[pollutant %in% POL_24H, .(value = mean(value)), by = .(station_id, pollutant, hour)]
  out <- list()
  if (nrow(h24)) {
    h24[, si := siform(pollutant[1], value), by = pollutant]
    out[[1]] <- h24[, .(n_hours = uniqueN(hour), si = round(mean(si))), by = .(station_id, pollutant)][
      n_hours >= 16, .(station_id, pollutant, si)]
  }
  for (pol in POL_8H) {
    g <- g8[[pol]]
    if (is.null(g)) next
    m <- g[hour == we - hours(1) & !is.na(roll8)]
    n <- w[pollutant == pol, .(n_hours = uniqueN(hour)), by = station_id][n_hours >= 16]
    m <- m[station_id %in% n$station_id]
    if (nrow(m)) out[[pol]] <- m[, .(station_id, pollutant = pol, si = siform(pol, to_index_unit(pol, roll8)))]
  }
  rbindlist(out, use.names = TRUE)
}

# 7: a station's figure is its highest sub-index, if it has sub-indices for at least three pollutants and
# one of them is PM2.5 or PM10. The city's figure is the mean of the station figures.
city_from_si <- function(s) {
  s <- s[!is.na(si)]
  if (!nrow(s)) return(list(n = 0L, fig = NA_real_))
  st <- s[, .(ok = .N >= 3 && any(pollutant %in% PM), fig = max(si)), by = station_id][ok == TRUE]
  if (!nrow(st)) return(list(n = 0L, fig = NA_real_))
  list(n = nrow(st), fig = mean(st$fig))
}

day_figures <- function(h, g8, day) {
  b <- window_of(day)
  if (max(h$hour) < b$we - hours(1)) return(NULL)
  w <- h[hour >= b$ws & hour < b$we]
  vals <- station_values(w, g8, b$ws, b$we)
  if (!nrow(vals)) return(NULL)
  conv <- function(siform) {
    v <- copy(vals)
    v[, si := siform(pollutant[1], to_index_unit(pollutant[1], value)), by = pollutant]
    v
  }
  # 8: the USA method on India's index: each pollutant's highest station value, converted once (calculator
  # form, held at 500); the city figure is the highest of these.
  u <- vals[, .(value = max(value)), by = pollutant]
  u[, si := si_calc(pollutant[1], to_index_unit(pollutant[1], value)), by = pollutant]
  usa <- if (any(!is.na(u$si))) max(u$si, na.rm = TRUE) else NA_real_
  row <- data.table(date = as.Date(day), n_pm_stations = uniqueN(vals[pollutant %in% PM, station_id]), usa_all = usa)
  # the written formula and the hour-by-hour calculation
  dh <- city_from_si(conv(si_p37))
  rh <- city_from_si(station_hourly(w, g8, b$we, si_p37))
  if (dh$n > 0 && rh$n > 0) {
    dc <- city_from_si(conv(si_calc))
    rc <- city_from_si(station_hourly(w, g8, b$we, si_calc))
    row[, `:=`(n_doc_page37 = dh$n, doc_page37 = dh$fig, n_rec_page37 = rh$n, rec_page37 = rh$fig,
               n_doc_calc = dc$n, doc_calc_held = dc$fig, n_rec_calc = rc$n, rec_calc_hour = rc$fig)]
  }
  row
}

run_year <- function(y, dir, last_day = NULL) {
  h <- load_run_year(y, dir)
  g8 <- setNames(lapply(POL_8H, grid_8h, d = h), POL_8H)
  end <- min(as.Date(sprintf("%d-12-31", y)), as.Date(max(h$hour), tz = TZ))
  if (!is.null(last_day)) end <- min(end, as.Date(last_day))
  days <- seq(as.Date(sprintf("%d-01-01", y)), end, by = "day")
  rbindlist(lapply(days, function(dd) day_figures(h, g8, dd)), fill = TRUE)
}
