# Unfold a log of timed events into a regularly sampled series of states

`event_series()` turns a log of events that have a start and a duration
(an utterance, a button press, a visit to a page) into a series with one
state per time step. One row of the result is one time step of a team,
or of an actor.

Recurrence analysis of a log treats every event as one position,
whatever its length, and leaves out the time in which nothing happens. A
regularly sampled series keeps both: an event of ten seconds fills ten
steps of one second, and the time without an event is a state of its
own. Landfair et al. (2026) call the two forms the sequential and the
time series structure of communication data, and show that the measures
of the two differ.

The result is the input of
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md), with the
states that should not count as repetition (silence) named in
`non_recurrent`. It does not say which of the two structures suits a
question: that depends on whether the timing and the duration of the
events carry meaning.

## Usage

``` r
event_series(
  data,
  actor,
  start,
  duration = NULL,
  end = NULL,
  action = NULL,
  team = NULL,
  step = 1,
  by = c("team", "actor"),
  silent = "silent"
)
```

## Arguments

- data:

  A data frame with one row per event.

- actor:

  Name of the column that identifies who produced the event.

- start:

  Name of the column with the start of each event: numbers in seconds,
  date-times (`POSIXct`), dates, or text in a standard date-time format.

- duration:

  Name of the column with the length of each event in seconds. Give
  `duration` or `end`, not both.

- end:

  Name of the column with the end of each event, in the form of `start`.

- action:

  Name of a column with the kind of each event (default `NULL`). When
  `NULL`, an actor is either active or not.

- team:

  Name of a column that identifies the team of each event (default
  `NULL`: all actors form one team). Each team has its own time axis,
  which starts at its first event.

- step:

  Length of a time step in seconds (default 1). A shorter step gives a
  longer series, in which a state of some duration repeats itself over
  more steps.

- by:

  What one row of the result is:

  - `"team"` (default): one time step of a team, with the joint state of
    its actors.

  - `"actor"`: one time step of an actor, with the state of that actor.

- silent:

  Label of the state in which no event takes place (default `"silent"`).

## Value

A data frame with one row per time step, sorted by time within team (and
actor), with the columns:

- `team`:

  character: the team. Present when `team` is given.

- `actor`:

  character: the actor. Present with `by = "actor"`.

- `time`:

  numeric: the start of the step, in seconds from the first event of the
  team.

- `state`:

  character: the state in that step. `silent` when no event overlaps it.

- `active`:

  integer: the number of active actors in the step. Present with
  `by = "team"`.

## Details

Time is divided into steps of `step` seconds, starting at the first
event of the team (of the data without `team`). An actor is active in a
step when one of its events overlaps the step: an event of 4.14 seconds
that starts at 0 is active in the five steps from 0 to 4. An event
without duration is active in the step in which it starts. The series
ends with the step in which the last event ends.

With `by = "team"` the state of a step names the actors that are active
in it, in alphabetical order and joined by `" + "`: the state of the
team as a whole (Landfair et al. 2026). With `action`, each actor is
named with its action, as `"actor: action"`. With `by = "actor"` every
actor has a series of its own, for
[`cross()`](https://pak.dynasite.org/DynRQA/reference/cross.md),
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) or
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) with `team`.

When two events of one actor overlap the same step, the step takes the
action of the event that starts first.

## Errors

- `dynrqa_missing_column`:

  A named column is not in `data`.

- `dynrqa_bad_time`:

  A start, end or duration is missing, infinite or negative, or an event
  ends before it starts.

- `dynrqa_bad_input`:

  Neither or both of `duration` and `end` are given, `step` is not a
  positive number, an actor is missing, or the series would have more
  than ten million rows (use a longer `step`).

## References

Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
N. J. (2026). Applications of categorical recurrence quantification
analysis to communications in teams: Lessons learned and best practices.
*Journal of Cognitive Engineering and Decision Making*.
[doi:10.1177/15553434261494809](https://doi.org/10.1177/15553434261494809)

## See also

[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
analysis of the series, with `non_recurrent` for the silent state;
[`md()`](https://pak.dynasite.org/DynRQA/reference/md.md) and
[`joint()`](https://pak.dynasite.org/DynRQA/reference/joint.md) for the
series of several actors.

## Examples

``` r
# Three radio transmissions of two operators, in seconds
radio <- data.frame(
  operator = c("ana", "ben", "ana"),
  start = c(0, 3, 6),
  seconds = c(2, 2, 1)
)

# One state per second: who is transmitting
series <- event_series(radio, actor = "operator", start = "start",
                       duration = "seconds")
series
#>   time  state active
#> 1    0    ana      1
#> 2    1    ana      1
#> 3    2 silent      0
#> 4    3    ben      1
#> 5    4    ben      1
#> 6    5 silent      0
#> 7    6    ana      1

# Silence at two moments is not counted as a repetition
rqa(series, action = "state", order = "time", non_recurrent = "silent")
#>  unit n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>     1 7 26.53 30.77      2    2 2.00    0    NA 76.92 2.00    2  1.16 0.50     0

# One series per operator
event_series(radio, actor = "operator", start = "start",
             duration = "seconds", by = "actor")
#>    actor time  state
#> 1    ana    0 active
#> 2    ana    1 active
#> 3    ana    2 silent
#> 4    ana    3 silent
#> 5    ana    4 silent
#> 6    ana    5 silent
#> 7    ana    6 active
#> 8    ben    0 silent
#> 9    ben    1 silent
#> 10   ben    2 silent
#> 11   ben    3 active
#> 12   ben    4 active
#> 13   ben    5 silent
#> 14   ben    6 silent
```
