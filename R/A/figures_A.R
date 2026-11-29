#!/usr/bin/env Rscript
# figures_A.R: version A, step 2. Works out every figure listed in data/letter_figures.csv from
# results/A/daily_city_figures.csv and the other files in data/, as METHOD.md sections 9 to 11 define them.
#
#   Rscript R/A/figures_A.R            (run from the top folder of the package, after run_A.R)
#
# Writes results/A/figures.csv with one row per key: key, value. Values are unrounded unless METHOD.md says
# otherwise; verify.R rounds each to the decimals the letter prints.
args <- commandArgs(FALSE)
here <- dirname(normalizePath(sub("^--file=", "", args[grep("^--file=", args)])))
source(file.path(here, "functions_A.R"))
root <- normalizePath(file.path(here, "..", ".."))
DATA <- file.path(root, "data")
OUT <- file.path(root, "results", "A")

fig <- list()
put <- function(key, value) fig[[key]] <<- value

# ---- the daily figures and the bulletin ----------------------------------------------------------------------
daily <- fread(file.path(OUT, "daily_city_figures.csv"))
daily[, date := as.IDate(date)]
bul <- fread(file.path(DATA, "cpcb_bulletin_delhi_4pm.csv"), colClasses = list(character = "date"))
bul[, date := as.IDate(date)]
all_days <- data.table(date = seq(as.IDate("2017-01-01"), as.IDate("2026-11-15"), by = "day"))
m <- merge(all_days, bul[, .(date, bulletin)], by = "date", all.x = TRUE)
m <- merge(m, daily, by = "date", all.x = TRUE)
m[, counted := !is.na(bulletin) & !is.na(doc_calc_held) & !is.na(usa_all)]
m[, doc := round(doc_calc_held)]
m[, usa := round(usa_all)]

# ---- METHOD.md section 10: the counts ------------------------------------------------------------------------
LINES <- c(`301` = 300, `401` = 400, `451` = 450, `351` = 350)
count_block <- function(w, prefix, lines, with_usa = TRUE) {
  for (ln in lines) {
    lo <- LINES[[ln]]
    b <- w$bulletin > lo; f <- w$doc > lo
    put(sprintf("%s_%s_bulletin", prefix, ln), sum(b))
    put(sprintf("%s_%s_formula", prefix, ln), sum(f))
    if (with_usa) put(sprintf("%s_%s_usa", prefix, ln), sum(w$usa > lo))
    put(sprintf("%s_%s_formula_only", prefix, ln), sum(f & !b))
    put(sprintf("%s_%s_bulletin_only", prefix, ln), sum(b & !f))
  }
}
cm <- m[counted == TRUE]
put("days_all_calendar", nrow(m))
put("days_all_counted", nrow(cm))
put("days_all_left_out", nrow(m) - nrow(cm))
count_block(cm, "count_all", c("301", "401", "451"))
s22 <- cm[date >= as.IDate("2022-10-01")]
put("days_since2022_counted", nrow(s22))
count_block(s22, "count_since2022", c("301", "401", "451"))
ct <- cm[date >= as.IDate("2024-12-05") & date <= as.IDate("2025-02-16")]
put("days_court_counted", nrow(ct))
count_block(ct, "count_court", c("351", "401", "451"))
for (y in 2017:2026) count_block(cm[year(date) == y], sprintf("year_%d", y), c("301", "401", "451"))
vp <- cm[date >= as.IDate("2018-01-01") & bulletin > 300]
put("vp_days_from2018", nrow(vp))
put("vp_days_formula_higher", sum(vp$doc > vp$bulletin))

# ---- daily values quoted in the letter ---------------------------------------------------------------------
for (d in as.character(m$date)) {
  r <- m[date == as.IDate(d)]
  put(paste0("bulletin_", d), r$bulletin)
  put(paste0("written_calc_", d), r$doc_calc_held)
  put(paste0("hourly_calc_", d), r$rec_calc_hour)
  put(paste0("written_p37_", d), r$doc_page37)
}

# ---- METHOD.md section 11: the scale and the two illustrations ---------------------------------------------
calc <- function(x, hold = FALSE) si_calc("PM2.5", x, hold = hold, digits = NA)
conc_at_500 <- function(pol) { bp <- BREAKPOINTS[[pol]]; n <- nrow(bp); bp$Clo[n] + (500 - 400) * (bp$Chi[n] - bp$Clo[n]) / 100 }
put("scale_pm25_index_at_250", calc(250))
put("scale_pm25_conc_at_500", conc_at_500("PM2.5"))
put("scale_pm25_382_held", calc(382, hold = TRUE))
put("scale_pm25_3800_held", calc(3800, hold = TRUE))
put("scale_pm25_381_above_500", as.integer(calc(381) > 500))
put("scale_pm10_index_at_430", si_calc("PM10", 430, hold = FALSE, digits = NA))
put("scale_pm10_conc_at_500", conc_at_500("PM10"))
h1 <- c(rep(300, 20), rep(600, 4))
h2 <- c(rep(300, 20), rep(3800, 4))
put("ill1_sum_conc", sum(h1))
put("ill1_mean_conc", mean(h1))
put("ill1_avg_first_index", calc(mean(h1)))
put("ill1_hour300_index", calc(300))
put("ill1_hour600_index_held", calc(600, hold = TRUE))
put("ill1_hourly_sum_1dp", sum(round(calc(h1, hold = TRUE), 1)))
put("ill1_hourly_mean_1dp", mean(round(calc(h1, hold = TRUE), 1)))
put("ill1_hourly_mean", mean(calc(h1, hold = TRUE)))
put("ill1_difference", round(calc(mean(h1))) - round(mean(calc(h1, hold = TRUE))))
put("ill2_hourly_mean", mean(calc(h2, hold = TRUE)))
put("ill2_sum_conc", sum(h2))
put("ill2_mean_conc", mean(h2))

# ---- METHOD.md section 9: Bawana, 20 October 2026 ------------------------------------------------------------
cat_of <- function(x) cut(x, c(-Inf, 50, 100, 200, 300, 400, Inf),
                          labels = c("Good", "Satisfactory", "Moderate", "Poor", "Very Poor", "Severe"))
h26 <- read_readings(READINGS_FILE(2026, file.path(DATA, "readings")))
bw <- window_of(as.Date("2026-10-20"))
x <- h26[station_id == BAWANA_ID & pollutant == "PM2.5" & hour >= bw$ws & hour < bw$we, .(value = mean(value)), by = hour]
put("bawana_hours", nrow(x))
put("bawana_4pm_19oct_missing", as.integer(!(bw$ws %in% x$hour)))
put("bawana_min", min(x$value))
put("bawana_max", max(x$value))
put("bawana_sum", sum(x$value))
put("bawana_mean", mean(x$value))
wp <- si_p37("PM2.5", mean(x$value), digits = NA)
hp <- si_p37("PM2.5", x$value, digits = NA)
put("bawana_written_p37", wp)
put("bawana_written_category", as.character(cat_of(round(wp))))
put("bawana_hourly_sum_p37", sum(hp))
put("bawana_hourly_mean_p37", mean(hp))
put("bawana_hourly_category", as.character(cat_of(round(mean(hp)))))
put("bawana_gap", round(wp) - round(mean(hp)))

# ---- METHOD.md section 11: December 2021 ---------------------------------------------------------------------
raw21 <- fread(file.path(DATA, "readings", "readings_2021.csv.gz"), colClasses = list(character = c("datetime_ist", "pollutant")))
raw21[, ym := substr(datetime_ist, 1, 7)]
dec <- raw21[ym == "2021-12"]
put("dec2021_no2_readings", dec[pollutant == "no2", .N])
put("dec2021_co_readings", dec[pollutant == "co", .N])
put("dec2021_o3_readings", dec[pollutant == "o3", .N])
put("dec2021_so2_readings", dec[pollutant == "so2", .N])
put("octnov2021_co_o3_so2_readings", raw21[ym %in% c("2021-10", "2021-11") & pollutant %in% c("co", "o3", "so2"), .N])
b21 <- m[year(date) == 2021 & !is.na(bulletin)]
d21 <- b21[month(date) == 12]
put("dec2021_bulletin_301", sum(d21$bulletin > 300))
put("dec2021_bulletin_401", sum(d21$bulletin > 400))
put("dec2021_bulletin_451", sum(d21$bulletin > 450))
put("dec2021_bulletin_max", max(d21$bulletin))
put("dec2021_bulletin_max_day", mday(d21$date[which.max(d21$bulletin)]))
put("y2021_bulletin_401_all_days", sum(b21$bulletin > 400))
f21 <- fread(file.path(DATA, "cpcb_daily_city_file_delhi_2021.csv"))
put("y2021_cpcb_file_401", sum(f21$aqi > 400, na.rm = TRUE))

# ---- METHOD.md section 11: the CAQM table ----------------------------------------------------------------------
cq <- fread(file.path(DATA, "caqm_recited_figures.csv"), colClasses = list(character = "date"))
cq[, date := as.IDate(date)]
cq <- merge(cq, m[, .(date, bulletin, doc, doc_calc_held)], by = "date", all.x = TRUE)
cc <- cq[comparable_with_4pm_bulletin == "yes"]
band <- function(x) findInterval(x, c(200, 300, 400, 450), left.open = TRUE)
put("caqm_comparable", nrow(cc))
put("caqm_equal_to_bulletin", sum(cc$recited_daily_or_4pm_figure == cc$bulletin))
# higher and lower compare the unrounded written formula; the GRAP band uses the whole number (METHOD.md s. 11)
put("caqm_written_higher", sum(cc$doc_calc_held > cc$bulletin))
put("caqm_written_lower", sum(cc$doc_calc_held < cc$bulletin))
put("caqm_higher_grap_band", sum(band(cc$doc) > band(cc$bulletin)))

# ---- write only the keys the register lists ----------------------------------------------------------------
reg <- fread(file.path(DATA, "letter_figures.csv"))
keys <- unique(reg$key)
miss <- setdiff(keys, names(fig))
if (length(miss)) stop("keys not computed: ", paste(miss, collapse = ", "))
val <- vapply(keys, function(k) { v <- fig[[k]]; if (length(v) != 1 || is.na(v)) NA_character_ else as.character(v) }, "")
out <- data.table(k = keys, value = unname(val))   # data.table(key = ...) would set a sort key, so rename after
setnames(out, "k", "key")
fwrite(out, file.path(OUT, "figures.csv"))
cat("[A] wrote results/A/figures.csv:", length(keys), "keys\n")
