# Group regulation actions in collaborative learning

`group_regulation_long` contains coded regulation actions of students
during collaborative learning. It holds 27,533 timestamped actions by
2,000 students who worked in 200 teams of ten across three courses. The
data are an event log in long format, with one row per action.

The dataset illustrates categorical recurrence quantification. Each
student provides one sequence of actions, students of a team can be
analysed as pairs, and a team can be analysed as one multidimensional
sequence. The same dataset is distributed with the Nestimate and tna
packages.

## Usage

``` r
group_regulation_long
```

## Format

A data frame with 27,533 rows and 6 columns:

- `Actor`:

  Integer student identifier, 1 to 2,000. Pass it as `actor`.

- `Achiever`:

  Character achievement level of the student, `"High"` or `"Low"`. Teams
  1 to 100 are high achievers and teams 101 to 200 low achievers.

- `Group`:

  Numeric team identifier, 1 to 200. Each student belongs to one team.
  Pass it as `team`.

- `Course`:

  Character course identifier, `"A"`, `"B"` or `"C"`.

- `Time`:

  POSIXct time stamp of the action. Pass it as `time`.

- `Action`:

  Character regulation action, one of `adapt`, `cohesion`, `consensus`,
  `coregulate`, `discuss`, `emotion`, `monitor`, `plan` and `synthesis`.
  Pass it as `action`.

## Source

Copied unchanged from the Nestimate package (MIT licence). The copy is
made by the script `group_regulation_long.R` in `data-raw`.

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md),
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md) and
[`sync_network()`](https://pak.dynasite.org/DynRQA/reference/sync_network.md),
whose examples use these data.

## Examples

``` r
students <- subset(group_regulation_long, Group <= 5)
rqa(students, actor = "Actor", action = "Action", time = "Time")
#>  unit actor  n    RR    DET NRLINE maxL     L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>     1     1  8 21.88  57.14      1    8  8.00    0    NA     0   NA   NA  2.61 0.12    NA
#>     2     2  7 18.37  77.78      1    7  7.00    0    NA     0   NA   NA  4.23 0.14    NA
#>     3     3 26 19.82  49.25     15   26  4.40 1.25  0.90 11.94 2.00    2  2.48 0.04     0
#>     4     4 12 16.67  50.00      1   12 12.00    0    NA 25.00 2.00    2  3.00 0.08     0
#>     5     5  3 33.33 100.00      1    3  3.00    0    NA     0   NA   NA  3.00 0.33    NA
#>     6     6 18 37.04  71.67     31   18  2.77 0.75  0.54 75.00 3.00    5  1.94 0.06  0.64
#>     7     7  3 33.33 100.00      1    3  3.00    0    NA     0   NA   NA  3.00 0.33    NA
#>     8     8 25 25.76  42.86     21   25  3.29 0.50  0.46 31.06 2.00    2  1.66 0.04     0
#>     9     9  2 50.00 100.00      1    2  2.00    0    NA     0   NA   NA  2.00 0.50    NA
#>    10    10  4 25.00 100.00      1    4  4.00    0    NA     0   NA   NA  4.00 0.25    NA
#> # ... 40 more rows: summary() returns them all.
```
