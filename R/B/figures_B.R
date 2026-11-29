# Version B: the figures printed in the representation.
# Reads results/B/daily_city_figures.csv and the data files and writes
# results/B/figures.csv with one row (key, value) for every key listed in
# _for_version_B_keys.csv. Follows METHOD.md sections 9, 10 and 11.

script_dir <- local({
  args <- commandArgs(trailingOnly = FALSE)
  hit <- grep("^--file=", args, value = TRUE)
  if (length(hit) > 0) dirname(normalizePath(sub("^--file=", "", hit[1]), mustWork = TRUE))
  else normalizePath(file.path("R", "B"), mustWork = TRUE)
})
source(file.path(script_dir, "common_B.R"))

pkg_dir <- normalizePath(file.path(script_dir, "..", ".."), mustWork = TRUE)
data_dir <- file.path(pkg_dir, "data")
readings_dir <- file.path(data_dir, "readings")
out_dir <- file.path(pkg_dir, "results", "B")

keys <- fread(file.path(pkg_dir, "_for_version_B_keys.csv"), colClasses = "character")
daily <- fread(file.path(out_dir, "daily_city_figures.csv"))
daily[, date := as.IDate(date)]
bulletin <- fread(file.path(data_dir, "cpcb_bulletin_delhi_4pm.csv"),
                  colClasses = c(date = "character", bulletin = "numeric"))
bulletin[, date := as.IDate(date)]
cpcb_file <- fread(file.path(data_dir, "cpcb_daily_city_file_delhi_2021.csv"),
                   colClasses = c(date = "character", aqi = "numeric"))
cpcb_file[, date := as.IDate(date)]
caqm <- fread(file.path(data_dir, "caqm_recited_figures.csv"), colClasses = "character")
caqm[, date := as.IDate(date)]

# Every value is collected here under its key, as text.
values <- list()
put <- function(key, value) {
  if (length(value) != 1) stop("one value expected for ", key)
  values[[key]] <<- if (is.numeric(value)) {
    if (is.na(value)) NA_character_ else format(value, digits = 15, scientific = FALSE, trim = TRUE)
  } else {
    as.character(value)
  }
}

# ---------------------------------------------------------------------------
# One table with every calendar day from 1 January 2017 to 15 November 2026.
# ---------------------------------------------------------------------------
all_days <- data.table(date = as.IDate(seq(as.Date("2017-01-01"), as.Date("2026-11-15"), by = "day")))
tab <- merge(all_days, bulletin[, .(date, bulletin)], by = "date", all.x = TRUE)
tab <- merge(tab, daily[, .(date, usa_all, doc_calc_held, rec_calc_hour, doc_page37)],
             by = "date", all.x = TRUE)

# Section 10.1 and 10.2: the counted days, and the rounding before comparison.
tab[, counted := !is.na(bulletin) & !is.na(doc_calc_held) & !is.na(usa_all)]
tab[, formula_whole := round(doc_calc_held)]
tab[, usa_whole := round(usa_all)]

# Section 10.4: the periods.
in_period <- function(name) {
  d <- tab$date
  if (name == "all") return(rep(TRUE, length(d)))
  if (name == "since2022") return(d >= as.IDate("2022-10-01") & d <= as.IDate("2026-11-15"))
  if (name == "court") return(d >= as.IDate("2024-12-05") & d <= as.IDate("2025-02-16"))
  m <- regmatches(name, regexec("^year_([0-9]{4})$", name))[[1]]
  if (length(m) == 2) return(year(d) == as.integer(m[2]))
  stop("unknown period ", name)
}

# Section 10.3 and 10.5: count the counted days of a period on which a
# method's figure is above a line. The key number is the line plus one.
count_days <- function(period, key_line, method) {
  line <- key_line - 1
  sel <- tab$counted & in_period(period)
  b_up <- tab$bulletin > line
  f_up <- tab$formula_whole > line
  u_up <- tab$usa_whole > line
  hit <- switch(method,
    bulletin = b_up,
    usa = u_up,
    formula = f_up,
    formula_only = f_up & !b_up,
    bulletin_only = b_up & !f_up,
    stop("unknown method ", method))
  sum(sel & hit)
}

# ---------------------------------------------------------------------------
# Section 11: the scale and the two illustrations (calculator form, PM2.5,
# nothing rounded until printed).
# ---------------------------------------------------------------------------
calc <- function(conc, pol = "pm25") index_of_conc(conc, pol, "calc")
held <- function(conc, pol = "pm25") pmin(calc(conc, pol), 500)

put("scale_pm25_index_at_250", calc(250))
put("scale_pm25_conc_at_500", conc_at_index_top_line(500, "pm25"))
put("scale_pm25_382_held", held(382))
put("scale_pm25_3800_held", held(3800))
put("scale_pm25_381_above_500", as.integer(calc(381) > 500))
put("scale_pm10_index_at_430", calc(430, "pm10"))
put("scale_pm10_conc_at_500", conc_at_index_top_line(500, "pm10"))

ill1 <- c(rep(300, 20), rep(600, 4))
ill1_hourly <- held(ill1)
put("ill1_sum_conc", sum(ill1))
put("ill1_mean_conc", mean(ill1))
put("ill1_avg_first_index", round(calc(mean(ill1)), 1))
put("ill1_hour300_index", round(calc(300), 1))
put("ill1_hour600_index_held", held(600))
put("ill1_hourly_sum_1dp", sum(round(ill1_hourly, 1)))
put("ill1_hourly_mean_1dp", mean(round(ill1_hourly, 1)))
put("ill1_hourly_mean", round(mean(ill1_hourly)))
put("ill1_difference", abs(round(calc(mean(ill1))) - round(mean(ill1_hourly))))

ill2 <- c(rep(300, 20), rep(3800, 4))
put("ill2_hourly_mean", round(mean(held(ill2))))
put("ill2_sum_conc", sum(ill2))
put("ill2_mean_conc", round(mean(ill2), 1))

# ---------------------------------------------------------------------------
# Section 9: the Bawana example, PM2.5 at site_1560 in the 24 hours to 4 PM
# on 20 October 2026, after the cleaning of section 3.
# ---------------------------------------------------------------------------
r2026 <- read_and_clean(readings_file_for_year(readings_dir, 2026))
d20 <- day_number("2026-10-20")
win_first <- (d20 - 1L) * 24L + 16L          # hour starting 16:00 on 19 October
win_last <- d20 * 24L + 15L                  # hour starting 15:00 on 20 October
bw <- r2026[station_id == "site_1560" & pollutant == "pm25" & hour >= win_first & hour <= win_last,
            .(hval = mean(value)), by = hour]
setorder(bw, hour)
bw_mean <- mean(bw$hval)
bw_written <- round(index_of_conc(bw_mean, "pm25", "p37"))
bw_hourly_si <- index_of_conc(bw$hval, "pm25", "p37")    # kept unrounded (section 9)
bw_hourly_mean <- mean(bw_hourly_si)
put("bawana_hours", nrow(bw))
put("bawana_4pm_19oct_missing", as.integer(!(win_first %in% bw$hour)))
put("bawana_min", min(bw$hval))
put("bawana_max", max(bw$hval))
put("bawana_sum", sum(bw$hval))
put("bawana_mean", round(bw_mean, 2))
put("bawana_written_p37", bw_written)
put("bawana_written_category", as.character(category_of(bw_written)))
put("bawana_hourly_sum_p37", sum(bw_hourly_si))
put("bawana_hourly_mean_p37", bw_hourly_mean)
put("bawana_hourly_category", as.character(category_of(round(bw_hourly_mean))))
put("bawana_gap", abs(bw_written - round(bw_hourly_mean)))
rm(r2026)

# ---------------------------------------------------------------------------
# Section 10.6: days above 300 since 2018.
# ---------------------------------------------------------------------------
vp <- tab[counted & date >= as.IDate("2018-01-01") & date <= as.IDate("2026-11-15") & bulletin > 300]
put("vp_days_from2018", nrow(vp))
put("vp_days_formula_higher", sum(vp$formula_whole > vp$bulletin))

# ---------------------------------------------------------------------------
# Section 10: days and counts.
# ---------------------------------------------------------------------------
put("days_all_calendar", nrow(tab))
put("days_all_counted", sum(tab$counted))
put("days_all_left_out", nrow(tab) - sum(tab$counted))
put("days_since2022_counted", sum(tab$counted & in_period("since2022")))
put("days_court_counted", sum(tab$counted & in_period("court")))

# ---------------------------------------------------------------------------
# Section 11: December 2021 (rows of the 2021 file before any cleaning).
# ---------------------------------------------------------------------------
raw2021 <- fread(readings_file_for_year(readings_dir, 2021),
                 colClasses = c("character", "character", "character", "numeric"),
                 showProgress = FALSE)
setnames(raw2021, c("datetime_ist", "station_id", "pollutant", "value"))
raw2021[, month := substr(datetime_ist, 1, 7)]
dec_rows <- function(pol) raw2021[month == "2021-12" & pollutant == pol, .N]
put("dec2021_no2_readings", dec_rows("no2"))
put("dec2021_co_readings", dec_rows("co"))
put("dec2021_o3_readings", dec_rows("o3"))
put("dec2021_so2_readings", dec_rows("so2"))
put("octnov2021_co_o3_so2_readings",
    raw2021[month %chin% c("2021-10", "2021-11") & pollutant %chin% c("co", "o3", "so2"), .N])
rm(raw2021)

dec21 <- bulletin[date >= as.IDate("2021-12-01") & date <= as.IDate("2021-12-31") & !is.na(bulletin)]
put("dec2021_bulletin_301", sum(dec21$bulletin > 300))
put("dec2021_bulletin_401", sum(dec21$bulletin > 400))
put("dec2021_bulletin_451", sum(dec21$bulletin > 450))
dec_max <- max(dec21$bulletin)
put("dec2021_bulletin_max", dec_max)
# The key asks for the day of the month as a number from 1 to 31. If two
# days shared the highest figure, both numbers would be given, joined by ";".
put("dec2021_bulletin_max_day", paste(mday(dec21[bulletin == dec_max, date]), collapse = ";"))
put("y2021_bulletin_401_all_days",
    bulletin[year(date) == 2021 & !is.na(bulletin), sum(bulletin > 400)])
put("y2021_cpcb_file_401", cpcb_file[!is.na(aqi), sum(aqi > 400)])

# ---------------------------------------------------------------------------
# Section 11: the CAQM table.
# ---------------------------------------------------------------------------
grap_band <- function(x) findInterval(x, c(200, 300, 400, 450), left.open = TRUE) + 1L
cq <- caqm[tolower(trimws(comparable_with_4pm_bulletin)) == "yes"]
cq[, recited := as.numeric(recited_daily_or_4pm_figure)]
cq <- merge(cq, tab[, .(date, bulletin, doc_calc_held, formula_whole)], by = "date", all.x = TRUE)
put("caqm_comparable", nrow(cq))
put("caqm_equal_to_bulletin", sum(cq$recited == cq$bulletin, na.rm = TRUE))
# Section 11: the days on which the written formula is higher or lower than
# the bulletin are counted with the written formula unrounded, as
# doc_calc_held stands in the daily file.
put("caqm_written_higher", sum(cq$doc_calc_held > cq$bulletin, na.rm = TRUE))
put("caqm_written_lower", sum(cq$doc_calc_held < cq$bulletin, na.rm = TRUE))
# Section 11: the GRAP band comparison uses the written formula rounded to a
# whole number with round().
put("caqm_higher_grap_band",
    sum(grap_band(cq$formula_whole) > grap_band(cq$bulletin), na.rm = TRUE))
caqm_gaps <- cq[is.na(bulletin) | is.na(formula_whole) | is.na(recited), date]
if (length(caqm_gaps) > 0) message("CAQM rows with a missing figure: ", paste(caqm_gaps, collapse = ", "))

# ---------------------------------------------------------------------------
# Keys built from their names: per-day figures, period counts, year counts.
# ---------------------------------------------------------------------------
day_value <- function(kind, d) {
  row <- tab[date == as.IDate(d)]
  if (nrow(row) != 1) return(NA_real_)
  switch(kind,
    bulletin = row$bulletin,
    written_calc = row$doc_calc_held,
    hourly_calc = row$rec_calc_hour,
    written_p37 = row$doc_page37)
}

for (k in keys$key) {
  if (!is.null(values[[k]])) next
  m <- regmatches(k, regexec("^(bulletin|written_calc|hourly_calc|written_p37)_([0-9]{4}-[0-9]{2}-[0-9]{2})$", k))[[1]]
  if (length(m) == 3) {
    put(k, day_value(m[2], m[3]))
    next
  }
  m <- regmatches(k, regexec("^count_(all|since2022|court)_([0-9]+)_(bulletin_only|formula_only|bulletin|usa|formula)$", k))[[1]]
  if (length(m) == 4) {
    put(k, count_days(m[2], as.integer(m[3]), m[4]))
    next
  }
  m <- regmatches(k, regexec("^(year_[0-9]{4})_([0-9]+)_(bulletin_only|formula_only|bulletin|usa|formula)$", k))[[1]]
  if (length(m) == 4) {
    put(k, count_days(m[2], as.integer(m[3]), m[4]))
    next
  }
}

# ---------------------------------------------------------------------------
# Write every key in the order of the key list, and say which have no value.
# ---------------------------------------------------------------------------
key_list <- keys$key
value_list <- rep(NA_character_, length(key_list))
for (i in seq_along(key_list)) {
  v <- values[[key_list[i]]]
  if (!is.null(v)) value_list[i] <- v
}
# data.table() treats an argument called 'key' as a sort key, so the column
# is named afterwards.
out <- data.table(k = key_list, value = value_list)
setnames(out, "k", "key")
missing <- key_list[is.na(value_list)]
fwrite(out, file.path(out_dir, "figures.csv"), na = "")
message(sprintf("wrote figures.csv: %d keys, %d with a value", nrow(out), sum(!is.na(out$value))))
if (length(missing) > 0) message("keys without a value: ", paste(missing, collapse = ", "))
