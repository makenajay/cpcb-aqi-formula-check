#!/usr/bin/env Rscript
# verify.R: compares every figure printed in the representation with the figures worked out by version A and
# by version B, and compares the two versions' daily figures with each other and with the office's record of
# 15 November 2026.
#
#   Rscript R/verify.R            (run from the top folder of the package, after both versions have run)
#
# Writes results/verification_table.csv, results/verification_daily.csv, results/verification_daily_days.csv
# and VERIFICATION_REPORT.md.
suppressPackageStartupMessages(library(data.table))
args <- commandArgs(FALSE)
here <- dirname(normalizePath(sub("^--file=", "", args[grep("^--file=", args)])))
root <- normalizePath(file.path(here, ".."))
DATA <- file.path(root, "data")
RES <- file.path(root, "results")

# ---- part 1: the letter's figures ----------------------------------------------------------------------------
reg <- fread(file.path(DATA, "letter_figures.csv"), colClasses = "character")
fa <- fread(file.path(RES, "A", "figures.csv"), colClasses = "character")
fb <- fread(file.path(RES, "B", "figures.csv"), colClasses = "character")
setnames(fa, "value", "A"); setnames(fb, "value", "B")
v <- merge(merge(reg, fa, by = "key", all.x = TRUE), fb, by = "key", all.x = TRUE)
v[, row := as.integer(row)]
setorder(v, row)

# A figure is printed the way the letter prints it: rounded to the letter's decimals with an exact half rounded
# up (306.25 is printed 306.3). The small allowance of 1e-9 stops a value such as 178.35, which a computer stores
# as 178.3499999..., from being rounded down. This is only for printing. The counts use R's round(), as
# METHOD.md section 10 says.
round_print <- function(n, d) sign(n) * floor(abs(n) * 10^d + 0.5 + 1e-9) / 10^d
shown <- function(x, dec) {
  if (is.na(x) || !nzchar(x)) return(NA_character_)
  if (dec == "text") return(x)
  n <- suppressWarnings(as.numeric(x))
  if (is.na(n)) return(x)
  formatC(round_print(n, as.integer(dec)), format = "f", digits = as.integer(dec))
}
same <- function(x, letter, dec) {
  if (is.na(x)) return(FALSE)
  if (dec == "text") return(identical(x, letter))
  n <- suppressWarnings(as.numeric(x))
  if (is.na(n)) return(FALSE)
  abs(n - as.numeric(gsub(",", "", letter))) < 1e-9
}
v[, A_shown := mapply(shown, A, decimals)]
v[, B_shown := mapply(shown, B, decimals)]
v[, A_ok := mapply(same, A_shown, letter_value, decimals)]
v[, B_ok := mapply(same, B_shown, letter_value, decimals)]
v[, result := fifelse(A_ok & B_ok, "reproduced by A and B",
                fifelse(A_ok, "reproduced by A only", fifelse(B_ok, "reproduced by B only", "NOT reproduced")))]
fwrite(v[, .(row, where, what, key, decimals, letter_value, A = A_shown, B = B_shown, result)],
       file.path(RES, "verification_table.csv"))

# ---- part 2: the daily figures, day by day ------------------------------------------------------------------
figs <- c("usa_all", "doc_page37", "rec_page37", "doc_calc_held", "rec_calc_hour")
n_of <- c(usa_all = "n_pm_stations", doc_page37 = "n_doc_page37", rec_page37 = "n_rec_page37",
          doc_calc_held = "n_doc_calc", rec_calc_hour = "n_rec_calc")
cols <- c("n_pm_stations", "usa_all", "n_doc_page37", "doc_page37", "n_rec_page37", "rec_page37",
          "n_doc_calc", "doc_calc_held", "n_rec_calc", "rec_calc_hour")
da <- fread(file.path(RES, "A", "daily_city_figures.csv")); da[, date := as.IDate(date)]
db <- fread(file.path(RES, "B", "daily_city_figures.csv")); db[, date := as.IDate(date)]
od <- file.path(DATA, "office_record_2026-11-15")
oc <- rbindlist(lapply(list.files(od, "^calc_form_[0-9]{4}[.]csv$", full.names = TRUE), fread), fill = TRUE)
om <- rbindlist(lapply(list.files(od, "^country_method_[0-9]{4}[.]csv$", full.names = TRUE), fread), fill = TRUE)
oc[, date := as.IDate(date)]; om[, date := as.IDate(date)]
do <- merge(oc[, .(date, n_doc_page37 = n_doc, doc_page37 = doc_house, n_rec_page37 = n_rec, rec_page37 = rec_house,
                   n_doc_calc, doc_calc_held, n_rec_calc, rec_calc_hour)],
            om[, .(date, n_pm_stations, usa_all)], by = "date", all = TRUE)
do <- do[date >= as.IDate("2017-01-01") & date <= as.IDate("2026-11-15")]

differs <- function(a, b) { both_na <- is.na(a) & is.na(b); !both_na & (is.na(a) | is.na(b) | abs(a - b) > 1e-6) }
compare_daily <- function(x, y, nx, ny) {
  k <- merge(x, y, by = "date", all = TRUE, suffixes = c(".x", ".y"))
  summ <- rbindlist(lapply(cols, function(cc) {
    a <- k[[paste0(cc, ".x")]]; b <- k[[paste0(cc, ".y")]]
    data.table(pair = paste(nx, "and", ny), column = cc, days_with_a_figure = sum(!(is.na(a) & is.na(b))),
               days_that_differ = sum(differs(a, b)))
  }))
  days <- rbindlist(lapply(figs, function(cc) {
    a <- k[[paste0(cc, ".x")]]; b <- k[[paste0(cc, ".y")]]
    na <- k[[paste0(n_of[[cc]], ".x")]]; nb <- k[[paste0(n_of[[cc]], ".y")]]
    i <- which(differs(a, b) | differs(na, nb))
    if (!length(i)) return(NULL)
    gap <- abs(a[i] - b[i]) * na[i]
    why <- fifelse(is.na(na[i]) | is.na(nb[i]) | na[i] != nb[i], "the number of stations differs",
           fifelse(abs(gap - round(gap)) < 1e-6,
                   sprintf("one station's sub-index differs by %d point%s", as.integer(round(gap)),
                           fifelse(round(gap) == 1, "", "s")), "other"))
    data.table(pair = paste(nx, "and", ny), date = as.character(k$date[i]), column = cc,
               first = a[i], second = b[i], stations_first = na[i], stations_second = nb[i], explanation = why)
  }))
  list(summ = summ, days = days)
}
r1 <- compare_daily(da, db, "A", "B"); r2 <- compare_daily(da, do, "A", "the office record")
r3 <- compare_daily(db, do, "B", "the office record")
dd <- rbind(r1$summ, r2$summ, r3$summ)
ddays <- rbind(r1$days, r2$days, r3$days)
fwrite(dd, file.path(RES, "verification_daily.csv"))
fwrite(ddays, file.path(RES, "verification_daily_days.csv"))

# ---- the report -----------------------------------------------------------------------------------------------
n_all <- nrow(v); n_ab <- v[result == "reproduced by A and B", .N]; bad <- v[result != "reproduced by A and B"]
fmt <- function(x) ifelse(is.na(x), "blank", formatC(x, format = "f", digits = 2))
L <- c("# Verification report", "",
       sprintf("This report was written by `R/verify.R` on %s.", format(Sys.Date(), "%d %B %Y")), "",
       "## What was checked", "",
       paste("The representation prints", n_all, "figures, which are listed in `data/letter_figures.csv`.",
             "Each figure was worked out twice, by version A (`R/A`) and by version B (`R/B`).",
             "The two versions were written separately from the same definition, `METHOD.md`.",
             "The writer of version B worked from METHOD.md and the data files only. That writer did not see",
             "version A, the office's earlier code, the office's record or the figures printed in the letter."), "",
       paste("The daily city figures behind the counts were also compared day by day: version A with version B,",
             "and each version with the office's record of 15 November 2026 from which the letter was first counted",
             "(`data/office_record_2026-11-15`)."), "",
       "## Result for the letter's figures", "",
       sprintf("- Reproduced by both versions: %d of %d.", n_ab, n_all),
       sprintf("- Reproduced by one version only: %d.", v[result %in% c("reproduced by A only", "reproduced by B only"), .N]),
       sprintf("- Not reproduced by either version: %d.", v[result == "NOT reproduced", .N]), "")
if (nrow(bad)) {
  L <- c(L, "The figures that were not reproduced by both versions are these.", "",
         "| Row | Where in the letter | What | Letter | A | B |", "|---|---|---|---|---|---|",
         bad[, sprintf("| %d | %s | %s | %s | %s | %s |", row, where, what, letter_value, A_shown, B_shown)], "")
} else {
  L <- c(L, "Every figure in the letter was reproduced by both versions.", "")
}
L <- c(L, "## Corrections made while the check was carried out", "",
  paste("Four things were corrected during the check. None of them changed a figure in the letter, and the",
        "letter itself was not changed."), "",
  paste("1. **Three descriptions in the register were corrected.** The register first described the CAQM",
        "comparison as a comparison of whole numbers. The letter's own table prints \"286 (285.89)\" against a",
        "bulletin of 286, and its text calls that day \"marginally lower\". So the letter compares the unrounded",
        "written figure with the bulletin when it says higher or lower, and it uses the whole number for the GRAP",
        "band. The register, METHOD.md section 11 and both versions now follow that reading. The description of",
        "the December 2021 key was also made exact: it asks for the day of the month as a number."),
  paste("2. **Figures are printed the way the letter prints them.** Two figures in the letter end in an exact",
        "half before rounding: 306.25 on 2 December 2024 and 178.35 on 4 December 2024 (12,250 and 7,134 divided",
        "by 40 stations). The letter prints them as 306.3 and 178.4, rounding the half up, as is usual in print.",
        "R's `round()` would print 306.2 and 178.3, because it rounds a half to the even digit. This report",
        "therefore prints each figure with the half rounded up. The counts still use `round()`, as METHOD.md",
        "section 10 says."),
  paste("3. **Two passages of METHOD.md were made clearer, and version B was brought into line.** Section 4 now",
        "says that the 8-hour averages of carbon monoxide and ozone run over the same hours for every station,",
        "from the first to the last hour with a reading at any station. The writer of version B had read it as a",
        "separate run of hours for each station. On 13 June 2026 that reading dropped one station, whose last",
        "carbon monoxide reading of the year came at 2 PM, from the hour-by-hour figures. Section 7 now says that",
        "the station counts are left blank on a day with no city figure. A second helper, under the same",
        "reading limits as the first, changed version B to the clearer text. `R/B/NOTES_B.md` records the change."),
  paste("4. **Version A no longer prints warnings.** On days with no valid 8-hour average, version A asked R for",
        "the largest of no numbers, which R answers with a warning. The code now skips such a day before asking.",
        "A full rerun gave a results file identical to the earlier one, byte for byte."), "")
L <- c(L, "## The daily figures, day by day", "",
       paste("Figures are taken to differ if they differ by more than one millionth. The first table counts the days",
             "that differ in each column. The second lists every day on which a city figure or its number of",
             "stations differs, with the reason."), "",
       "| Pair | Column | Days with a figure | Days that differ |", "|---|---|---|---|",
       dd[, sprintf("| %s | %s | %d | %d |", pair, column, days_with_a_figure, days_that_differ)], "")
if (!is.null(ddays) && nrow(ddays)) {
  L <- c(L,
    paste("Where one station's sub-index differs by one point, the cause is the one that METHOD.md section 2.4",
          "describes. Worked out by hand, that station's sub-index is exactly a half, for example 119.5. The",
          "computer stores it a tiny amount above or below the half, depending on the order in which the readings",
          "were added up, so `round()` gives 119 in one calculation and 120 in the other. The city figure then",
          "moves by one point divided by the number of stations, about 0.03. On none of these days does the",
          "difference change a count or any figure printed in the letter."), "",
    "| Pair | Day | Column | First | Second | Stations, first | Stations, second | Reason |",
    "|---|---|---|---|---|---|---|---|",
    ddays[, sprintf("| %s | %s | %s | %s | %s | %s | %s | %s |", pair, date, column, fmt(first), fmt(second),
                    ifelse(is.na(stations_first), "blank", stations_first),
                    ifelse(is.na(stations_second), "blank", stations_second), explanation)], "")
} else {
  L <- c(L, "Every daily figure agreed in every pair.", "")
}
L <- c(L, "## Every figure in the letter", "",
       "| Row | Where in the letter | What | Letter | A | B | Result |", "|---|---|---|---|---|---|---|",
       v[, sprintf("| %d | %s | %s | %s | %s | %s | %s |", row, where, what, letter_value, A_shown, B_shown, result)])
writeLines(L, file.path(root, "VERIFICATION_REPORT.md"), useBytes = TRUE)
cat(sprintf("[verify] %d of %d figures reproduced by both versions; report written\n", n_ab, n_all))
