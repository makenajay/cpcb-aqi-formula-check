# Delhi's daily AQI: the data and R code behind a representation to CPCB

This repository holds the data and the R code behind every figure in a representation by Shri Ajay Maken,
Member of Parliament, to the Chairman of the Central Pollution Control Board (CPCB). The representation is
titled "Discrepancies in the computation and reporting of the National Air Quality Index". Its day counts run
to 15 November 2026, and every file here stops at that date.

A check of this kind is possible because CPCB publishes so much. CPCB's monitors record Delhi's air every hour,
and CPCB makes those readings public. Its report "National Air Quality Index" (CUPS/82/2014-15) and its AQI
Calculator spreadsheet set out the method in writing, and its 4 PM bulletin prints the city's figure every
day. Every figure in the representation is worked out from these public sources and from the published orders of
the Commission for Air Quality Management (CAQM), and the code that does it is published here in full.

## The result of the check

Two versions of the R code were written separately, from one written definition of the method in `METHOD.md`.
The writer of the second version saw only that definition, the data and the list of figures to be worked out,
without their values. That writer never saw the first version, the representation, or the record from which
the representation was first counted. Both versions reproduce all 341 figures that the
representation prints.[^1]

| What was compared | What the comparison found |
|---|---|
| The 341 figures printed in the representation | Both versions reproduce every one of the 341 figures. |
| Version A against version B, day by day | The two agree on every day but nine, and on those nine days the city figure moves by about 0.03. |
| Each version against the record from which the representation was first counted | Version A agrees on every day but two, and version B differs on those two days and on the nine days above, each time by the same small amount. |

The small differences on those days all have one cause.[^2] Worked out by hand, one station's sub-index on such
a day is exactly a half, for example 119.5. A computer stores that result a hair above or below the half, so
one calculation rounds it to 119 and another to 120. None of these differences changes a count or a
figure in the representation. `VERIFICATION_REPORT.md` lists every figure and every such day.

## What the representation compares

CPCB's written method converts each pollutant's 24-hour average at a station into a sub-index, which is a
number on the AQI scale. A station's AQI is the highest of its sub-indices, and the city's figure is the average
over the stations. The representation sets the figure that this written method gives beside the figure that
CPCB's 4 PM bulletin prints for the same day.

One station on one day shows why the order of the steps matters. At Bawana on 20 October 2026, PM2.5 was
recorded in 23 of the 24 hours to 4 PM. The 23 hourly readings average 128.13 micrograms per cubic metre, and
that average converts to a sub-index of 307, in the Very Poor category. When each hour is converted first and
the 23 hourly sub-indices are then averaged, the result is 270, in the Poor category.[^3] The readings are the
same in both cases, and only the order of the steps differs.

Across Delhi, the counts for the period from 1 October 2022 to 15 November 2026 are set out below. They cover
the 1,501 days of that period on which the bulletin and both calculated figures exist.[^4]

| Line on the AQI scale | Days above the line by the written method | Days above the line in the 4 PM bulletin |
|---|---|---|
| 301 or more (Very Poor or worse) | 376 | 328 |
| 401 or more (Severe) | 90 | 47 |
| Above 450 | 28 | 6 |

Here the written method is worked out in the form of CPCB's AQI Calculator, with each sub-index held at 500
(`METHOD.md`, sections 2.2 and 5). `VERIFICATION_REPORT.md` lists the same counts for each year since 2017,
together with every other figure in the representation.

## What this repository does not say

Nothing here suggests that any reading was altered, or that any figure was chosen with a purpose in mind. The
repository shows the figure that each order of calculation gives from the same readings, so that anyone can see
where the two differ. The Bawana example shows one way in which the order of the steps changes the
result.

## What stays the same

- The code uses CPCB's hourly readings as CPCB published them, apart from the cleaning steps described below.
- CPCB's breakpoints for the six pollutants, and its six categories from Good to Severe, are used unchanged.
- A station's 24-hour figure counts only when it rests on at least 16 hours of readings, as CPCB's rule requires.
- A station counts only when it has at least three pollutants, one of them PM2.5 or PM10, as CPCB's rule requires.
- Each day is the 24 hours to 4 PM, which is the period of CPCB's daily bulletin.

## What is in the repository

| Path | What it holds |
|---|---|
| `METHOD.md` | This file is the definition that both versions follow, step by step. |
| `data/readings/` | These are CPCB's hourly station readings for Delhi, one compressed file for each year from 2017 to 15 November 2026, each with a file of station names. |
| `data/cpcb_bulletin_delhi_4pm.csv` | This file gives the figure CPCB's 4 PM bulletin printed for Delhi on each day, with the bulletin file it was read from. Where no figure was read, the reason is given. |
| `data/cpcb_daily_city_file_delhi_2021.csv` | This is CPCB's own daily file of Delhi's AQI for 2021. |
| `data/caqm_recited_figures.csv` | This file holds the AQI figures recited in the orders of CAQM that the representation examines. |
| `data/letter_figures.csv` | This is the register of all 341 figures printed in the representation, saying where each appears and under which key the code computes it. |
| `data/office_record_2026-11-15/` | These are the daily figures of 15 November 2026 from which the representation was first counted, kept as a third point of comparison. The code and `VERIFICATION_REPORT.md` call them "the office record". |
| `R/A/` and `R/B/` | These folders hold the two versions of the code. `R/B/NOTES_B.md` records each point on which the writer of version B had to choose how to read `METHOD.md`. |
| `R/verify.R` | This script compares the representation, version A, version B and the record of 15 November 2026. |
| `R/tools/make_readings_extract.R` | This script cut each readings file from its source file. |
| `results/A/` and `results/B/` | These folders hold each version's daily city figures and its value for every figure in the register. |
| `results/verification_*.csv` and `VERIFICATION_REPORT.md` | These files give the result of the check, figure by figure and day by day. |
| `SHA256SUMS` | This file gives a checksum for every other file. |

## How to run the check again

Install R (version 4.6.0 was used) with three packages: data.table (1.18.4), R.utils (2.13.0, which lets
data.table read the compressed files) and lubridate (1.9.5). Then run these five commands, in this order, from
the top folder of the repository:

```
Rscript R/A/run_A.R
Rscript R/A/figures_A.R
Rscript R/B/run_B.R
Rscript R/B/figures_B.R
Rscript R/verify.R
```

On the computer that produced these results, version A took about 14 minutes and version B about 3 minutes.
Each run writes its files into `results/` again, and the last command writes `VERIFICATION_REPORT.md` again.

## How the readings were prepared

Each readings file keeps four columns from its source, which are the hour, the station, the pollutant and the
value. A row labelled in any unit other than micrograms per cubic metre is left out. The calculation code does
every other step in the open, as `METHOD.md` section 3 sets out. It removes readings of zero or less, and also
readings of 1,000 or more, or 50,000 or more for carbon monoxide. Until 29 June 2026, carbon monoxide at
Wazirpur and Sonia Vihar was stored in milligrams under a microgram label, so the code multiplies those readings
by 1,000.

## Where the data came from, and the licences

CPCB is the original provider of every hourly reading in this repository. The readings reached this repository
through the compilations named below.

| Data | Where it was taken from | Terms of that source |
|---|---|---|
| Readings from 31 December 2016 to the end of 2017 | The Kaggle dataset "Delhi Air Quality: CPCB Station Data" (2010 to 2026) by yug201, Version 1, at kaggle.com/datasets/yug201/delhi-air-quality-cpcb-hourly-2010-2026 | The dataset asks users to cite CPCB as the original data provider and to cite the dataset version. |
| Readings for 2018 to 2021, and from 2023 to 15 November 2026 | The public data service of the Centre for Research on Energy and Clean Air (CREA), at api.energyandcleanair.org | CREA's data products page says that its tools are "all free for you to use and share". |
| Readings for 2022 | The Kaggle dataset "Time series air quality data of India (2010-2023)" by abhisheksjha | The dataset is under the licence CC BY-NC-SA 4.0. |
| The 4 PM bulletin figures | CPCB's daily AQI bulletins, each named in the file | These are public documents of CPCB. |
| CPCB's daily file for 2021 | CPCB's daily city-level AQI file for Delhi | This is a public document of CPCB. |
| The CAQM figures | The orders of CAQM that the representation names | These are public documents of CAQM. |

The code in `R/` and the text of the Markdown files are under the MIT licence, which is in `LICENSE`. The files in
`data/` and `results/` are under CC BY-NC-SA 4.0, which is described in `data/LICENSE`. That licence is used
because the 2022 readings come from a dataset under it, and its ShareAlike term carries over to any adaptation.
The licence covers this compilation only, because the readings themselves remain CPCB's.

## This repository is read-only

Anyone can view and download the files, but only the owner can change them. To take a copy, open
the repository's page, choose Code and then Download ZIP, or run:

```
git clone https://github.com/makenajay/cpcb-aqi-formula-check.git
```

The same files are also in a public Google Drive folder, at
https://drive.google.com/drive/folders/1OquHjqWoZhhA8wNrlpfqExDVSNkxeugz, as a single ZIP file with this README beside it.

To confirm that a copy is complete and unchanged, run `sha256sum -c SHA256SUMS` from the top folder.

[^1]: `VERIFICATION_REPORT.md`, section "Result for the letter's figures", written by `R/verify.R` on
    29 November 2026. The 341 figures are listed in `data/letter_figures.csv`.
[^2]: `VERIFICATION_REPORT.md`, section "The daily figures, day by day", and
    `results/verification_daily_days.csv`, both of 29 November 2026. The comparison covers the 3,570 days on
    which the city figures exist. `METHOD.md` section 2.4 explains the exact halves.
[^3]: Rows 21 to 32 of `data/letter_figures.csv`, and `results/A/bawana_2026-10-20_hours.csv`, worked out on
    29 November 2026 from `data/readings/readings_2026_to_2026-11-15.csv.gz`, station `site_1560`, on the
    page 37 form of `METHOD.md` section 2.3.
[^4]: Rows 75 to 86 of `data/letter_figures.csv`, reproduced in `results/A/figures.csv` and
    `results/B/figures.csv` on 29 November 2026. The bulletin figures are in `data/cpcb_bulletin_delhi_4pm.csv`.
