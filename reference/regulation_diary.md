# Repeated self-reports of ten learners

`regulation_diary` contains six self-report scales answered repeatedly
by ten learners, on 78 or 79 occasions each. The ten learners are those
with the most occasions among the participants who consented to the use
of their data. The names are pseudonyms, and the dataset includes no
identifier, date, place or device measure of the original study.

The dataset illustrates continuous recurrence quantification of several
individual time series, with one series for each person and scale.

## Usage

``` r
regulation_diary
```

## Format

A data frame with 785 rows and 8 columns:

- `name`:

  Character pseudonym of the person, ten values. Pass it as `actor`.

- `occasion`:

  Integer number of the occasion within the person, consecutive from 1.
  Pass it as `order`.

- `Motivation`, `Enjoyment`, `Anxiety`, `Efficacy`, `Effort`,
  `Regulation`:

  Numeric scale scores from 0 to 100. One value of `Efficacy` and one of
  `Regulation` are missing.

## Source

Data collected by the package author. `data-raw/regulation_diary.R`
builds the dataset from the study file, which is not part of this
repository, and writes only the columns listed here.

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for one
series per person.
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for
several scales at once.

## Examples

``` r
rqa(regulation_diary,
  actor = "name", value = "Motivation", order = "occasion",
  normalize = "zscore", target_rr = 10
)
#>    unit  actor  n radius    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>   Amara  Amara 79   0.16 14.66 29.40     85   79 3.16 0.69  0.50 29.40 2.09    3  2.01 0.01  0.29
#>   Aroha  Aroha 79   0.14 15.27 30.33    101   79 2.86 0.38  0.34 42.71 2.11    4  1.99 0.01  0.24
#>  Dmitri Dmitri 79   0.16 15.37 31.18    107   79 2.79 0.32  0.29 28.88 2.07    3  2.03 0.01  0.25
#>   Kenji  Kenji 78   0.11 13.41 28.43     71   78 3.27 0.57  0.41 23.16 2.05    3  2.12 0.01  0.21
#>    Kofi   Kofi 78   0.19 14.37 29.29     81   78 3.16 0.63  0.45 32.15 2.13    4  2.04 0.01  0.34
#>   Leila  Leila 78   0.19 17.29 35.93    139   78 2.72 0.53  0.38 36.69 2.27    4  2.08 0.01  0.57
#>  Nayeli Nayeli 79   0.13 11.71 28.59     55   79 3.80 0.89  0.64 29.55 2.77    6  2.44 0.01  1.02
#>   Priya  Priya 78   0.09 12.13 30.08     69   78 3.22 0.43  0.39 36.86 2.31    5  2.48 0.01  0.65
#>    Sven   Sven 78   0.13 12.36 27.39     59   78 3.49 0.59  0.53 24.87 2.03    3  2.22 0.01  0.14
#>   Tariq  Tariq 79   0.05 20.72 57.46    267   79 2.78 0.95  0.49 57.62 2.78    6  2.77 0.01  1.17
```
