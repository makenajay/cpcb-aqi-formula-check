#!/usr/bin/env Rscript
# make_readings_extract.R
#
# How each file in data/readings/ was made from the hourly source file it names.
# This script is published so that anyone holding the same source file can rebuild the extract
# and check it byte for byte against SHA256SUMS at the top of the package.
#
# Usage:
#   Rscript R/tools/make_readings_extract.R <source.csv> <output.csv.gz> [--from "YYYY-MM-DD HH:MM:SS"]
#
# What it keeps, and nothing else:
#   * rows for the six pollutants of the index that the Delhi monitors report: pm25, pm10, no2, so2, co, o3
#     (ammonia and lead are not in the source files);
#   * rows whose unit label is exactly "ug/m3" (a row with any other label is left out and counted);
#   * rows whose time stamp can be read (a row whose time cannot be read is left out and counted);
#   * rows whose value is a number;
#   * with --from, only rows at or after that time (used for the one day taken from the 2016 file).
# What it writes, one row per reading:
#   datetime_ist  the time stamp as printed in the source file, read as India Standard Time and written as
#                 YYYY-MM-DD HH:MM:SS (the hour the reading belongs to, as the source labels it)
#   station_id    the source's identifier for the monitoring station
#   pollutant     pm25, pm10, no2, so2, co or o3
#   value         the reading exactly as the source gives it, in micrograms per cubic metre
# It does not remove zero, negative or very large values, does not correct any unit, and does not average
# anything. Those steps are part of the calculation and are done, in the open, by each version's code.
# The station names are written to a separate file, <output>.stations.csv.
suppressPackageStartupMessages({ library(data.table) })

a <- commandArgs(trailingOnly = TRUE)
if (length(a) < 2) stop("usage: make_readings_extract.R <source.csv> <output.csv.gz> [--from TIME]")
src <- a[1]; out <- a[2]
from <- NA_character_
i <- match("--from", a); if (!is.na(i)) from <- a[i + 1]

# The source files print time stamps as "YYYY-MM-DD HH:MM:SS". A few older rows print a long form
# ("Jan 05, 2026 01:00:00 PM" or "Monday, January 05, 2026 01:00:00 PM"), and a midnight stamp can be
# printed as a bare date. All are read as India Standard Time.
read_time <- function(x) {
  x <- trimws(gsub("\\s+IST$", "", gsub(" at ", " ", as.character(x))))
  out <- as.POSIXct(x, format = "%Y-%m-%d %H:%M:%S", tz = "Asia/Kolkata")
  miss <- is.na(out) & !is.na(x) & nzchar(x)
  if (any(miss)) {
    out[miss] <- lubridate::parse_date_time(x[miss],
      orders = c("Y-m-d H:M:S", "Y-m-d H:M", "Y-m-d", "b d, Y I:M:S p", "A, B d, Y I:M:S p"),
      tz = "Asia/Kolkata", quiet = TRUE)
  }
  out
}

d <- fread(src, select = c("date", "location_id", "pollutant", "value", "unit", "station_name"),
           colClasses = list(character = c("date", "location_id", "pollutant", "unit", "station_name", "value")))
n0 <- nrow(d)
d <- d[pollutant %in% c("pm25", "pm10", "no2", "so2", "co", "o3")]
n_pol <- nrow(d)
n_unit_other <- d[unit != "ug/m3", .N]
d <- d[unit == "ug/m3"]
d[, value := suppressWarnings(as.numeric(value))]
n_nonnum <- d[is.na(value), .N]
d <- d[!is.na(value)]
d[, t := read_time(date)]
n_badtime <- d[is.na(t), .N]
d <- d[!is.na(t)]
if (!is.na(from)) d <- d[t >= as.POSIXct(from, tz = "Asia/Kolkata")]
d[, datetime_ist := format(t, "%Y-%m-%d %H:%M:%S", tz = "Asia/Kolkata")]

st <- d[, .(first_seen = min(datetime_ist), last_seen = max(datetime_ist)), by = .(station_id = location_id, station_name)]
setorder(st, station_id, first_seen)
o <- d[, .(datetime_ist, station_id = location_id, pollutant, value)]
fwrite(o, out, compress = "gzip")
fwrite(st, sub("\\.csv\\.gz$", ".stations.csv", out))
cat(sprintf("%s: %d source rows; %d for the six pollutants; left out: %d with another unit label, %d not a number, %d unreadable time%s; written %d rows, %d stations\n",
            basename(src), n0, n_pol, n_unit_other, n_nonnum, n_badtime,
            if (is.na(from)) "" else sprintf("; kept only rows from %s", from), nrow(o), uniqueN(o$station_id)))
