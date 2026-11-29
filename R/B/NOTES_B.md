# Version B: notes on ambiguities and run time

Version B was written from METHOD.md alone, in base R and data.table. It has three files:

- `common_B.R` holds the conversion and the cleaning.
- `run_B.R` writes `results/B/daily_city_figures.csv`.
- `figures_B.R` writes `results/B/figures.csv`.

Each point below is a place where METHOD.md could be read in more than one way. Each one says which reading
version B takes, chosen as the most literal reading of the text.

## The daily calculation (sections 2 to 8)

1. **What a station is.** Each `station_id` is treated as a separate station. Every id in the reading files is
   used. In 2026 this includes the six `oq_` ids, which report only between 23 and 26 July 2026. No station is
   merged with another or dropped.
2. **Which first and last hour the 8-hour averages run between (section 4).** Section 4 now says this plainly.
   For each pollutant, the run goes from the first to the last hour with a reading of that pollutant at any
   station in year Y's readings, and the same run is used for every station that has a reading of that
   pollutant. A station whose readings stop early therefore still has an 8-hour average for each later hour of
   the run. Each of these is valid only if 6 of its 8 hours have a value, so in practice only the averages
   ending one or two hours after the station's last reading can be valid. An average that ends in the first
   seven hours of the run looks back over hours with no value, and it is valid only if 6 of its 8 hours have a
   value. The same averages feed both the written order (section 5) and the hour-by-hour order (section 6).
   Until the revision of 29 November 2026, version B took the run separately for each station.
3. **The 8-hour average is the plain mean of the hourly values present.** Each window's sum is computed on its
   own (data.table's exact rolling sum), so no rounding error builds up along the series.
4. **The written order for CO and ozone (section 5).** A station needs readings of that pollutant in at least 16
   different hours of the 24, and it also needs at least one valid 8-hour average ending between 23:00 on
   D - 1 and 15:00 on D. If it has the hours but no valid average, it has no value for that pollutant.
5. **Where carbon monoxide is divided by 1,000.** The division is made on the value about to be converted: the
   station's value, the hourly value or the 8-hour average. This gives the same number as dividing each
   reading first.
6. **The order of the arithmetic in the conversion.** The formula is evaluated in the order written:
   `I_lo + (I_hi - I_lo) / (C_hi - C_lo) x (C - C_lo)`. A different order can change the last binary digit, and
   that would matter only for a result that sits exactly on a half.
7. **Holding at 500, and rounding.** Rounding first and then holding gives the same whole number as holding first
   and then rounding, because 500 is a whole number.
8. **The calculator form for CO and ozone in the hour-by-hour order (`rec_calc_hour`).** The single conversion of
   the 8-hour average is also held at 500. This has no effect: the cleaning keeps carbon monoxide below
   50 mg/m3 and ozone below 1,000 ug/m3, which are the top band edges, so neither can pass 500.
9. **Which days get a row.** Section 5 says a day is worked out when year Y's readings reach the hour starting
   15:00 on that day. This holds for every day from 1 January 2017 to 15 November 2026, so the file has 3,606
   rows. A row is written even for a day that has no station value. On such a day `n_pm_stations` is 0, and
   the four city figures and their four station counts are blank (see point 10).
10. **The station counts on a day whose figures are blanked (section 7).** The four city figures are blanked
    when either page 37 figure has no station that counts. Section 7 now says that on such a day the four count
    columns `n_doc_page37`, `n_rec_page37`, `n_doc_calc` and `n_rec_calc` are left blank too, and version B
    does this. On a day when the figures are filled, each count gives the number of stations behind its figure.
    The count `n_pm_stations` belongs to section 8, not section 7, so it is written on every day and is 0 on a
    day with no PM2.5 or PM10 value. Until the revision of 29 November 2026, version B wrote the four counts on
    every day.
11. **Cleaning step 3.** The median is taken over the carbon monoxide readings above 0 of the station-day,
    including any reading of 50,000 or more that step 4 has not yet removed. The removal of readings below 50
    applies only to carbon monoxide.
12. **The readings of file Y - 1.** Year Y uses the cleaned readings of file Y - 1 timed at or after 00:00 on
    31 December of Y - 1, as written. Each file holds only its own calendar year, so in practice this is that
    one day.

## The figures (sections 9 to 11)

13. **Per-day keys are unrounded.** The `written_calc_<date>`, `hourly_calc_<date>` and `written_p37_<date>`
    keys give the unrounded city figure from section 7. This holds even where the key's description says "whole
    number". The whole number used in every comparison is `round()` of that value.
14. **"Formula" in the counts** means `doc_calc_held`, rounded with `round()` (section 10.2).
15. **The Bawana example (section 9).**
    - The "sub-index of the mean" is taken on the unrounded mean of the hourly values, not on the mean printed
      to two decimals. It is rounded to a whole number at once, as section 2.4 requires.
    - The hourly sub-indices are kept unrounded, as section 9 says.
    - `bawana_mean` is rounded to two decimals, because its key says so.
    - `bawana_sum`, `bawana_hourly_sum_p37` and `bawana_hourly_mean_p37` are left unrounded. Section 9 says the
      totals are rounded "as the letter prints them", and version B may not open the letter.
    - `bawana_hourly_category` is the category of the hourly mean rounded to a whole number.
    - `bawana_gap` is the absolute difference between the two whole numbers. In this example the written figure
      is higher than the hourly one (see the results).
16. **The illustrations (section 11)** are taken to be PM2.5, because the scale figures are PM2.5 and section 11
    gives the concentrations in micrograms.
    - `ill1_avg_first_index` and `ill1_hour300_index` are rounded to one decimal, as their keys say.
    - `ill1_hourly_mean_1dp` is the unrounded mean of the hourly indices after each has been taken to one
      decimal.
    - `ill1_hourly_mean` and `ill2_hourly_mean` are the means of the unrounded hourly indices, each held at
      500, rounded to whole numbers.
    - `ill1_difference` is the absolute difference between the whole-number index of the mean and
      `ill1_hourly_mean`.
17. **The concentration at which the index reaches 500** is solved on the calculator form's top band line, which
    gives the top band edge.
18. **The CAQM table.** Section 11 now says which form of the written formula each count uses.
    - `caqm_written_higher` and `caqm_written_lower` compare the written formula unrounded, which is
      `doc_calc_held` as it stands in the daily file, with the bulletin. A day such as 285.89 against a
      bulletin of 286 therefore counts as lower, although its whole number equals the bulletin. Until the
      revision of 29 November 2026, version B compared the rounded figure for these two keys.
    - `caqm_higher_grap_band` still uses the written formula rounded to a whole number with `round()`. The GRAP
      band of that whole number is compared with the band of the bulletin, because the sentence in section 11
      compares the written formula with the bulletin. It is not compared with the band of the recited figure.
19. **`dec2021_bulletin_max_day`.** The key now asks for the day of the month as a number from 1 to 31, so
    version B writes the day of the month and not the full date. If two days shared the highest December
    bulletin, both numbers would be given, joined by ";". In the data only one day has it.
20. **Days with a blank bulletin** count as days left out in section 10. They are also left out of the December
    2021 and 2021 bulletin counts.

## What the run found that bears on the points above

- **36 days have a `usa_all` figure but no city figure.** These are every day of December 2021 and 24 to
  28 June 2026. On those days the files hold almost only PM2.5 and PM10 readings, so no station has a
  sub-index for three pollutants. Version B leaves these days blank, as section 7 requires. With the 4 days
  that have no bulletin, this gives the 40 days left out.
- **The four `n_` count columns of section 7** are blank on those 36 days, because their figures are blank.
- **The Bawana example.** The written page 37 figure is 307 and the hourly mean rounds to 270, so the written
  figure is the higher of the two, and the gap is 37.
- **A self-check.** One day, 1 December 2024, was worked out a second time in a separate scratch script. That
  script loops over each station and pollutant one at a time. It gave the same four city figures and the same
  station counts as `run_B.R`. It is not part of the package.

## Run time

These times were measured on the office workstation, with R 4.6.0 and data.table 1.18.4.

- `run_B.R` for all ten years, 2017 to 2026, took 139 seconds when it was first written and 148 seconds after
  the revision of 29 November 2026. Each year took 13 to 22 seconds, including reading and cleaning its file.
- `run_B.R` with `RUN_YEARS=2024` took 28 seconds, because it also has to read and clean the 2023 file.
- `figures_B.R` took about 23 seconds. Most of that time goes on reading and cleaning the 2026 file for the
  Bawana example and reading the raw 2021 file.

## Keys

All 284 keys in `_for_version_B_keys.csv` have a value in `results/B/figures.csv`.

## Revision of 29 November 2026

Four passages of METHOD.md were clarified after version B was first written, because each could be read in more
than one way. Version B was changed to follow the clarified text, and both scripts were run again. No other part
of the logic was changed.

1. **Section 4, the run of hours for the 8-hour averages.** The run now goes from the first to the last hour with
   a reading of the pollutant at any station in year Y's readings, and the same run is used for every station.
   In `run_B.R`, the first and last hour are now taken for each pollutant over all stations, instead of for each
   station. This changed one day. On 13 June 2026 one more station counts in the hour-by-hour order, so
   `n_rec_page37` and `n_rec_calc` went from 45 to 46, `rec_page37` went from 99.69 to 100.30, and
   `rec_calc_hour` went from 99.20 to 99.80. The written-order figures did not change on any day, and no key in
   `figures.csv` changed because of this point.
2. **Section 7, the station counts on a day whose figures are not filled.** The four `n_` count columns are now
   left blank on such a day. In `run_B.R` they are now blanked together with the four city figures. This
   affects the 36 days listed above, on which all four counts used to be written as 0.
3. **Section 11, the CAQM table.** The days on which the written formula is higher or lower than the bulletin
   are now counted with the written formula unrounded. In `figures_B.R`, `caqm_written_higher` and
   `caqm_written_lower` now compare `doc_calc_held` itself with the bulletin. `caqm_written_lower` went from 2
   to 3 and `caqm_written_higher` did not change. `caqm_higher_grap_band` still uses the whole number from
   `round()` and did not change.
4. **The key `dec2021_bulletin_max_day`.** Its description now asks for the day of the month as a number from 1
   to 31. In `figures_B.R` the key now gives the day of the month, and its value changed from the date
   2021-12-26 to the number 26.

Section 2.4 also gained a paragraph about sub-indices that are exactly a half when worked out by hand. It
describes how `round()` behaves on such a value and needs no change to the code.

After the revision, `results/B/daily_city_figures.csv` has 3,606 rows, and all 284 keys in `results/B/figures.csv`
have a value.
