# Verification report

This report was written by `R/verify.R` on 29 November 2026.

## What was checked

The representation prints 341 figures, which are listed in `data/letter_figures.csv`. Each figure was worked out twice, by version A (`R/A`) and by version B (`R/B`). The two versions were written separately from the same definition, `METHOD.md`. The writer of version B worked from METHOD.md and the data files only. That writer did not see version A, the office's earlier code, the office's record or the figures printed in the letter.

The daily city figures behind the counts were also compared day by day: version A with version B, and each version with the office's record of 15 November 2026 from which the letter was first counted (`data/office_record_2026-11-15`).

## Result for the letter's figures

- Reproduced by both versions: 341 of 341.
- Reproduced by one version only: 0.
- Not reproduced by either version: 0.

Every figure in the letter was reproduced by both versions.

## Corrections made while the check was carried out

Four things were corrected during the check. None of them changed a figure in the letter, and the letter itself was not changed.

1. **Three descriptions in the register were corrected.** The register first described the CAQM comparison as a comparison of whole numbers. The letter's own table prints "286 (285.89)" against a bulletin of 286, and its text calls that day "marginally lower". So the letter compares the unrounded written figure with the bulletin when it says higher or lower, and it uses the whole number for the GRAP band. The register, METHOD.md section 11 and both versions now follow that reading. The description of the December 2021 key was also made exact: it asks for the day of the month as a number.
2. **Figures are printed the way the letter prints them.** Two figures in the letter end in an exact half before rounding: 306.25 on 2 December 2024 and 178.35 on 4 December 2024 (12,250 and 7,134 divided by 40 stations). The letter prints them as 306.3 and 178.4, rounding the half up, as is usual in print. R's `round()` would print 306.2 and 178.3, because it rounds a half to the even digit. This report therefore prints each figure with the half rounded up. The counts still use `round()`, as METHOD.md section 10 says.
3. **Two passages of METHOD.md were made clearer, and version B was brought into line.** Section 4 now says that the 8-hour averages of carbon monoxide and ozone run over the same hours for every station, from the first to the last hour with a reading at any station. The writer of version B had read it as a separate run of hours for each station. On 13 June 2026 that reading dropped one station, whose last carbon monoxide reading of the year came at 2 PM, from the hour-by-hour figures. Section 7 now says that the station counts are left blank on a day with no city figure. A second helper, under the same reading limits as the first, changed version B to the clearer text. `R/B/NOTES_B.md` records the change.
4. **Version A no longer prints warnings.** On days with no valid 8-hour average, version A asked R for the largest of no numbers, which R answers with a warning. The code now skips such a day before asking. A full rerun gave a results file identical to the earlier one, byte for byte.

## The daily figures, day by day

Figures are taken to differ if they differ by more than one millionth. The first table counts the days that differ in each column. The second lists every day on which a city figure or its number of stations differs, with the reason.

| Pair | Column | Days with a figure | Days that differ |
|---|---|---|---|
| A and B | n_pm_stations | 3606 | 0 |
| A and B | usa_all | 3606 | 0 |
| A and B | n_doc_page37 | 3570 | 0 |
| A and B | doc_page37 | 3570 | 1 |
| A and B | n_rec_page37 | 3570 | 0 |
| A and B | rec_page37 | 3570 | 0 |
| A and B | n_doc_calc | 3570 | 0 |
| A and B | doc_calc_held | 3570 | 8 |
| A and B | n_rec_calc | 3570 | 0 |
| A and B | rec_calc_hour | 3570 | 0 |
| A and the office record | n_pm_stations | 3606 | 0 |
| A and the office record | usa_all | 3606 | 0 |
| A and the office record | n_doc_page37 | 3570 | 0 |
| A and the office record | doc_page37 | 3570 | 0 |
| A and the office record | n_rec_page37 | 3570 | 0 |
| A and the office record | rec_page37 | 3570 | 0 |
| A and the office record | n_doc_calc | 3570 | 0 |
| A and the office record | doc_calc_held | 3570 | 0 |
| A and the office record | n_rec_calc | 3570 | 0 |
| A and the office record | rec_calc_hour | 3570 | 2 |
| B and the office record | n_pm_stations | 3606 | 0 |
| B and the office record | usa_all | 3606 | 0 |
| B and the office record | n_doc_page37 | 3570 | 0 |
| B and the office record | doc_page37 | 3570 | 1 |
| B and the office record | n_rec_page37 | 3570 | 0 |
| B and the office record | rec_page37 | 3570 | 0 |
| B and the office record | n_doc_calc | 3570 | 0 |
| B and the office record | doc_calc_held | 3570 | 8 |
| B and the office record | n_rec_calc | 3570 | 0 |
| B and the office record | rec_calc_hour | 3570 | 2 |

Where one station's sub-index differs by one point, the cause is the one that METHOD.md section 2.4 describes. Worked out by hand, that station's sub-index is exactly a half, for example 119.5. The computer stores it a tiny amount above or below the half, depending on the order in which the readings were added up, so `round()` gives 119 in one calculation and 120 in the other. The city figure then moves by one point divided by the number of stations, about 0.03. On none of these days does the difference change a count or any figure printed in the letter.

| Pair | Day | Column | First | Second | Stations, first | Stations, second | Reason |
|---|---|---|---|---|---|---|---|
| A and B | 2018-05-26 | doc_page37 | 243.85 | 243.89 | 27 | 27 | one station's sub-index differs by 1 point |
| A and B | 2018-05-08 | doc_calc_held | 216.72 | 216.75 | 32 | 32 | one station's sub-index differs by 1 point |
| A and B | 2019-02-04 | doc_calc_held | 300.36 | 300.33 | 36 | 36 | one station's sub-index differs by 1 point |
| A and B | 2019-06-04 | doc_calc_held | 160.20 | 160.23 | 35 | 35 | one station's sub-index differs by 1 point |
| A and B | 2020-07-03 | doc_calc_held | 156.42 | 156.39 | 36 | 36 | one station's sub-index differs by 1 point |
| A and B | 2022-04-21 | doc_calc_held | 328.81 | 328.78 | 37 | 37 | one station's sub-index differs by 1 point |
| A and B | 2022-05-29 | doc_calc_held | 266.45 | 266.47 | 38 | 38 | one station's sub-index differs by 1 point |
| A and B | 2024-04-06 | doc_calc_held | 166.18 | 166.15 | 39 | 39 | one station's sub-index differs by 1 point |
| A and B | 2026-04-26 | doc_calc_held | 223.53 | 223.56 | 45 | 45 | one station's sub-index differs by 1 point |
| A and the office record | 2026-07-09 | rec_calc_hour | 48.72 | 48.74 | 39 | 39 | one station's sub-index differs by 1 point |
| A and the office record | 2026-10-26 | rec_calc_hour | 172.19 | 172.21 | 57 | 57 | one station's sub-index differs by 1 point |
| B and the office record | 2018-05-26 | doc_page37 | 243.89 | 243.85 | 27 | 27 | one station's sub-index differs by 1 point |
| B and the office record | 2018-05-08 | doc_calc_held | 216.75 | 216.72 | 32 | 32 | one station's sub-index differs by 1 point |
| B and the office record | 2019-02-04 | doc_calc_held | 300.33 | 300.36 | 36 | 36 | one station's sub-index differs by 1 point |
| B and the office record | 2019-06-04 | doc_calc_held | 160.23 | 160.20 | 35 | 35 | one station's sub-index differs by 1 point |
| B and the office record | 2020-07-03 | doc_calc_held | 156.39 | 156.42 | 36 | 36 | one station's sub-index differs by 1 point |
| B and the office record | 2022-04-21 | doc_calc_held | 328.78 | 328.81 | 37 | 37 | one station's sub-index differs by 1 point |
| B and the office record | 2022-05-29 | doc_calc_held | 266.47 | 266.45 | 38 | 38 | one station's sub-index differs by 1 point |
| B and the office record | 2024-04-06 | doc_calc_held | 166.15 | 166.18 | 39 | 39 | one station's sub-index differs by 1 point |
| B and the office record | 2026-04-26 | doc_calc_held | 223.56 | 223.53 | 45 | 45 | one station's sub-index differs by 1 point |
| B and the office record | 2026-07-09 | rec_calc_hour | 48.72 | 48.74 | 39 | 39 | one station's sub-index differs by 1 point |
| B and the office record | 2026-10-26 | rec_calc_hour | 172.19 | 172.21 | 57 | 57 | one station's sub-index differs by 1 point |

## Every figure in the letter

| Row | Where in the letter | What | Letter | A | B | Result |
|---|---|---|---|---|---|---|
| 1 | Section on the 24-hour average, the scale | PM2.5 sub-index at 250 ug/m3 | 400 | 400 | 400 | reproduced by A and B |
| 2 | Section on the 24-hour average, the scale | PM2.5 concentration at which the sub-index reaches 500 | 380 | 380 | 380 | reproduced by A and B |
| 3 | Section on the 24-hour average, the scale | PM2.5 sub-index at 382 ug/m3, held at 500 | 500 | 500 | 500 | reproduced by A and B |
| 4 | Section on the 24-hour average, the scale | PM2.5 sub-index at 3,800 ug/m3, held at 500 | 500 | 500 | 500 | reproduced by A and B |
| 5 | Documents list, the AQI Calculator | 1 if the calculator form gives above 500 for PM2.5 of 381 ug/m3 | 1 | 1 | 1 | reproduced by A and B |
| 6 | Section on the 24-hour average, PM10 | PM10 sub-index at 430 ug/m3 | 400 | 400 | 400 | reproduced by A and B |
| 7 | Section on the 24-hour average, PM10 | PM10 concentration at which the sub-index reaches 500 | 510 | 510 | 510 | reproduced by A and B |
| 8 | Illustration No. 1 | sum of the 24 hourly concentrations | 8400 | 8400 | 8400 | reproduced by A and B |
| 9 | Illustration No. 1 | mean concentration | 350 | 350 | 350 | reproduced by A and B |
| 10 | Illustration No. 1 | index of the mean, to one decimal | 476.9 | 476.9 | 476.9 | reproduced by A and B |
| 11 | Illustration No. 1 | index of the mean, whole number | 477 | 477 | 477 | reproduced by A and B |
| 12 | Illustration No. 1 | index of an hour at 300 ug/m3, to one decimal | 438.5 | 438.5 | 438.5 | reproduced by A and B |
| 13 | Illustration No. 1 | index of an hour at 600 ug/m3, held at 500 | 500 | 500 | 500 | reproduced by A and B |
| 14 | Illustration No. 1 | sum of the hourly indices, each taken to one decimal as the letter does | 10770 | 10770 | 10770 | reproduced by A and B |
| 15 | Illustration No. 1 | mean of the hourly indices, each taken to one decimal as the letter does | 448.75 | 448.75 | 448.75 | reproduced by A and B |
| 16 | Illustration No. 1 | mean of the hourly indices, whole number | 449 | 449 | 449 | reproduced by A and B |
| 17 | Illustration No. 1 | difference, whole numbers | 28 | 28 | 28 | reproduced by A and B |
| 18 | Illustration No. 2 | mean of the hourly indices, whole number | 449 | 449 | 449 | reproduced by A and B |
| 19 | Illustration No. 2 | sum of the 24 hourly concentrations | 21200 | 21200 | 21200 | reproduced by A and B |
| 20 | Illustration No. 2 | mean concentration, to one decimal | 883.3 | 883.3 | 883.3 | reproduced by A and B |
| 21 | Bawana station, 20.10.2026 | valid hourly PM2.5 readings in the 24 hours to 4 PM | 23 | 23 | 23 | reproduced by A and B |
| 22 | Bawana station, 20.10.2026 | 1 if the hour starting 4 PM on 19 October has no reading | 1 | 1 | 1 | reproduced by A and B |
| 23 | Bawana station, 20.10.2026 | lowest hourly reading | 59 | 59 | 59 | reproduced by A and B |
| 24 | Bawana station, 20.10.2026 | highest hourly reading | 204 | 204 | 204 | reproduced by A and B |
| 25 | Bawana station, 20.10.2026 | sum of the hourly readings | 2947 | 2947 | 2947 | reproduced by A and B |
| 26 | Bawana station, 20.10.2026 | mean of the hourly readings, to two decimals | 128.13 | 128.13 | 128.13 | reproduced by A and B |
| 27 | Bawana station, 20.10.2026 | sub-index of the mean, page 37 form | 307 | 307 | 307 | reproduced by A and B |
| 28 | Bawana station, 20.10.2026 | category of that sub-index | Very Poor | Very Poor | Very Poor | reproduced by A and B |
| 29 | Bawana station, 20.10.2026 | total of the 23 hourly sub-indices, page 37 form | 6203 | 6203 | 6203 | reproduced by A and B |
| 30 | Bawana station, 20.10.2026 | mean of the hourly sub-indices, page 37 form | 270 | 270 | 270 | reproduced by A and B |
| 31 | Bawana station, 20.10.2026 | category of that mean | Poor | Poor | Poor | reproduced by A and B |
| 32 | Bawana station, 20.10.2026 | difference between the two whole numbers | 37 | 37 | 37 | reproduced by A and B |
| 33 | Para on the formula and the bulletin (642 of 653) | days from 1 Jan 2018 to 15 Nov 2026 with the bulletin above 300 and a written-formula figure | 653 | 653 | 653 | reproduced by A and B |
| 34 | Para on the formula and the bulletin (642 of 653) | of those, days on which the written formula (whole number) is higher than the bulletin | 642 | 642 | 642 | reproduced by A and B |
| 35 | Findings, second item | days from 1 Jan 2018 to 15 Nov 2026 with the bulletin above 300 and a written-formula figure | 653 | 653 | 653 | reproduced by A and B |
| 36 | Findings, second item | of those, days on which the written formula (whole number) is higher than the bulletin | 642 | 642 | 642 | reproduced by A and B |
| 37 | Table 1 | 2026-11-09 bulletin | 344 | 344 | 344 | reproduced by A and B |
| 38 | Table 1 | 2026-11-09 hour-by-hour calculation, calculator form, each hour held at 500 | 347.4 | 347.4 | 347.4 | reproduced by A and B |
| 39 | Table 1 | 2026-11-09 written formula, calculator form, held at 500 | 413.3 | 413.3 | 413.3 | reproduced by A and B |
| 40 | Table 1 | 2026-11-10 bulletin | 299 | 299 | 299 | reproduced by A and B |
| 41 | Table 1 | 2026-11-10 hour-by-hour calculation, calculator form, each hour held at 500 | 301.4 | 301.4 | 301.4 | reproduced by A and B |
| 42 | Table 1 | 2026-11-10 written formula, calculator form, held at 500 | 320.2 | 320.2 | 320.2 | reproduced by A and B |
| 43 | Table 1 | 2026-11-11 bulletin | 313 | 313 | 313 | reproduced by A and B |
| 44 | Table 1 | 2026-11-11 hour-by-hour calculation, calculator form, each hour held at 500 | 315.2 | 315.2 | 315.2 | reproduced by A and B |
| 45 | Table 1 | 2026-11-11 written formula, calculator form, held at 500 | 328.7 | 328.7 | 328.7 | reproduced by A and B |
| 46 | Table 1 | 2026-11-12 bulletin | 350 | 350 | 350 | reproduced by A and B |
| 47 | Table 1 | 2026-11-12 hour-by-hour calculation, calculator form, each hour held at 500 | 355.1 | 355.1 | 355.1 | reproduced by A and B |
| 48 | Table 1 | 2026-11-12 written formula, calculator form, held at 500 | 364.1 | 364.1 | 364.1 | reproduced by A and B |
| 49 | Table 1 | 2026-11-13 bulletin | 373 | 373 | 373 | reproduced by A and B |
| 50 | Table 1 | 2026-11-13 hour-by-hour calculation, calculator form, each hour held at 500 | 380.6 | 380.6 | 380.6 | reproduced by A and B |
| 51 | Table 1 | 2026-11-13 written formula, calculator form, held at 500 | 395.0 | 395.0 | 395.0 | reproduced by A and B |
| 52 | Table 1 | 2026-11-14 bulletin | 367 | 367 | 367 | reproduced by A and B |
| 53 | Table 1 | 2026-11-14 hour-by-hour calculation, calculator form, each hour held at 500 | 372.5 | 372.5 | 372.5 | reproduced by A and B |
| 54 | Table 1 | 2026-11-14 written formula, calculator form, held at 500 | 378.7 | 378.7 | 378.7 | reproduced by A and B |
| 55 | Table 1 | 2026-11-15 bulletin | 290 | 290 | 290 | reproduced by A and B |
| 56 | Table 1 | 2026-11-15 hour-by-hour calculation, calculator form, each hour held at 500 | 292.2 | 292.2 | 292.2 | reproduced by A and B |
| 57 | Table 1 | 2026-11-15 written formula, calculator form, held at 500 | 322.4 | 322.4 | 322.4 | reproduced by A and B |
| 58 | Para before Table 1 | bulletin on 15 November 2026 | 290 | 290 | 290 | reproduced by A and B |
| 59 | Para before Table 1 | written formula on 15 November 2026, whole number | 322 | 322 | 322 | reproduced by A and B |
| 60 | Summary table, 1 Jan 2017 to 15 Nov 2026 | calendar days | 3606 | 3606 | 3606 | reproduced by A and B |
| 61 | Summary table, 1 Jan 2017 to 15 Nov 2026 | days counted | 3566 | 3566 | 3566 | reproduced by A and B |
| 62 | Summary table, 1 Jan 2017 to 15 Nov 2026 | days left out | 40 | 40 | 40 | reproduced by A and B |
| 63 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 301 or more, bulletin | 750 | 750 | 750 | reproduced by A and B |
| 64 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 301 or more, USA method on India's index | 2103 | 2103 | 2103 | reproduced by A and B |
| 65 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 301 or more, written formula | 901 | 901 | 901 | reproduced by A and B |
| 66 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 301 or more, days the formula is above the line and the bulletin is not | 157 | 157 | 157 | reproduced by A and B |
| 67 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 401 or more, bulletin | 133 | 133 | 133 | reproduced by A and B |
| 68 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 401 or more, USA method on India's index | 1032 | 1032 | 1032 | reproduced by A and B |
| 69 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 401 or more, written formula | 230 | 230 | 230 | reproduced by A and B |
| 70 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI 401 or more, days the formula is above the line and the bulletin is not | 97 | 97 | 97 | reproduced by A and B |
| 71 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI above 450, bulletin | 22 | 22 | 22 | reproduced by A and B |
| 72 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI above 450, USA method on India's index | 760 | 760 | 760 | reproduced by A and B |
| 73 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI above 450, written formula | 81 | 81 | 81 | reproduced by A and B |
| 74 | Summary table, 1 Jan 2017 to 15 Nov 2026 | AQI above 450, days the formula is above the line and the bulletin is not | 60 | 60 | 60 | reproduced by A and B |
| 75 | Summary table, since 1 Oct 2022 | days counted | 1501 | 1501 | 1501 | reproduced by A and B |
| 76 | Summary table, since 1 Oct 2022 | AQI 301 or more, bulletin | 328 | 328 | 328 | reproduced by A and B |
| 77 | Summary table, since 1 Oct 2022 | AQI 301 or more, USA method on India's index | 892 | 892 | 892 | reproduced by A and B |
| 78 | Summary table, since 1 Oct 2022 | AQI 301 or more, written formula | 376 | 376 | 376 | reproduced by A and B |
| 79 | Summary table, since 1 Oct 2022 | AQI 301 or more, days the formula is above the line and the bulletin is not | 48 | 48 | 48 | reproduced by A and B |
| 80 | Summary table, since 1 Oct 2022 | AQI 401 or more, bulletin | 47 | 47 | 47 | reproduced by A and B |
| 81 | Summary table, since 1 Oct 2022 | AQI 401 or more, USA method on India's index | 420 | 420 | 420 | reproduced by A and B |
| 82 | Summary table, since 1 Oct 2022 | AQI 401 or more, written formula | 90 | 90 | 90 | reproduced by A and B |
| 83 | Summary table, since 1 Oct 2022 | AQI 401 or more, days the formula is above the line and the bulletin is not | 43 | 43 | 43 | reproduced by A and B |
| 84 | Summary table, since 1 Oct 2022 | AQI above 450, bulletin | 6 | 6 | 6 | reproduced by A and B |
| 85 | Summary table, since 1 Oct 2022 | AQI above 450, USA method on India's index | 296 | 296 | 296 | reproduced by A and B |
| 86 | Summary table, since 1 Oct 2022 | AQI above 450, written formula | 28 | 28 | 28 | reproduced by A and B |
| 87 | Summary table, since 1 Oct 2022 | AQI above 450, days the formula is above the line and the bulletin is not | 22 | 22 | 22 | reproduced by A and B |
| 88 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | days counted | 73 | 73 | 73 | reproduced by A and B |
| 89 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 350, bulletin | 20 | 20 | 20 | reproduced by A and B |
| 90 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 350, written formula | 22 | 22 | 22 | reproduced by A and B |
| 91 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 350, days the formula is above the line and the bulletin is not | 2 | 2 | 2 | reproduced by A and B |
| 92 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 400, bulletin | 6 | 6 | 6 | reproduced by A and B |
| 93 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 400, written formula | 9 | 9 | 9 | reproduced by A and B |
| 94 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 400, days the formula is above the line and the bulletin is not | 3 | 3 | 3 | reproduced by A and B |
| 95 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 450, bulletin | 1 | 1 | 1 | reproduced by A and B |
| 96 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 450, written formula | 4 | 4 | 4 | reproduced by A and B |
| 97 | Summary table and Table 7, Court window 5 Dec 2024 to 16 Feb 2025 | AQI above 450, days the formula is above the line and the bulletin is not | 3 | 3 | 3 | reproduced by A and B |
| 98 | GRAP para after the stage table (since 1 Oct 2022) | line 451, bulletin | 6 | 6 | 6 | reproduced by A and B |
| 99 | GRAP para after the stage table (since 1 Oct 2022) | line 451, written formula | 28 | 28 | 28 | reproduced by A and B |
| 100 | GRAP para after the stage table (since 1 Oct 2022) | line 401, bulletin | 47 | 47 | 47 | reproduced by A and B |
| 101 | GRAP para after the stage table (since 1 Oct 2022) | line 401, written formula | 90 | 90 | 90 | reproduced by A and B |
| 102 | GRAP para after the stage table (since 1 Oct 2022) | line 301, bulletin | 328 | 328 | 328 | reproduced by A and B |
| 103 | GRAP para after the stage table (since 1 Oct 2022) | line 301, written formula | 376 | 376 | 376 | reproduced by A and B |
| 104 | Findings, third item | AQI 301 or more, days the bulletin is above the line and the formula is not, since 1 Oct 2022 | 0 | 0 | 0 | reproduced by A and B |
| 105 | Findings, third item | AQI 401 or more, days the bulletin is above the line and the formula is not, since 1 Oct 2022 | 0 | 0 | 0 | reproduced by A and B |
| 106 | Findings, third item | AQI above 450, days the bulletin is above the line and the formula is not, since 1 Oct 2022 | 0 | 0 | 0 | reproduced by A and B |
| 107 | Conclusion of Comparative Analysis No. 1 | line 301, written formula | 901 | 901 | 901 | reproduced by A and B |
| 108 | Conclusion of Comparative Analysis No. 1 | line 301, bulletin | 750 | 750 | 750 | reproduced by A and B |
| 109 | Conclusion of Comparative Analysis No. 1 | line 301, formula above and bulletin not | 157 | 157 | 157 | reproduced by A and B |
| 110 | Conclusion of Comparative Analysis No. 1 | line 401, written formula | 230 | 230 | 230 | reproduced by A and B |
| 111 | Conclusion of Comparative Analysis No. 1 | line 401, bulletin | 133 | 133 | 133 | reproduced by A and B |
| 112 | Conclusion of Comparative Analysis No. 1 | line 401, formula above and bulletin not | 97 | 97 | 97 | reproduced by A and B |
| 113 | Conclusion of Comparative Analysis No. 1 | line 451, written formula | 81 | 81 | 81 | reproduced by A and B |
| 114 | Conclusion of Comparative Analysis No. 1 | line 451, bulletin | 22 | 22 | 22 | reproduced by A and B |
| 115 | Conclusion of Comparative Analysis No. 1 | line 451, formula above and bulletin not | 60 | 60 | 60 | reproduced by A and B |
| 116 | Year table, AQI 301 or more | 2017, bulletin | 97 | 97 | 97 | reproduced by A and B |
| 117 | Year table, AQI 301 or more | 2017, USA method on India's index | 236 | 236 | 236 | reproduced by A and B |
| 118 | Year table, AQI 301 or more | 2017, written formula | 107 | 107 | 107 | reproduced by A and B |
| 119 | Year table, AQI 301 or more | 2018, bulletin | 92 | 92 | 92 | reproduced by A and B |
| 120 | Year table, AQI 301 or more | 2018, USA method on India's index | 260 | 260 | 260 | reproduced by A and B |
| 121 | Year table, AQI 301 or more | 2018, written formula | 117 | 117 | 117 | reproduced by A and B |
| 122 | Year table, AQI 301 or more | 2019, bulletin | 80 | 80 | 80 | reproduced by A and B |
| 123 | Year table, AQI 301 or more | 2019, USA method on India's index | 228 | 228 | 228 | reproduced by A and B |
| 124 | Year table, AQI 301 or more | 2019, written formula | 94 | 94 | 94 | reproduced by A and B |
| 125 | Year table, AQI 301 or more | 2020, bulletin | 64 | 64 | 64 | reproduced by A and B |
| 126 | Year table, AQI 301 or more | 2020, USA method on India's index | 161 | 161 | 161 | reproduced by A and B |
| 127 | Year table, AQI 301 or more | 2020, written formula | 83 | 83 | 83 | reproduced by A and B |
| 128 | Year table, AQI 301 or more | 2021, bulletin | 67 | 67 | 67 | reproduced by A and B |
| 129 | Year table, AQI 301 or more | 2021, USA method on India's index | 169 | 169 | 169 | reproduced by A and B |
| 130 | Year table, AQI 301 or more | 2021, written formula | 88 | 88 | 88 | reproduced by A and B |
| 131 | Year table, AQI 301 or more | 2022, bulletin | 72 | 72 | 72 | reproduced by A and B |
| 132 | Year table, AQI 301 or more | 2022, USA method on India's index | 241 | 241 | 241 | reproduced by A and B |
| 133 | Year table, AQI 301 or more | 2022, written formula | 93 | 93 | 93 | reproduced by A and B |
| 134 | Year table, AQI 301 or more | 2023, bulletin | 82 | 82 | 82 | reproduced by A and B |
| 135 | Year table, AQI 301 or more | 2023, USA method on India's index | 217 | 217 | 217 | reproduced by A and B |
| 136 | Year table, AQI 301 or more | 2023, written formula | 95 | 95 | 95 | reproduced by A and B |
| 137 | Year table, AQI 301 or more | 2024, bulletin | 87 | 87 | 87 | reproduced by A and B |
| 138 | Year table, AQI 301 or more | 2024, USA method on India's index | 247 | 247 | 247 | reproduced by A and B |
| 139 | Year table, AQI 301 or more | 2024, written formula | 99 | 99 | 99 | reproduced by A and B |
| 140 | Year table, AQI 301 or more | 2025, bulletin | 78 | 78 | 78 | reproduced by A and B |
| 141 | Year table, AQI 301 or more | 2025, USA method on India's index | 198 | 198 | 198 | reproduced by A and B |
| 142 | Year table, AQI 301 or more | 2025, written formula | 91 | 91 | 91 | reproduced by A and B |
| 143 | Year table, AQI 301 or more | 2026, bulletin | 31 | 31 | 31 | reproduced by A and B |
| 144 | Year table, AQI 301 or more | 2026, USA method on India's index | 146 | 146 | 146 | reproduced by A and B |
| 145 | Year table, AQI 301 or more | 2026, written formula | 34 | 34 | 34 | reproduced by A and B |
| 146 | Year table, AQI 301 or more | Total, bulletin | 750 | 750 | 750 | reproduced by A and B |
| 147 | Year table, AQI 301 or more | Total, USA method on India's index | 2103 | 2103 | 2103 | reproduced by A and B |
| 148 | Year table, AQI 301 or more | Total, written formula | 901 | 901 | 901 | reproduced by A and B |
| 149 | Year table, AQI 301 or more | Since 1 Oct 2022, bulletin | 328 | 328 | 328 | reproduced by A and B |
| 150 | Year table, AQI 301 or more | Since 1 Oct 2022, USA method on India's index | 892 | 892 | 892 | reproduced by A and B |
| 151 | Year table, AQI 301 or more | Since 1 Oct 2022, written formula | 376 | 376 | 376 | reproduced by A and B |
| 152 | Year table, AQI 401 or more | 2017, bulletin | 9 | 9 | 9 | reproduced by A and B |
| 153 | Year table, AQI 401 or more | 2017, USA method on India's index | 139 | 139 | 139 | reproduced by A and B |
| 154 | Year table, AQI 401 or more | 2017, written formula | 17 | 17 | 17 | reproduced by A and B |
| 155 | Year table, AQI 401 or more | 2018, bulletin | 20 | 20 | 20 | reproduced by A and B |
| 156 | Year table, AQI 401 or more | 2018, USA method on India's index | 143 | 143 | 143 | reproduced by A and B |
| 157 | Year table, AQI 401 or more | 2018, written formula | 34 | 34 | 34 | reproduced by A and B |
| 158 | Year table, AQI 401 or more | 2019, bulletin | 24 | 24 | 24 | reproduced by A and B |
| 159 | Year table, AQI 401 or more | 2019, USA method on India's index | 97 | 97 | 97 | reproduced by A and B |
| 160 | Year table, AQI 401 or more | 2019, written formula | 35 | 35 | 35 | reproduced by A and B |
| 161 | Year table, AQI 401 or more | 2020, bulletin | 15 | 15 | 15 | reproduced by A and B |
| 162 | Year table, AQI 401 or more | 2020, USA method on India's index | 70 | 70 | 70 | reproduced by A and B |
| 163 | Year table, AQI 401 or more | 2020, written formula | 26 | 26 | 26 | reproduced by A and B |
| 164 | Year table, AQI 401 or more | 2021, bulletin | 17 | 17 | 17 | reproduced by A and B |
| 165 | Year table, AQI 401 or more | 2021, USA method on India's index | 85 | 85 | 85 | reproduced by A and B |
| 166 | Year table, AQI 401 or more | 2021, written formula | 24 | 24 | 24 | reproduced by A and B |
| 167 | Year table, AQI 401 or more | 2022, bulletin | 6 | 6 | 6 | reproduced by A and B |
| 168 | Year table, AQI 401 or more | 2022, USA method on India's index | 137 | 137 | 137 | reproduced by A and B |
| 169 | Year table, AQI 401 or more | 2022, written formula | 13 | 13 | 13 | reproduced by A and B |
| 170 | Year table, AQI 401 or more | 2023, bulletin | 15 | 15 | 15 | reproduced by A and B |
| 171 | Year table, AQI 401 or more | 2023, USA method on India's index | 101 | 101 | 101 | reproduced by A and B |
| 172 | Year table, AQI 401 or more | 2023, written formula | 30 | 30 | 30 | reproduced by A and B |
| 173 | Year table, AQI 401 or more | 2024, bulletin | 17 | 17 | 17 | reproduced by A and B |
| 174 | Year table, AQI 401 or more | 2024, USA method on India's index | 116 | 116 | 116 | reproduced by A and B |
| 175 | Year table, AQI 401 or more | 2024, written formula | 24 | 24 | 24 | reproduced by A and B |
| 176 | Year table, AQI 401 or more | 2025, bulletin | 8 | 8 | 8 | reproduced by A and B |
| 177 | Year table, AQI 401 or more | 2025, USA method on India's index | 93 | 93 | 93 | reproduced by A and B |
| 178 | Year table, AQI 401 or more | 2025, written formula | 22 | 22 | 22 | reproduced by A and B |
| 179 | Year table, AQI 401 or more | 2026, bulletin | 2 | 2 | 2 | reproduced by A and B |
| 180 | Year table, AQI 401 or more | 2026, USA method on India's index | 51 | 51 | 51 | reproduced by A and B |
| 181 | Year table, AQI 401 or more | 2026, written formula | 5 | 5 | 5 | reproduced by A and B |
| 182 | Year table, AQI 401 or more | Total, bulletin | 133 | 133 | 133 | reproduced by A and B |
| 183 | Year table, AQI 401 or more | Total, USA method on India's index | 1032 | 1032 | 1032 | reproduced by A and B |
| 184 | Year table, AQI 401 or more | Total, written formula | 230 | 230 | 230 | reproduced by A and B |
| 185 | Year table, AQI 401 or more | Since 1 Oct 2022, bulletin | 47 | 47 | 47 | reproduced by A and B |
| 186 | Year table, AQI 401 or more | Since 1 Oct 2022, USA method on India's index | 420 | 420 | 420 | reproduced by A and B |
| 187 | Year table, AQI 401 or more | Since 1 Oct 2022, written formula | 90 | 90 | 90 | reproduced by A and B |
| 188 | Year table, AQI above 450 | 2017, bulletin | 6 | 6 | 6 | reproduced by A and B |
| 189 | Year table, AQI above 450 | 2017, USA method on India's index | 110 | 110 | 110 | reproduced by A and B |
| 190 | Year table, AQI above 450 | 2017, written formula | 7 | 7 | 7 | reproduced by A and B |
| 191 | Year table, AQI above 450 | 2018, bulletin | 0 | 0 | 0 | reproduced by A and B |
| 192 | Year table, AQI above 450 | 2018, USA method on India's index | 113 | 113 | 113 | reproduced by A and B |
| 193 | Year table, AQI above 450 | 2018, written formula | 9 | 9 | 9 | reproduced by A and B |
| 194 | Year table, AQI above 450 | 2019, bulletin | 5 | 5 | 5 | reproduced by A and B |
| 195 | Year table, AQI above 450 | 2019, USA method on India's index | 69 | 69 | 69 | reproduced by A and B |
| 196 | Year table, AQI above 450 | 2019, written formula | 15 | 15 | 15 | reproduced by A and B |
| 197 | Year table, AQI above 450 | 2020, bulletin | 2 | 2 | 2 | reproduced by A and B |
| 198 | Year table, AQI above 450 | 2020, USA method on India's index | 53 | 53 | 53 | reproduced by A and B |
| 199 | Year table, AQI above 450 | 2020, written formula | 12 | 12 | 12 | reproduced by A and B |
| 200 | Year table, AQI above 450 | 2021, bulletin | 3 | 3 | 3 | reproduced by A and B |
| 201 | Year table, AQI above 450 | 2021, USA method on India's index | 62 | 62 | 62 | reproduced by A and B |
| 202 | Year table, AQI above 450 | 2021, written formula | 10 | 10 | 10 | reproduced by A and B |
| 203 | Year table, AQI above 450 | 2022, bulletin | 0 | 0 | 0 | reproduced by A and B |
| 204 | Year table, AQI above 450 | 2022, USA method on India's index | 96 | 96 | 96 | reproduced by A and B |
| 205 | Year table, AQI above 450 | 2022, written formula | 3 | 3 | 3 | reproduced by A and B |
| 206 | Year table, AQI above 450 | 2023, bulletin | 2 | 2 | 2 | reproduced by A and B |
| 207 | Year table, AQI above 450 | 2023, USA method on India's index | 68 | 68 | 68 | reproduced by A and B |
| 208 | Year table, AQI above 450 | 2023, written formula | 8 | 8 | 8 | reproduced by A and B |
| 209 | Year table, AQI above 450 | 2024, bulletin | 3 | 3 | 3 | reproduced by A and B |
| 210 | Year table, AQI above 450 | 2024, USA method on India's index | 81 | 81 | 81 | reproduced by A and B |
| 211 | Year table, AQI above 450 | 2024, written formula | 11 | 11 | 11 | reproduced by A and B |
| 212 | Year table, AQI above 450 | 2025, bulletin | 1 | 1 | 1 | reproduced by A and B |
| 213 | Year table, AQI above 450 | 2025, USA method on India's index | 70 | 70 | 70 | reproduced by A and B |
| 214 | Year table, AQI above 450 | 2025, written formula | 5 | 5 | 5 | reproduced by A and B |
| 215 | Year table, AQI above 450 | 2026, bulletin | 0 | 0 | 0 | reproduced by A and B |
| 216 | Year table, AQI above 450 | 2026, USA method on India's index | 38 | 38 | 38 | reproduced by A and B |
| 217 | Year table, AQI above 450 | 2026, written formula | 1 | 1 | 1 | reproduced by A and B |
| 218 | Year table, AQI above 450 | Total, bulletin | 22 | 22 | 22 | reproduced by A and B |
| 219 | Year table, AQI above 450 | Total, USA method on India's index | 760 | 760 | 760 | reproduced by A and B |
| 220 | Year table, AQI above 450 | Total, written formula | 81 | 81 | 81 | reproduced by A and B |
| 221 | Year table, AQI above 450 | Since 1 Oct 2022, bulletin | 6 | 6 | 6 | reproduced by A and B |
| 222 | Year table, AQI above 450 | Since 1 Oct 2022, USA method on India's index | 296 | 296 | 296 | reproduced by A and B |
| 223 | Year table, AQI above 450 | Since 1 Oct 2022, written formula | 28 | 28 | 28 | reproduced by A and B |
| 224 | Note under the year tables, December 2021 | hourly NO2 readings in December 2021 | 37 | 37 | 37 | reproduced by A and B |
| 225 | Note under the year tables, December 2021 | hourly CO readings in December 2021 | 0 | 0 | 0 | reproduced by A and B |
| 226 | Note under the year tables, December 2021 | hourly ozone readings in December 2021 | 0 | 0 | 0 | reproduced by A and B |
| 227 | Note under the year tables, December 2021 | hourly SO2 readings in December 2021 | 0 | 0 | 0 | reproduced by A and B |
| 228 | Note under the year tables, December 2021 | bulletin days at 301 or more in December 2021 | 21 | 21 | 21 | reproduced by A and B |
| 229 | Note under the year tables, December 2021 | bulletin days at 401 or more in December 2021 | 7 | 7 | 7 | reproduced by A and B |
| 230 | Note under the year tables, December 2021 | bulletin days above 450 in December 2021 | 1 | 1 | 1 | reproduced by A and B |
| 231 | Note under the year tables, December 2021 | highest bulletin in December 2021 | 459 | 459 | 459 | reproduced by A and B |
| 232 | Note under the year tables, December 2021 | day of the month (a number from 1 to 31) in December 2021 with that figure | 26 | 26 | 26 | reproduced by A and B |
| 233 | Note under the year tables, December 2021 | bulletin days at 401 or more in all of 2021 | 24 | 24 | 24 | reproduced by A and B |
| 234 | Note under the year tables, December 2021 | days at 401 or more in CPCB's own daily city file for 2021 | 24 | 24 | 24 | reproduced by A and B |
| 235 | Note under the year tables, December 2021 | hourly CO, ozone and SO2 readings in October and November 2021 | 0 | 0 | 0 | reproduced by A and B |
| 236 | Table of the five figures before the Court | 2024-11-30 bulletin | 346 | 346 | 346 | reproduced by A and B |
| 237 | Table of the five figures before the Court | 2024-11-30 hour-by-hour, calculator form, each hour held at 500 | 350.7 | 350.7 | 350.7 | reproduced by A and B |
| 238 | Table of the five figures before the Court | 2024-11-30 written formula, calculator form | 372.2 | 372.2 | 372.2 | reproduced by A and B |
| 239 | Table of the five figures before the Court | 2024-11-30 written formula, page 37 form | 372.8 | 372.8 | 372.8 | reproduced by A and B |
| 240 | Table of the five figures before the Court | 2024-12-01 bulletin | 285 | 285 | 285 | reproduced by A and B |
| 241 | Table of the five figures before the Court | 2024-12-01 hour-by-hour, calculator form, each hour held at 500 | 286.0 | 286.0 | 286.0 | reproduced by A and B |
| 242 | Table of the five figures before the Court | 2024-12-01 written formula, calculator form | 314.6 | 314.6 | 314.6 | reproduced by A and B |
| 243 | Table of the five figures before the Court | 2024-12-01 written formula, page 37 form | 315.3 | 315.3 | 315.3 | reproduced by A and B |
| 244 | Table of the five figures before the Court | 2024-12-02 bulletin | 280 | 280 | 280 | reproduced by A and B |
| 245 | Table of the five figures before the Court | 2024-12-02 hour-by-hour, calculator form, each hour held at 500 | 282.2 | 282.2 | 282.2 | reproduced by A and B |
| 246 | Table of the five figures before the Court | 2024-12-02 written formula, calculator form | 305.5 | 305.5 | 305.5 | reproduced by A and B |
| 247 | Table of the five figures before the Court | 2024-12-02 written formula, page 37 form | 306.3 | 306.3 | 306.3 | reproduced by A and B |
| 248 | Table of the five figures before the Court | 2024-12-03 bulletin | 268 | 268 | 268 | reproduced by A and B |
| 249 | Table of the five figures before the Court | 2024-12-03 hour-by-hour, calculator form, each hour held at 500 | 268.0 | 268.0 | 268.0 | reproduced by A and B |
| 250 | Table of the five figures before the Court | 2024-12-03 written formula, calculator form | 293.0 | 293.0 | 293.0 | reproduced by A and B |
| 251 | Table of the five figures before the Court | 2024-12-03 written formula, page 37 form | 293.5 | 293.5 | 293.5 | reproduced by A and B |
| 252 | Table of the five figures before the Court | 2024-12-04 bulletin | 178 | 178 | 178 | reproduced by A and B |
| 253 | Table of the five figures before the Court | 2024-12-04 hour-by-hour, calculator form, each hour held at 500 | 177.4 | 177.4 | 177.4 | reproduced by A and B |
| 254 | Table of the five figures before the Court | 2024-12-04 written formula, calculator form | 177.8 | 177.8 | 177.8 | reproduced by A and B |
| 255 | Table of the five figures before the Court | 2024-12-04 written formula, page 37 form | 178.4 | 178.4 | 178.4 | reproduced by A and B |
| 256 | Table of the figures recited in CAQM's orders | 2024-12-05 CPCB's 4 PM bulletin | 165 | 165 | 165 | reproduced by A and B |
| 257 | Table of the figures recited in CAQM's orders | 2024-12-05 written formula, calculator form, held at 500, whole number | 163 | 163 | 163 | reproduced by A and B |
| 258 | Table of the figures recited in CAQM's orders | 2024-12-16 CPCB's 4 PM bulletin | 379 | 379 | 379 | reproduced by A and B |
| 259 | Table of the figures recited in CAQM's orders | 2024-12-16 written formula, calculator form, held at 500, whole number | 400 | 400 | 400 | reproduced by A and B |
| 260 | Table of the figures recited in CAQM's orders | 2024-12-24 CPCB's 4 PM bulletin | 369 | 369 | 369 | reproduced by A and B |
| 261 | Table of the figures recited in CAQM's orders | 2024-12-24 written formula, calculator form, held at 500, whole number | 374 | 374 | 374 | reproduced by A and B |
| 262 | Table of the figures recited in CAQM's orders | 2024-12-27 CPCB's 4 PM bulletin | 353 | 353 | 353 | reproduced by A and B |
| 263 | Table of the figures recited in CAQM's orders | 2024-12-27 written formula, calculator form, held at 500, whole number | 368 | 368 | 368 | reproduced by A and B |
| 264 | Table of the figures recited in CAQM's orders | 2025-01-03 CPCB's 4 PM bulletin | 371 | 371 | 371 | reproduced by A and B |
| 265 | Table of the figures recited in CAQM's orders | 2025-01-03 written formula, calculator form, held at 500, whole number | 379 | 379 | 379 | reproduced by A and B |
| 266 | Table of the figures recited in CAQM's orders | 2025-01-05 CPCB's 4 PM bulletin | 339 | 339 | 339 | reproduced by A and B |
| 267 | Table of the figures recited in CAQM's orders | 2025-01-05 written formula, calculator form, held at 500, whole number | 354 | 354 | 354 | reproduced by A and B |
| 268 | Table of the figures recited in CAQM's orders | 2025-01-08 CPCB's 4 PM bulletin | 297 | 297 | 297 | reproduced by A and B |
| 269 | Table of the figures recited in CAQM's orders | 2025-01-08 written formula, calculator form, held at 500, whole number | 303 | 303 | 303 | reproduced by A and B |
| 270 | Table of the figures recited in CAQM's orders | 2025-01-09 CPCB's 4 PM bulletin | 357 | 357 | 357 | reproduced by A and B |
| 271 | Table of the figures recited in CAQM's orders | 2025-01-09 written formula, calculator form, held at 500, whole number | 382 | 382 | 382 | reproduced by A and B |
| 272 | Table of the figures recited in CAQM's orders | 2025-01-12 CPCB's 4 PM bulletin | 278 | 278 | 278 | reproduced by A and B |
| 273 | Table of the figures recited in CAQM's orders | 2025-01-12 written formula, calculator form, held at 500, whole number | 286 | 286 | 286 | reproduced by A and B |
| 274 | Table of the figures recited in CAQM's orders | 2025-01-14 CPCB's 4 PM bulletin | 275 | 275 | 275 | reproduced by A and B |
| 275 | Table of the figures recited in CAQM's orders | 2025-01-14 written formula, calculator form, held at 500, whole number | 281 | 281 | 281 | reproduced by A and B |
| 276 | Table of the figures recited in CAQM's orders | 2025-01-15 CPCB's 4 PM bulletin | 386 | 386 | 386 | reproduced by A and B |
| 277 | Table of the figures recited in CAQM's orders | 2025-01-15 written formula, calculator form, held at 500, whole number | 413 | 413 | 413 | reproduced by A and B |
| 278 | Table of the figures recited in CAQM's orders | 2025-01-16 CPCB's 4 PM bulletin | 302 | 302 | 302 | reproduced by A and B |
| 279 | Table of the figures recited in CAQM's orders | 2025-01-16 written formula, calculator form, held at 500, whole number | 312 | 312 | 312 | reproduced by A and B |
| 280 | Table of the figures recited in CAQM's orders | 2025-01-17 CPCB's 4 PM bulletin | 289 | 289 | 289 | reproduced by A and B |
| 281 | Table of the figures recited in CAQM's orders | 2025-01-17 written formula, calculator form, held at 500, whole number | 309 | 309 | 309 | reproduced by A and B |
| 282 | Table of the figures recited in CAQM's orders | 2025-01-28 CPCB's 4 PM bulletin | 276 | 276 | 276 | reproduced by A and B |
| 283 | Table of the figures recited in CAQM's orders | 2025-01-28 written formula, calculator form, held at 500, whole number | 277 | 277 | 277 | reproduced by A and B |
| 284 | Table of the figures recited in CAQM's orders | 2025-01-29 CPCB's 4 PM bulletin | 365 | 365 | 365 | reproduced by A and B |
| 285 | Table of the figures recited in CAQM's orders | 2025-01-29 written formula, calculator form, held at 500, whole number | 392 | 392 | 392 | reproduced by A and B |
| 286 | Table of the figures recited in CAQM's orders | 2025-02-03 CPCB's 4 PM bulletin | 286 | 286 | 286 | reproduced by A and B |
| 287 | Table of the figures recited in CAQM's orders | 2025-02-03 written formula, calculator form, held at 500, whole number | 286 | 286 | 286 | reproduced by A and B |
| 288 | Table of the figures recited in CAQM's orders | 2025-02-24 CPCB's 4 PM bulletin | 186 | 186 | 186 | reproduced by A and B |
| 289 | Table of the figures recited in CAQM's orders | 2025-02-24 written formula, calculator form, held at 500, whole number | 187 | 187 | 187 | reproduced by A and B |
| 290 | Table of the figures recited in CAQM's orders | 2025-05-16 CPCB's 4 PM bulletin | 278 | 278 | 278 | reproduced by A and B |
| 291 | Table of the figures recited in CAQM's orders | 2025-05-16 written formula, calculator form, held at 500, whole number | 277 | 277 | 277 | reproduced by A and B |
| 292 | Table of the figures recited in CAQM's orders | 2025-11-10 CPCB's 4 PM bulletin | 362 | 362 | 362 | reproduced by A and B |
| 293 | Table of the figures recited in CAQM's orders | 2025-11-10 written formula, calculator form, held at 500, whole number | 381 | 381 | 381 | reproduced by A and B |
| 294 | Table of the figures recited in CAQM's orders | 2025-12-10 CPCB's 4 PM bulletin | 259 | 259 | 259 | reproduced by A and B |
| 295 | Table of the figures recited in CAQM's orders | 2025-12-10 written formula, calculator form, held at 500, whole number | 280 | 280 | 280 | reproduced by A and B |
| 296 | Table of the figures recited in CAQM's orders | 2025-12-11 CPCB's 4 PM bulletin | 307 | 307 | 307 | reproduced by A and B |
| 297 | Table of the figures recited in CAQM's orders | 2025-12-11 written formula, calculator form, held at 500, whole number | 327 | 327 | 327 | reproduced by A and B |
| 298 | Table of the figures recited in CAQM's orders | 2025-12-12 CPCB's 4 PM bulletin | 349 | 349 | 349 | reproduced by A and B |
| 299 | Table of the figures recited in CAQM's orders | 2025-12-12 written formula, calculator form, held at 500, whole number | 376 | 376 | 376 | reproduced by A and B |
| 300 | Table of the figures recited in CAQM's orders | 2025-12-13 CPCB's 4 PM bulletin | 431 | 431 | 431 | reproduced by A and B |
| 301 | Table of the figures recited in CAQM's orders | 2025-12-13 written formula, calculator form, held at 500, whole number | 465 | 465 | 465 | reproduced by A and B |
| 302 | Table of the figures recited in CAQM's orders | 2026-01-16 CPCB's 4 PM bulletin | 354 | 354 | 354 | reproduced by A and B |
| 303 | Table of the figures recited in CAQM's orders | 2026-01-16 written formula, calculator form, held at 500, whole number | 361 | 361 | 361 | reproduced by A and B |
| 304 | Table of the figures recited in CAQM's orders | 2026-01-17 CPCB's 4 PM bulletin | 400 | 400 | 400 | reproduced by A and B |
| 305 | Table of the figures recited in CAQM's orders | 2026-01-17 written formula, calculator form, held at 500, whole number | 441 | 441 | 441 | reproduced by A and B |
| 306 | Table of the figures recited in CAQM's orders | 2026-10-20 CPCB's 4 PM bulletin | 179 | 179 | 179 | reproduced by A and B |
| 307 | Table of the figures recited in CAQM's orders | 2026-10-20 written formula, calculator form, held at 500, whole number | 180 | 180 | 180 | reproduced by A and B |
| 308 | Table of the figures recited in CAQM's orders | 2026-10-21 CPCB's 4 PM bulletin | 245 | 245 | 245 | reproduced by A and B |
| 309 | Table of the figures recited in CAQM's orders | 2026-10-21 written formula, calculator form, held at 500, whole number | 264 | 264 | 264 | reproduced by A and B |
| 310 | Table of the figures recited in CAQM's orders | 2026-10-31 CPCB's 4 PM bulletin | 117 | 117 | 117 | reproduced by A and B |
| 311 | Table of the figures recited in CAQM's orders | 2026-10-31 written formula, calculator form, held at 500, whole number | 121 | 121 | 121 | reproduced by A and B |
| 312 | Table of the figures recited in CAQM's orders | 2026-11-01 CPCB's 4 PM bulletin | 261 | 261 | 261 | reproduced by A and B |
| 313 | Table of the figures recited in CAQM's orders | 2026-11-01 written formula, calculator form, held at 500, whole number | 271 | 271 | 271 | reproduced by A and B |
| 314 | Table of the figures recited in CAQM's orders | 2026-11-02 CPCB's 4 PM bulletin | 324 | 324 | 324 | reproduced by A and B |
| 315 | Table of the figures recited in CAQM's orders | 2026-11-02 written formula, calculator form, held at 500, whole number | 332 | 332 | 332 | reproduced by A and B |
| 316 | Table of the figures recited in CAQM's orders | 2026-11-06 CPCB's 4 PM bulletin | 382 | 382 | 382 | reproduced by A and B |
| 317 | Table of the figures recited in CAQM's orders | 2026-11-06 written formula, calculator form, held at 500, whole number | 400 | 400 | 400 | reproduced by A and B |
| 318 | Table of the figures recited in CAQM's orders | 2024-12-16 written formula to one decimal | 400.1 | 400.1 | 400.1 | reproduced by A and B |
| 319 | Table of the figures recited in CAQM's orders | 2026-11-06 written formula to one decimal | 400.3 | 400.3 | 400.3 | reproduced by A and B |
| 320 | Table of the figures recited in CAQM's orders | 2025-02-03 written formula to two decimals | 285.89 | 285.89 | 285.89 | reproduced by A and B |
| 321 | Table of the figures recited in CAQM's orders | 2025-05-16 written formula to two decimals | 276.74 | 276.74 | 276.74 | reproduced by A and B |
| 322 | Conclusion of Comparative Analysis No. 2 | CAQM figures that are a daily or 4 PM figure | 28 | 28 | 28 | reproduced by A and B |
| 323 | Conclusion of Comparative Analysis No. 2 | of those, figures equal to CPCB's 4 PM bulletin | 28 | 28 | 28 | reproduced by A and B |
| 324 | Conclusion of Comparative Analysis No. 2 | of those, days the written formula (unrounded) is higher than the bulletin | 25 | 25 | 25 | reproduced by A and B |
| 325 | Conclusion of Comparative Analysis No. 2 | of those, days the written formula (whole number) falls in the band of a higher GRAP stage | 5 | 5 | 5 | reproduced by A and B |
| 326 | Findings, fourth item | CAQM figures that are a daily or 4 PM figure | 28 | 28 | 28 | reproduced by A and B |
| 327 | Findings, fourth item | of those, figures equal to CPCB's 4 PM bulletin | 28 | 28 | 28 | reproduced by A and B |
| 328 | Findings, fourth item | of those, days the written formula (unrounded) is higher than the bulletin | 25 | 25 | 25 | reproduced by A and B |
| 329 | Findings, fourth item | of those, days the written formula (whole number) falls in the band of a higher GRAP stage | 5 | 5 | 5 | reproduced by A and B |
| 330 | Conclusion of Comparative Analysis No. 2 | of those, days the written formula (unrounded) is marginally lower than the bulletin | 3 | 3 | 3 | reproduced by A and B |
| 331 | Conclusion of Comparative Analysis No. 2 | 2025-01-08 bulletin, one of the five | 297 | 297 | 297 | reproduced by A and B |
| 332 | Conclusion of Comparative Analysis No. 2 | 2025-01-08 written formula, one of the five | 303 | 303 | 303 | reproduced by A and B |
| 333 | Conclusion of Comparative Analysis No. 2 | 2025-01-15 bulletin, one of the five | 386 | 386 | 386 | reproduced by A and B |
| 334 | Conclusion of Comparative Analysis No. 2 | 2025-01-15 written formula, one of the five | 413 | 413 | 413 | reproduced by A and B |
| 335 | Conclusion of Comparative Analysis No. 2 | 2025-01-17 bulletin, one of the five | 289 | 289 | 289 | reproduced by A and B |
| 336 | Conclusion of Comparative Analysis No. 2 | 2025-01-17 written formula, one of the five | 309 | 309 | 309 | reproduced by A and B |
| 337 | Conclusion of Comparative Analysis No. 2 | 2025-12-13 bulletin, one of the five | 431 | 431 | 431 | reproduced by A and B |
| 338 | Conclusion of Comparative Analysis No. 2 | 2025-12-13 written formula, one of the five | 465 | 465 | 465 | reproduced by A and B |
| 339 | Conclusion of Comparative Analysis No. 2 | 2026-01-17 bulletin, one of the five | 400 | 400 | 400 | reproduced by A and B |
| 340 | Conclusion of Comparative Analysis No. 2 | 2026-01-17 written formula, one of the five | 441 | 441 | 441 | reproduced by A and B |
| 341 | Conclusion of Comparative Analysis No. 2 | 5 January 2025, written formula | 354 | 354 | 354 | reproduced by A and B |
