# How every figure is worked out

This file defines, step by step, how the R code in this package turns the hourly readings into Delhi's daily
figures and then into the counts printed in the representation. Two separately written versions of the code,
in `R/A` and `R/B`, follow this definition. The section numbers below are the ones the code refers to.

## 1. The files the calculation reads

- `data/readings/readings_<year>.csv.gz` holds CPCB's hourly station readings for Delhi. Each row has four
  columns. `datetime_ist` is the start of the hour in Indian Standard Time, written `YYYY-MM-DD HH:MM:SS`.
  `station_id` names the station, and `readings_<year>.stations.csv` gives each station's name. `pollutant`
  is one of `pm25`, `pm10`, `no2`, `so2`, `co` and `o3`. `value` is the reading in micrograms per cubic metre,
  including carbon monoxide.
- `readings_2016_from_dec31.csv.gz` holds only the readings from 00:00 on 31 December 2016, because the first
  day counted, 1 January 2017, begins at 4 PM on 31 December 2016.
- `readings_2026_to_2026-11-15.csv.gz` ends with the readings of 15 November 2026.
- `data/cpcb_bulletin_delhi_4pm.csv` holds the figure CPCB's 4 PM bulletin printed for Delhi on each day from
  1 January 2017 to 15 November 2026. A blank figure has its reason in the `note` column.
- `data/cpcb_daily_city_file_delhi_2021.csv` holds CPCB's own daily file of Delhi's AQI for 2021.
- `data/caqm_recited_figures.csv` holds the AQI figures recited in the orders of the Commission for Air Quality
  Management (CAQM) that the representation examines.
- `data/letter_figures.csv` lists every figure printed in the representation, with the key under which the
  code computes it.

## 2. CPCB's breakpoints and the two forms of the conversion

### 2.1 The breakpoints

Each pollutant has six bands. A concentration from the lower edge to the upper edge of a band is converted to
an index value within that band. Carbon monoxide is in milligrams per cubic metre for this purpose, so its
readings are divided by 1,000 before conversion. Every other pollutant is in micrograms per cubic metre.

| Pollutant | Band upper edges (concentration) |
|---|---|
| PM2.5 | 30, 60, 90, 120, 250, 380 |
| PM10 | 50, 100, 250, 350, 430, 510 |
| NO2 | 40, 80, 180, 280, 400, 500 |
| SO2 | 40, 80, 380, 800, 1600, 2000 |
| CO (mg/m3) | 1, 2, 10, 17, 34, 50 |
| Ozone | 50, 100, 168, 208, 748, 1000 |

Each band's lower edge is the upper edge of the band below it, and the first band starts at 0. The index's
upper edges for the six bands are 50, 100, 200, 300, 400 and 500. A concentration belongs to the first band
whose upper edge is at or above it, so a value exactly on an edge belongs to the lower band. A concentration
of 0 belongs to the first band, and a negative value has no index.

### 2.2 The calculator form

This is the form used in CPCB's AQI Calculator spreadsheet. The index's lower edges for the six bands are 0,
50, 100, 200, 300 and 400. Within a band,

    index = I_lo + (I_hi - I_lo) / (C_hi - C_lo) x (C - C_lo)

Above the top band's upper edge, the top band's straight line carries on, so the result can pass 500. "Held at
500" means the result is then replaced by 500 whenever it is above 500.

### 2.3 The page 37 form

This is the form printed on page 37 of CPCB's report "National Air Quality Index" (CUPS/82/2014-15). The
index's lower edges for the six bands are 0, 51, 101, 201, 301 and 401, and the same straight-line equation is
used within a band. At or above the top band's upper edge the index is 500.

### 2.4 Rounding

Whenever a concentration is converted into a sub-index for the daily calculation (sections 5 to 8), the result
is rounded to a whole number at once. R's `round()` is used throughout, which rounds an exact half to the even
number. Section 11 says where a figure is kept unrounded instead.

A sub-index is sometimes exactly a half when it is worked out by hand, for example 119.5. A computer stores
such a result a tiny amount above or below the half, depending on the order in which it added up the readings,
so `round()` can then give either whole number. In this package that happens to one station on about one day
in four hundred. It moves that day's city figure by one point divided by the number of stations, about 0.03,
and it changes no count and no figure printed in the representation. `VERIFICATION_REPORT.md` lists the days.

## 3. Reading and cleaning the hourly readings

Each yearly file is read and cleaned on its own, in this order.

1. Each `pollutant` code is mapped to its pollutant, and each `datetime_ist` is read as a time in Indian
   Standard Time.
2. Until 29 June 2026, carbon monoxide at two stations was stored in milligrams under a microgram label. For
   the station ids `site_1434`, `site_1432`, `kg_DL020` and `kg_DL023` (Wazirpur and Sonia Vihar under their two
   ids each), every carbon monoxide reading timed before 00:00 on 29 June 2026 is multiplied by 1,000.
3. Carbon monoxide readings above 0 are then grouped by station and by calendar day of their time. On any
   station-day with at least 6 such readings whose median is below 50, every carbon monoxide reading of that
   station-day below 50 is removed. This removes the same unit fault where it appears at other stations.
4. A reading is kept only if it is above 0 and below 1,000. For carbon monoxide the upper limit is 50,000.
5. Each reading is assigned to the hour in which it was taken. A station may have more than one reading for the
   same pollutant and hour.

For a year Y, the calculation uses the cleaned readings of file Y together with the cleaned readings of file
Y - 1 timed at or after 00:00 on 31 December of year Y - 1. Year Y's days are worked out from these readings
only.

## 4. The 8-hour averages of carbon monoxide and ozone

For each station, each hour's value is the mean of that hour's readings. The hours run from the first to the
last hour with a reading of that pollutant at any station in year Y's readings, and the same run of hours is
used for every station. A station whose own readings stop early therefore still has 8-hour averages for the
hours after its last reading, and each is valid or not by the rule that follows. For each station and each
hour h in that run, the 8-hour average ending at hour h is the mean of the hourly values present in the hours
h - 7 to h. It is valid only if at least 6 of those 8 hours have a value.

## 5. The written order: each station's value for each pollutant

The day D is the 24 hours from 4 PM on day D - 1 to 4 PM on day D. In terms of hour starts, these are the hours
from 16:00 on D - 1 to 15:00 on D. A day is worked out only if year Y's readings reach at least the hour
starting 15:00 on day D.

- **PM2.5, PM10, NO2 and SO2.** A station's value is the mean of all its readings of that pollutant in the 24
  hours, taken reading by reading. It counts only if the readings fall in at least 16 different hours.
- **CO and ozone.** A station's value is the highest valid 8-hour average whose 8 hours all lie inside the 24
  hours, which means the averages ending at the hours from 23:00 on D - 1 to 15:00 on D. It counts only if the
  station has readings of that pollutant in at least 16 different hours of the 24.

The written order then converts each station value once, as in section 2, into a whole-number sub-index.

## 6. The hour-by-hour order

This is the calculation that converts each hour first.

- **PM2.5, PM10, NO2 and SO2.** For each station and hour, the hour's value is the mean of that hour's readings.
  Each hour's value is converted into a whole-number sub-index. The station's sub-index for the day is the mean
  of its hourly sub-indices, rounded to a whole number. It counts only if the station has at least 16 hours.
  Under the calculator form held at 500, each hourly sub-index is held at 500 before the mean is taken.
- **CO and ozone.** The station's sub-index is the 8-hour average ending at the hour starting 15:00 on day D,
  converted once into a whole number. It counts only if that average is valid and the station has readings in at
  least 16 different hours of the 24.

## 7. A station's figure and the city's figure

A station's figure is its highest sub-index for the day. A station counts only if it has a sub-index for at
least three pollutants and at least one of them is PM2.5 or PM10. The city's figure is the mean of the figures
of the stations that count. It is not rounded at this step.

Four city figures are worked out for each day:

| Column | Order | Form |
|---|---|---|
| `doc_page37` | written order (section 5) | page 37 form |
| `rec_page37` | hour-by-hour order (section 6) | page 37 form |
| `doc_calc_held` | written order | calculator form, held at 500 |
| `rec_calc_hour` | hour-by-hour order | calculator form, each hour held at 500 |

The four columns are filled only on a day when both `doc_page37` and `rec_page37` have at least one station that
counts. The columns `n_doc_page37`, `n_rec_page37`, `n_doc_calc` and `n_rec_calc` give the number of stations
behind each figure. On a day when the four figure columns are not filled, these four count columns are left
blank too.

## 8. The United States method on India's index

The United States Environmental Protection Agency's rule (40 CFR Part 58, Appendix G, section 3.4(a)) converts
the highest monitor's concentration. Applied to India's index, the day's figure is worked out as follows. For each
pollutant, take the highest station value of section 5 among all stations. This step has no three-pollutant rule.
Convert each of those values once by the calculator form, held at 500, into a whole number. The day's figure,
`usa_all`, is the highest of these. It is worked out on every day that has at least one station value.
`n_pm_stations` is the number of stations with a PM2.5 or PM10 value that day.

## 9. The Bawana example, 20 October 2026

Bawana is station `site_1560`. Its PM2.5 hourly values in the 24 hours to 4 PM on 20 October 2026 are the means of
each hour's readings after the cleaning of section 3. The figures are the number of hours, whether the hour
starting 16:00 on 19 October has a value, the lowest and highest hourly value, their sum and mean, the page 37
sub-index of the mean, and the sum and mean of the hourly page 37 sub-indices. For this example only, the hourly
sub-indices are kept unrounded, and the totals are rounded as the letter prints them.

## 10. The counts

1. **Days counted.** A day from 1 January 2017 to 15 November 2026 is counted if it has a bulletin figure, a
   `doc_calc_held` figure and a `usa_all` figure. The other days are the days left out.
2. **Rounding.** `doc_calc_held` and `usa_all` are rounded to whole numbers with `round()` before any comparison.
   The bulletin is already a whole number.
3. **Lines.** "301 or more" means above 300. "401 or more" means above 400. "Above 450" and "above 350" mean
   exactly that. The keys use 301, 401, 451 and 351 for these four lines.
4. **Periods.** `all` is 1 January 2017 to 15 November 2026. `since2022` is 1 October 2022 to 15 November 2026.
   `court` is 5 December 2024 to 16 February 2025. `year_<Y>` is the calendar year Y, and 2026 ends on
   15 November.
5. **Methods.** `bulletin`, `usa` and `formula` count the days on which that figure is above the line.
   `formula_only` counts the days on which the written formula is above the line and the bulletin is not.
   `bulletin_only` counts the days on which the bulletin is above the line and the written formula is not.
6. **Days above 300 since 2018.** `vp_days_from2018` counts the counted days from 1 January 2018 to
   15 November 2026 on which the bulletin is above 300. `vp_days_formula_higher` counts those on which the
   rounded `doc_calc_held` is higher than the bulletin.

## 11. The other figures

- **The scale and the two illustrations** use only the calculator form of section 2.2, with nothing rounded
  until the figure is printed. Illustration No. 1 has 20 hours at 300 and 4 hours at 600 micrograms per cubic
  metre. Illustration No. 2 has 20 hours at 300 and 4 hours at 3,800. In the hour-by-hour working, each hour's
  index is held at 500. `ill1_hourly_sum_1dp` and `ill1_hourly_mean_1dp` take each hourly index to one decimal
  place first, as the letter's own working does. `ill1_difference` is the difference of the two whole numbers.
- **December 2021.** The reading counts are rows of `readings_2021.csv.gz` timed in December 2021 (or in October
  and November 2021), before any cleaning. The bulletin counts and the highest bulletin come from
  `cpcb_bulletin_delhi_4pm.csv`. `y2021_cpcb_file_401` counts the days above 400 in CPCB's own daily file.
- **The CAQM table.** For each date, the bulletin is the bulletin file's figure and the written formula is
  `doc_calc_held`. Among the rows whose order recites a daily or 4 PM figure, the code counts the figures equal
  to the bulletin, and the days on which the written formula, unrounded, is higher or lower than the bulletin.
  The representation prints the unrounded figure beside the whole number where the two differ in this way, for
  example 286 (285.89) against a bulletin of 286, and calls such a day "marginally lower". The code then rounds
  the written formula to a whole number with `round()` and counts the days on which that whole number falls in
  the band of a higher stage of the Graded Response Action Plan (GRAP). The GRAP bands are 200 or below, 201 to
  300, 301 to 400, 401 to 450, and above 450.
- **Categories.** A whole number is Good from 0 to 50, Satisfactory from 51 to 100, Moderate from 101 to 200,
  Poor from 201 to 300, Very Poor from 301 to 400, and Severe from 401 to 500.
