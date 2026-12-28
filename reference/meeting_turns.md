# Timed speech turns of a team of four over four meetings

`meeting_turns` contains every stretch of speech of the four members of
one design team in its four meetings, with the second at which the
stretch starts and the second at which it ends. One row is one stretch
of speech of one person.

The dataset illustrates the analysis of a log of timed events. The turns
of the four speakers overlap, and between them nobody speaks, so the log
is not a sequence with one position per event.
[`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md)
turns it into a series with one state per time step.

The meetings come from the AMI Meeting Corpus (Carletta 2007), in which
teams of four play a design team that develops a remote control over one
day. The team is the one with the code `ES2002`, recorded in Edinburgh.
Its members play roles they were given for the day, so the meetings are
elicited and not meetings of a standing team.

## Usage

``` r
meeting_turns
```

## Format

A data frame with 2,109 rows and 4 columns:

- `meeting`:

  Character code of the meeting in the corpus, four values. The last
  letter gives the phase of the project: `ES2002a` is the project
  kick-off, `ES2002b` the functional design, `ES2002c` the conceptual
  design and `ES2002d` the detailed design. Pass it as `team` to
  [`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md),
  so that every meeting has its own time axis.

- `speaker`:

  Character code of the role of the speaker, four values: `PM` the
  project manager, `ME` the marketing expert, `UI` the user interface
  designer and `ID` the industrial designer. The same person holds a
  role in all four meetings. Pass it as `actor`.

- `start`:

  Numeric second at which the stretch of speech starts, counted from the
  start of the recording of the meeting.

- `end`:

  Numeric second at which it ends, always after `start`. The stretches
  last from 0.11 to 69.455 seconds, with a median of 1.19 seconds.

## Source

The speech segments of the manual annotations of the AMI Meeting Corpus,
release 1.7, <https://groups.inf.ed.ac.uk/ami/corpus/>, published by the
AMI project under the Creative Commons Attribution 4.0 International
licence (<https://creativecommons.org/licenses/by/4.0/>).
`data-raw/meeting_turns.R` reads the segments of the four meetings and
the role of each speaker. No time was changed and no segment was left
out. The words, the other annotations and the participant codes of the
corpus are not included.

## References

Carletta, J. (2007). Unleashing the killer corpus: Experiences in
creating the multi-everything AMI Meeting Corpus. *Language Resources
and Evaluation, 41*(2), 181-190.
[doi:10.1007/s10579-007-9040-x](https://doi.org/10.1007/s10579-007-9040-x)

## See also

[`event_series()`](https://pak.dynasite.org/DynRQA/reference/event_series.md)
to turn the turns into a series with one state per time step.
[`rqa()`](https://pak.dynasite.org/DynRQA/reference/rqa.md) for the
recurrence of that series.

## Examples

``` r
# The first meeting, with one state per second: who is speaking
kickoff <- subset(meeting_turns, meeting == "ES2002a")
series <- event_series(kickoff, actor = "speaker", start = "start",
                       end = "end")
head(series)
#>   time  state active
#> 1    0     PM      1
#> 2    1     PM      1
#> 3    2 silent      0
#> 4    3     PM      1
#> 5    4     PM      1
#> 6    5     PM      1

# The seconds in which nobody speaks do not count as repetition
rqa(series, action = "state", order = "time", non_recurrent = "silent")
#>  unit    n    RR   DET NRLINE maxL    L ENTR rENTR   LAM   TT maxV RATIO  DIV VENTR
#>     1 1061 19.51 80.65  45699   81 3.88 1.81  0.50 91.66 5.59   25  4.13 0.01  2.20
```
