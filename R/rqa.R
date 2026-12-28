#' Recurrence quantification analysis of sequences
#'
#' @description
#' Recurrence quantification analysis (RQA) describes the temporal
#' structure of a sequence through the times at which it returns to states
#' it has visited before. The recurrence plot marks every pair of time
#' points at which the sequence is in the same state. Its recurrent points
#' form diagonal lines where a stretch of the sequence is repeated, and
#' vertical lines where the sequence stays in one state (Webber & Zbilut
#' 1994; Marwan et al. 2007).
#'
#' `rqa()` computes the recurrence measures of every sequence in `data`.
#' The recurrence rate describes how often states recur. Determinism
#' describes how much of the recurrence belongs to repeated stretches, and
#' laminarity and trapping time describe how much belongs to periods of
#' staying in a state. The result provides these measures for each
#' sequence, together with the distribution of line lengths from which
#' they are computed.
#'
#' Categorical sequences recur where two states match. Continuous
#' sequences recur where two points lie within `radius` of each other,
#' after an optional time-delay embedding. For pairs of sequences, use
#' [cross()]. For several variables observed together, use [md()]
#' or [joint()].
#'
#' @details
#' The measures follow Marwan et al. (2007) and the crqa package (Coco et
#' al. 2021). A diagonal line is a run of recurrent points parallel to the
#' main diagonal, and a vertical line is a run of recurrent points in one
#' column. A line enters the measures when it has at least `min_diag` or
#' `min_vert` points. The recurrence rate is expressed as a percentage of
#' all points of the plot. A measure is `NA` when the plot holds nothing
#' for it to summarize, as for a plot without recurrent points or without
#' lines.
#'
#' The measures depend on the radius, the embedding, the minimum line
#' lengths and the length of the sequence. They describe a sequence under
#' the chosen settings, and comparisons between sequences are clearest
#' when the settings and the lengths are similar. [varied()]
#' examines how a result changes with the settings.
#'
#' Each analysed sequence is called a unit in the results. In the other
#' analyses of the package a unit is a pair of sequences or a team.
#'
#' @section The line of identity:
#' Each point of a sequence recurs with itself, which gives the main
#' diagonal of the plot, the line of identity. `rqa()` keeps this line by
#' default. A Theiler window of `w` excludes every pair of time points
#' fewer than `w` steps apart, so that a window of 1 excludes the line of
#' identity. While the line of identity is kept, it is the longest
#' diagonal line, and the divergence `DIV` equals one over the length of
#' the sequence. With a Theiler window of 1, `DIV` describes the other
#' lines.
#'
#' @section Embedding and radius:
#' When `normalize` is set, each variable is normalized before the
#' distances are computed. With `embed` above 1, a point of the embedded
#' sequence consists of `embed` values spaced `delay` steps apart. For
#' categorical data such a point is the run of `embed` states. With
#' `target_rr`, each sequence receives the smallest radius that reaches
#' the requested recurrence rate, as in [radius()].
#'
#' A distance that exceeds the radius by rounding error alone is treated
#' as within it, so that the result does not depend on the unit of the
#' data. For example, 1.1 - 0.9 is stored as slightly more than 0.2. The
#' tolerance is a relative difference of about 1.5e-8.
#'
#' @section Input:
#' A long event log is a data frame in which `action` or `value` names the
#' column of states or values. The events are ordered by the `order`
#' column when it is given, and by `time` otherwise. When neither is
#' given, the events keep the order of the rows. One sequence is formed
#' for each combination of `actor` and `session`. When `time` is given
#' without `session`, a gap longer than `time_threshold` seconds starts a
#' new sequence, and the resulting sequences are numbered in a `session`
#' column. Times may be POSIXct, Date, numeric seconds or text that can be
#' read as a date-time.
#'
#' Wide data hold one sequence per row. Sequence objects of the tna,
#' Nestimate and TraMineR packages are read directly, and the column
#' arguments do not apply to them. The supported classes are `tna`,
#' `group_tna`, `tna_seq_data`, `tna_data`, `netobject`,
#' `netobject_group`, `nestimate_data` and `stslist`.
#'
#' @section Missing values:
#' Missing values are retained. A missing value within a sequence remains
#' a position at which nothing recurs, so that the time axis is unchanged
#' and lines end there. Trailing missing values in a row of wide data are
#' treated as padding and removed. Normalization uses the observed values.
#' A sequence without any observed value is omitted with a warning.
#'
#' @section States that never recur:
#' Some states are not meant to match themselves. In a communication log,
#' silence at two moments is not a repeated behaviour, yet it fills the plot
#' with recurrent points and raises `RR` and the line measures (Landfair
#' et al. 2026). In a pair of coded sequences, only the state under study may
#' be of interest (Duong et al. 2024). `non_recurrent` names such states.
#' Their positions are kept and treated as missing values: nothing recurs
#' there, lines end there, and the time axis is unchanged. This is the
#' treatment that replaces every such position by a value that occurs only
#' once. The tables and plots show these positions as missing.
#'
#' A consequence is that a stretch of such a state and a stretch without any
#' repeated state both lower the measures, and the result does not separate
#' them. Every named state must occur in the data. The argument applies to
#' categorical data only.
#'
#' In [md()] a time point never recurs when every variable is in one of the
#' named states, for example when no member of a team speaks. In [joint()]
#' the states are set aside in each variable separately.
#'
#' @section Groups:
#' `group` divides each sequence into one sequence per group value, so
#' that a single call analyses every group. For example, `group = "year"`
#' analyses each year of a series of several years separately. A group
#' that is constant within a sequence, such as an experimental condition,
#' labels the sequence without dividing it. The group value is returned in
#' the `group` column, with several columns joined by `" / "`. It is added
#' to the unit label when a sequence was divided.
#'
#' Each resulting sequence is normalized separately and, with `target_rr`,
#' receives its own radius. A fixed `radius` without normalization applies
#' the same absolute distance to every sequence (Marwan 2011). A group
#' value that returns after another value within a sequence is refused,
#' because its two runs are not adjacent in time. A `session` column that
#' numbers the runs resolves this. In wide data, `group` names one column
#' that labels the rows. [group_measures()] summarizes the measures by
#' group.
#'
#' @section Recurrence plot styles:
#' The default view of `plot()` draws the recurrence plot of one unit. The
#' `"clean"` style shows the recurrent points in one colour. The
#' `"sequence"` style adds the sequence along both axes, as state tiles
#' for categorical data and as a line for a continuous series. Tiles are
#' labelled with the first three letters of their state for sequences of
#' up to 40 positions. The `"states"` style additionally colours each
#' recurrent point by the state that recurs there, and applies to
#' categorical data. Both styles name the states in a key. A state has the
#' same colour in every unit of a fit and in the plots of its tables: the
#' colours follow the frequency of the states over the whole fit, the most
#' frequent state first, and repeat after nine states.
#'
#' The `"structure"` style colours each recurrent point by the structure
#' it belongs to: a diagonal line of at least `min_diag` points, a vertical
#' line of at least `min_vert` points, both, or neither (an isolated
#' point). These are the points that `DET` and `LAM` count, and the key
#' gives the share of the recurrent points of each kind. Because a point
#' on both kinds of line is shown once, the share of diagonal lines plus
#' the share of both equals `DET`.
#'
#' Two further styles apply to continuous data and colour every point of
#' the plot, so that the display does not depend on the radius. The
#' `"distance"` style shows the distance between the two time points in
#' units of the radius, with close pairs dark and distant pairs white. It
#' corresponds to the unthresholded recurrence plot (Marwan et al. 2007).
#' The `"difference"` style shows the value on the horizontal axis minus
#' the value on the vertical axis, with blue for higher, red for lower and
#' white for equal values. It applies to one variable without embedding.
#' The difference display is specific to this package and has no
#' counterpart in the recurrence literature, and it is best read as a
#' picture of the data. Both styles use discrete colour steps with a key,
#' and points with a missing value are grey.
#'
#' `scale` determines where the colour steps fall. Rank steps fall at
#' shares of all points, which keeps a few extreme values from dominating
#' the display. The key gives the share of points at or below each
#' boundary. This share is the recurrence rate that the corresponding
#' distance would produce as a radius, and with tied values it can differ
#' from the percentage requested. Linear steps fall at values, so that
#' colour is proportional to the distance or difference. Rank steps are a
#' display choice of this package. The choice of steps affects the display
#' and leaves the measures unchanged. By default the closest distance step
#' has the colour of the recurrence plot.
#'
#' @param data Sequence data: a long event log, a wide data frame or matrix
#'   with one sequence per row, a list of sequences, a vector or time
#'   series, or a sequence object of the tna, Nestimate or TraMineR
#'   packages.
#' @param actor,session Names of the columns identifying the sequences of
#'   a long log. In wide data, `actor` names a column that labels the rows.
#' @param action,value Name of the column holding the states or values of
#'   a long log. The two arguments are equivalent, and one of them is
#'   given.
#' @param time Optional. Name of the column of event times. It orders the
#'   events and, without `session`, separates sequences at long gaps.
#' @param order Optional. Name of a column giving the order of the events.
#'   It takes the place of `time` for ordering.
#' @param group Optional. Names of the columns to analyse by. Each sequence
#'   is divided into one sequence per group value. See *Groups*.
#' @param time_threshold Gap in seconds that starts a new sequence. Default
#'   900.
#' @param type Type of the data: `"auto"` (default), `"categorical"` or
#'   `"continuous"`. With `"auto"`, numeric input is treated as continuous
#'   and other input as categorical. For `plot()`: the view. `"recurrence"`
#'   (default) draws the recurrence plot of one unit, `"lines"` the
#'   distribution of line lengths and `"metrics"` one measure across the
#'   units, by group when there is one.
#' @param radius Recurrence threshold for continuous data; a number of 0 or
#'   more. Two points recur when their distance is at most `radius`. Left
#'   as `NULL` for categorical data.
#' @param target_rr For continuous data, an alternative to `radius`: a
#'   recurrence rate in percent. Each unit receives the smallest radius
#'   that reaches it.
#' @param embed,delay Dimension and delay of the time-delay embedding;
#'   positive integers. Default 1.
#' @param normalize For continuous data: `"none"` (default), `"unit"` for
#'   the unit interval or `"zscore"` for mean 0 and standard deviation 1.
#' @param rescale For continuous data: `"none"` (default), `"mean"` or
#'   `"max"`. The distances are divided by their mean or by their maximum
#'   before they are compared with the radius.
#' @param metric `"euclidean"` (default), `"maximum"` or `"manhattan"`:
#'   the distance between two points of continuous data.
#' @param min_diag,min_vert Minimum numbers of points in a diagonal and in
#'   a vertical line; positive integers. Default 2.
#' @param theiler Theiler window; an integer of 0 or more. Default 0, which
#'   keeps every point of the plot.
#' @param non_recurrent States of categorical data that never recur, as a
#'   vector of their names. Default `NULL`: every state recurs with itself.
#'   See the section on states that never recur.
#' @param x,object A `dynrqa` result. For the `print()` method of a
#'   `dynrqa_table`: a table returned by `summary()` or by a verb.
#' @param digits Number of decimals shown. Default 2. Exact zeros print as
#'   `0`, counts print without decimals, and p-values are shown unrounded.
#'   A printed table is never broken into blocks of columns.
#' @param n For the `print()` method of a `dynrqa_table`: the number of
#'   rows printed. Default `NULL`: every row of a table of up to 20 rows,
#'   and the first 10 of a longer one. `n = Inf` prints every row.
#' @param unit For `plot()`: the unit to draw, as a label from the
#'   `unit` column of `summary()` or as its row number. Default: the first
#'   unit. The view `"lines"` shows all units together by default.
#' @param measure For the view `"metrics"`: the measure to show. Default
#'   `"DET"`.
#' @param style The style of the recurrence plot: `"clean"` (default),
#'   `"sequence"`, `"states"`, `"structure"`, `"distance"` or
#'   `"difference"`. See *Recurrence plot styles*.
#' @param scale For the styles `"distance"` and `"difference"`: `"rank"`
#'   (default) or `"linear"`, the placing of the colour steps.
#' @param breaks For the styles `"distance"` and `"difference"`: the
#'   boundaries between the colour steps, in increasing order. Rank steps
#'   take percentages of all points, by default 5, 10, 25, 50, 75 and 90.
#'   Linear steps take positive values in the units of the plot, by default
#'   six equally spaced values, which give seven steps. The difference
#'   style applies them on both sides of zero.
#' @param colors For the styles `"distance"` and `"difference"`: two or
#'   more colours, from the smallest value to the largest. Default:
#'   `#0072B2`, `#56B4E9` and white for distance, and `#D33F6A`, white and
#'   `#4A6FE3` for difference.
#' @param point_size For the view `"recurrence"`: the width of the symbol
#'   drawn for a recurrent point, in units of one point of the plot; a
#'   number of 1 or more. Default 1. Larger symbols keep a long series
#'   visible. They overlap, so that lines appear thicker than they are.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa`. It holds the measures of every
#'   unit, the line-length distribution, the prepared sequences and the
#'   settings. [cross()], [md()] and [joint()] return the same
#'   class, and the methods below apply to all four. [get_results()]
#'   returns any table of the object by name.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   unit, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the unit.}
#'     \item{`actor`, `session`, `group`}{character: what the unit is. Each
#'       is present only where it applies. The same holds for `team`, `x`,
#'       `y` and `members` in the other analyses.}
#'     \item{`n`}{integer: the number of points of the series after
#'       embedding. Pairs have `n_x` and `n_y`.}
#'     \item{`radius`}{numeric: the radius used. Present only with
#'       `target_rr`.}
#'     \item{`RR`}{numeric: recurrence rate, the percentage of points of
#'       the plot that are recurrent.}
#'     \item{`DET`}{numeric: determinism, the percentage of recurrent
#'       points on diagonal lines.}
#'     \item{`NRLINE`, `maxL`, `L`}{the number, the longest and the mean
#'       length of the diagonal lines.}
#'     \item{`ENTR`}{numeric: Shannon entropy (natural log) of the
#'       diagonal line lengths.}
#'     \item{`rENTR`}{numeric: `ENTR` divided by the log of the number of
#'       distinct line lengths, as in crqa. It is `NA` with fewer than two
#'       distinct lengths.}
#'     \item{`LAM`}{numeric: laminarity, the percentage of recurrent points
#'       on vertical lines.}
#'     \item{`TT`, `maxV`}{trapping time, which is the mean length of the
#'       vertical lines, and the longest vertical line.}
#'     \item{`RATIO`}{numeric: `DET` divided by `RR` (Webber & Zbilut
#'       1994).}
#'     \item{`DIV`}{numeric: divergence, one over `maxL`.}
#'     \item{`VENTR`}{numeric: Shannon entropy (natural log) of the
#'       vertical line lengths.}
#'   }
#'
#'   Printing the result or its table starts with the column names.
#'   By default, `print()` shows every row up to 20 rows. For longer
#'   tables it shows the first 10 rows followed by the number left.
#'   An empty table shows only the column names. `print()` returns `x`
#'   invisibly. `plot()` draws one view per call and returns `NULL` invisibly.
#'
#' @section Conditions:
#' Conditions are classed. Every error also inherits from `dynrqa_error`.
#' \describe{
#'   \item{`dynrqa_missing_column`}{A named column is not in `data`.}
#'   \item{`dynrqa_bad_grouping`}{A group value returns within a
#'     sequence.}
#'   \item{`dynrqa_bad_time`}{The times cannot be read.}
#'   \item{`dynrqa_missing_radius`}{Continuous data have neither a radius
#'     nor a target recurrence rate.}
#'   \item{`dynrqa_target_unreachable`}{The target recurrence rate exceeds
#'     the share of points of the plot that can recur.}
#'   \item{`dynrqa_too_short`}{A sequence is too short to embed, or no
#'     sequence has an observed value.}
#'   \item{`dynrqa_constant_series`}{A constant sequence is normalized or
#'     rescaled.}
#'   \item{`dynrqa_no_sequences`}{A sequence object carries no sequence
#'     data.}
#'   \item{`dynrqa_unknown_unit`}{`plot()` is asked for a unit that does
#'     not exist.}
#'   \item{`dynrqa_bad_input`}{Any other invalid argument, including a
#'     plot style that the data do not support.}
#'   \item{`dynrqa_empty_sequence`}{This warning is given when sequences
#'     without an observed value were omitted.}
#' }
#'
#' @references
#' Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#' \doi{10.32614/RJ-2021-062}
#'
#' Duong, S., Davis, T. J., Bachman, H. J., Votruba-Drzal, E., & Libertus,
#' M. E. (2024). Exploring dynamic structures of dyadic conversations using
#' categorical cross recurrence quantification analysis: A tutorial. *The
#' Quantitative Methods for Psychology, 20*(2), 121-136.
#' \doi{10.20982/tqmp.20.2.p121}
#'
#' Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
#' N. J. (2026). Applications of categorical recurrence quantification
#' analysis to communications in teams: Lessons learned and best practices.
#' *Journal of Cognitive Engineering and Decision Making*.
#' \doi{10.1177/15553434261494809}
#'
#' Marwan, N. (2011). How to avoid potential pitfalls in recurrence plot
#' based data analysis. *International Journal of Bifurcation and Chaos,
#' 21*(4), 1003-1017. \doi{10.1142/S0218127411029008}
#'
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' Webber, C. L., & Zbilut, J. P. (1994). Dynamical assessment of
#' physiological systems and states using recurrence plot strategies.
#' *Journal of Applied Physiology, 76*(2), 965-973.
#' \doi{10.1152/jappl.1994.76.2.965}
#'
#' @seealso [cross()] for pairs. [md()] and [joint()] for
#'   several variables. [radius()] and [delay()] to choose
#'   the settings. [line_lengths()] and [white_lines()] for the lines of
#'   the plot. [group_measures()] and [compared()] for groups.
#'   [surrogate()] and [bootstrapped()] for tests and intervals.
#'
#' @encoding UTF-8
#'
#' @examples
#' # One auto-RQA per student in the first 20 teams.
#' students <- subset(group_regulation_long, Group <= 20)
#' fit <- rqa(students,
#'   actor = "Actor", action = "Action", time = "Time",
#'   group = "Achiever"
#' )
#' fit
#' plot(fit, type = "metrics", measure = "DET")
#'
#' # A continuous series: yearly sunspot numbers, embedded in 2 dimensions.
#' sun <- rqa(sunspot.year, radius = 0.3, embed = 2, normalize = "zscore")
#' summary(sun)
#' plot(sun)
#' @export
rqa <- function(data, actor = NULL, action = NULL, value = NULL,
                time = NULL, session = NULL,
                order = NULL, group = NULL, time_threshold = 900,
                type = c("auto", "categorical", "continuous"),
                radius = NULL, target_rr = NULL, embed = 1L, delay = 1L,
                normalize = c("none", "unit", "zscore"),
                rescale = c("none", "mean", "max"),
                metric = c("euclidean", "maximum", "manhattan"),
                min_diag = 2L, min_vert = 2L, theiler = 0L,
                non_recurrent = NULL) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    group = group, time_threshold = time_threshold, split_group = TRUE
  )
  settings <- .rqa_settings(
    .resolve_type(input$seqs, type), radius, embed,
    delay, normalize, rescale, metric, min_diag,
    min_vert, theiler, target_rr
  )
  input$seqs <- .non_recurrent(input$seqs, non_recurrent, settings$type)
  raw <- Map(
    \(s, lab) list(x = s, y = NULL, labels = lab),
    input$seqs, input$units$unit
  )
  .new_dynrqa(raw, input$units, settings, kind = "auto", call = match.call())
}

#' Cross-recurrence quantification analysis of pairs
#'
#' @description
#' Cross-recurrence quantification analysis describes the structure that
#' two sequences share. The cross-recurrence plot marks every pair of time
#' points at which the first sequence at one time and the second sequence
#' at another time are in the same state. Diagonal lines in this plot
#' represent stretches that the two sequences have in common, at the same
#' time or at a lag (Zbilut et al. 1998; Coco et al. 2021).
#'
#' `cross()` computes the measures of [rqa()] for the cross-recurrence
#' plot of every pair of sequences. The pair may be given as two sequences,
#' `data` and `y`. In a long log with `actor`, every pair of sequences is
#' analysed, within each team when `team` is given.
#'
#' The analysis treats position `i` of each sequence as the same step. For
#' the lag at which two sequences repeat each other, use
#' [diagonal_profile()].
#'
#' `cross_rqa()` is the same function under its full name.
#'
#' @details
#' The plot has the second sequence, `y`, in its rows and the first, `x`,
#' in its columns. The vertical measures `LAM`, `TT`, `maxV` and `VENTR`
#' therefore describe runs of `y` that repeat one state of `x`. `RR` and
#' `DET` do not depend on the order of the pair. [anisotropy()] compares
#' the two directions.
#'
#' Sequences of unequal length give a rectangular plot, and both sequences
#' enter in full. A cross-recurrence plot has no line of identity. A
#' Theiler window of `w` still excludes the pairs of positions that are
#' fewer than `w` steps apart.
#'
#' @section Multidimensional cross-recurrence:
#' Two tables given as `data` and `y`, with the same variables in columns
#' and time in rows, give multidimensional cross-recurrence (Wallot 2019).
#' A point of the plot is then recurrent when the whole vector of `data`
#' at one time is close to the whole vector of `y` at another. Variables
#' are matched by position, so that the columns of the two tables are
#' expected in the same order. A table with a single row is read as one
#' sequence written across its columns, as in wide data. In a long log,
#' several `action` columns give the same analysis for every pair of
#' actors.
#'
#' @inheritParams rqa
#' @param type Type of the data: `"auto"` (default), `"categorical"` or
#'   `"continuous"`. With `"auto"`, numeric input is treated as continuous
#'   and other input as categorical.
#' @param group Optional. Name of one column that is constant within a
#'   sequence, such as a condition. It is returned with the results and
#'   does not divide the sequences. A pair whose two sequences differ in
#'   group has `NA`.
#' @param y Optional. A second sequence, when `data` is a single sequence.
#'   `action`, `value` and `team` are then left as `NULL`.
#' @param team Optional. Name of the column identifying teams. It is
#'   constant within an actor and requires `actor`. Pairs are formed within
#'   teams.
#'
#' @return A `dynrqa` object. See [rqa()] for its methods. `summary()` has
#'   one row per pair, with the columns of [rqa()] and
#'   \describe{
#'     \item{`unit`}{character: the pair, written `"a ~ b"`. With `team`,
#'       the team and `" | "` come first. Two sequences given directly are
#'       `"x ~ y"`.}
#'     \item{`team`}{character: the team. Present only with `team`.}
#'     \item{`x`, `y`}{character: the labels of the two sequences.}
#'     \item{`n_x`, `n_y`}{integer: the numbers of points of the two
#'       analysed series.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_no_pairs`}{No team has two sequences.}
#'   \item{`dynrqa_bad_grouping`}{The group or the team changes within a
#'     sequence.}
#'   \item{`dynrqa_bad_input`}{`data` and `y` are not one sequence each,
#'     or differ in their number of variables.}
#' }
#' The other conditions are those of [rqa()].
#'
#' @references
#' Coco, M. I., Mønster, D., Leonardi, G., Dale, R., & Wallot, S. (2021).
#' Unidimensional and multidimensional methods for recurrence
#' quantification analysis with crqa. *The R Journal, 13*(1), 145-163.
#' \doi{10.32614/RJ-2021-062}
#'
#' Wallot, S. (2019). Multidimensional cross-recurrence quantification
#' analysis (MdCRQA): a method for quantifying correlation between
#' multivariate time-series. *Multivariate Behavioral Research, 54*(2),
#' 173-191. \doi{10.1080/00273171.2018.1512846}
#'
#' Zbilut, J. P., Giuliani, A., & Webber, C. L. (1998). Detecting
#' deterministic signals in exceptionally noisy environments using
#' cross-recurrence quantification. *Physics Letters A, 246*(1-2), 122-128.
#' \doi{10.1016/S0375-9601(98)00457-5}
#'
#' @seealso [rqa()] for the measures and the methods. [diagonal_profile()]
#'   for lead and lag within pairs. [anisotropy()] to compare the two
#'   directions of a pair. [joint()] for joint recurrence.
#'
#' @encoding UTF-8
#'
#' @examples
#' # Every pair of students within two teams.
#' teams <- subset(group_regulation_long, Group <= 2)
#' pairs <- cross(teams,
#'   actor = "Actor", action = "Action",
#'   time = "Time", team = "Group"
#' )
#' pairs
#' plot(pairs, unit = "1 | 1 ~ 2")
#'
#' # Two sequences given directly.
#' cross(c("a", "b", "a", "c", "a", "b"),
#'   y = c("b", "a", "b", "a", "c", "a")
#' )
#' @export
cross <- function(data, y = NULL, actor = NULL, action = NULL, value = NULL,
                      time = NULL,
                      session = NULL, order = NULL, group = NULL, team = NULL,
                      time_threshold = 900,
                      type = c("auto", "categorical", "continuous"),
                      radius = NULL, target_rr = NULL, embed = 1L, delay = 1L,
                      normalize = c("none", "unit", "zscore"),
                      rescale = c("none", "mean", "max"),
                      metric = c("euclidean", "maximum", "manhattan"),
                      min_diag = 2L, min_vert = 2L, theiler = 0L,
                      non_recurrent = NULL) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  set <- .pair_set(
    data, y, actor, action, time, session, order, group, team,
    time_threshold
  )
  settings <- .rqa_settings(
    .resolve_type(set$seqs, type), radius, embed,
    delay, normalize, rescale, metric, min_diag,
    min_vert, theiler, target_rr
  )
  set$seqs <- .non_recurrent(set$seqs, non_recurrent, settings$type)
  raw <- lapply(seq_len(nrow(set$pairs$units)), \(r) {
    ij <- c(set$pairs$i[r], set$pairs$j[r])
    list(
      x = set$seqs[[ij[1L]]], y = set$seqs[[ij[2L]]],
      labels = set$labels[ij]
    )
  })
  .new_dynrqa(raw, set$pairs$units, settings,
    kind = "cross",
    call = match.call()
  )
}

#' @rdname cross
#' @export
cross_rqa <- cross

#' Multidimensional recurrence quantification analysis
#'
#' @description
#' Multidimensional recurrence quantification analysis describes the joint
#' dynamics of several variables observed at the same time points. The
#' variables are treated as one multidimensional sequence, and a time point
#' recurs when the whole vector of values recurs. The measures then
#' characterize the group of variables as one system (Wallot et al. 2016).
#'
#' `md()` computes the measures of [rqa()] for such sequences. With
#' categorical data, a point recurs when every variable repeats its state.
#' With continuous data, it recurs when the distance between the two
#' vectors is at most `radius`.
#'
#' One radius applies to the distance across all variables, so that
#' variables on different scales are best normalized. For a separate radius
#' for each variable, use [joint()].
#'
#' `md_rqa()` is the same function under its full name.
#'
#' @details
#' The variables are taken from one of three sources. With `team`, the
#' members of each team are the variables, aligned by position. The
#' sequences of the members of a team are required to have equal length,
#' and they enter in full. With two or more `action` columns, the columns
#' are the variables of each sequence. A matrix or data frame without
#' `action` is read as one multivariate sequence, with variables in
#' columns and time in rows.
#'
#' @section Embedding parameters:
#' The variables share one delay and one embedding dimension.
#' [shared_embedding()] derives them from the estimates of the single
#' variables. Without embedding (`embed = 1`), the variables themselves are
#' taken as the coordinates of the phase space (Wallot et al. 2016).
#'
#' @section Circular variables:
#' An angle, such as the relative phase of two rhythmic movements, has no
#' distance in the ordinary sense: 359 and 1 degree are close, although the
#' numbers are far apart. Such a variable is entered as two variables, its
#' cosine and its sine, which `md()` treats as one two-dimensional series
#' (Hall et al. 2023). The distance between two time points is then the
#' length of the chord between their angles, which is at most 2.
#'
#' @inheritParams cross
#' @param data Variables observed at the same time points: a matrix or data
#'   frame with variables in columns and time in rows, or a long log read
#'   with several `action` columns or with `team`.
#' @param team Optional. Name of the column identifying teams. It is
#'   constant within an actor and requires `actor`. The members of a team
#'   are its variables.
#' @param group Optional. With several `action` columns, each sequence is
#'   divided into one sequence per group value, as in [rqa()]. With `team`,
#'   one column that is constant within a sequence. Teams are not divided,
#'   and a team whose members differ in group has `NA`.
#'
#' @return A `dynrqa` object. See [rqa()] for its methods. `summary()` has
#'   one row per team or sequence, with the columns of [rqa()] and
#'   \describe{
#'     \item{`members`}{character: the variables of the unit, joined with
#'       commas.}
#'     \item{`n`}{integer: the number of points of the analysed series.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_not_multivariate`}{The input has a single variable.}
#'   \item{`dynrqa_unequal_lengths`}{The members of a team differ in
#'     length.}
#' }
#' The other conditions are those of [rqa()].
#'
#' @references
#' Hall, C., Kim, J. C., & Paxton, A. (2023). Multidimensional recurrence
#' quantification analysis of human-metronome phasing. *PLOS ONE, 18*(2),
#' e0279987. \doi{10.1371/journal.pone.0279987}
#'
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA): A tutorial in R. *Frontiers in Psychology, 9*, Article 2232.
#' \doi{10.3389/fpsyg.2018.02232}
#'
#' Wallot, S., Roepstorff, A., & Mønster, D. (2016). Multidimensional
#' recurrence quantification analysis (MdRQA) for the analysis of
#' multidimensional time-series: A software implementation in MATLAB and
#' its application to group-level data in joint action. *Frontiers in
#' Psychology, 7*, 1835. \doi{10.3389/fpsyg.2016.01835}
#'
#' @seealso [rqa()] for the measures and the methods. [joint()] for a
#'   radius per variable. [cross()] for pairs.
#'
#' @encoding UTF-8
#'
#' @examples
#' # Four European stock indices as one 4-dimensional series.
#' stocks <- md(EuStockMarkets, radius = 0.1, normalize = "zscore")
#' summary(stocks)
#' plot(stocks)
#' @export
md <- function(data, actor = NULL, action = NULL, value = NULL, time = NULL,
                   session = NULL, order = NULL, group = NULL, team = NULL,
                   time_threshold = 900,
                   type = c("auto", "categorical", "continuous"),
                   radius = NULL, target_rr = NULL, embed = 1L, delay = 1L,
                   normalize = c("none", "unit", "zscore"),
                   rescale = c("none", "mean", "max"),
                   metric = c("euclidean", "maximum", "manhattan"),
                   min_diag = 2L, min_vert = 2L, theiler = 0L,
                   non_recurrent = NULL) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  multi_action <- length(action) >= 2L
  .check(!is.null(team) || multi_action || is.null(action),
    paste0(
      "md() needs several variables: `team =`, two or more ",
      "`action` columns, or a matrix with variables in columns."
    ),
    class = "dynrqa_not_multivariate"
  )
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    group = group, team = team,
    time_threshold = time_threshold,
    wide_as = "variables", split_group = is.null(team)
  )
  set <- if (!is.null(team)) {
    .team_matrices(input)
  } else {
    .variable_matrices(input, action)
  }
  settings <- .rqa_settings(
    .resolve_type(set$seqs, type), radius, embed,
    delay, normalize, rescale, metric, min_diag,
    min_vert, theiler, target_rr
  )
  set$seqs <- .non_recurrent(set$seqs, non_recurrent, settings$type)
  raw <- Map(
    \(s, lab) list(x = s, y = NULL, labels = lab),
    set$seqs, set$units$unit
  )
  .new_dynrqa(raw, set$units, settings, kind = "md", call = match.call())
}

#' @rdname md
#' @export
md_rqa <- md

# ---- unit sets for cross() / md() ------------------------------------

# Two sequences given directly, or every pair (within team) of a log.
.pair_set <- function(data, y, actor, action, time, session, order, group,
                      team, time_threshold) {
  if (!is.null(y)) {
    .check(
      is.null(action) && is.null(team),
      paste(
        "With `y`, `data` and `y` are the two sequences:",
        "drop `action` and `team`."
      )
    )
    sx <- .one_series(data)
    sy <- .one_series(y)
    .check(
      length(sx) == 1L && length(sy) == 1L,
      "With `y`, `data` and `y` must each be one sequence."
    )
    .check(NCOL(sx[[1L]]) == NCOL(sy[[1L]]),
      sprintf(
        "`data` has %d variable(s) and `y` has %d: they must match.",
        NCOL(sx[[1L]]), NCOL(sy[[1L]])
      ),
      class = "dynrqa_bad_input"
    )
    units <- data.frame(
      unit = "x ~ y", x = "x", y = "y",
      stringsAsFactors = FALSE
    )
    return(list(
      seqs = c(sx, sy), labels = c("x", "y"),
      pairs = list(i = 1L, j = 2L, units = units)
    ))
  }
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    group = group, team = team,
    time_threshold = time_threshold
  )
  list(
    seqs = input$seqs, labels = input$units$unit,
    pairs = .pairs_within(input$units)
  )
}

# One side of a `y` pair. A vector is one sequence. A table with several
# rows is one multidimensional sequence, variables in columns and time in
# rows; a one-row table stays one sequence written across its columns.
.one_series <- function(v) {
  tabular <- (is.matrix(v) || is.data.frame(v)) && NROW(v) > 1L
  # read as given: an empty sequence is not dropped here, so that "one
  # sequence on each side" is judged on what the caller passed
  .read_sequences(v,
    wide_as = if (tabular) "variables" else "sequences"
  )$seqs
}

# All unordered pairs of units, within team when a team column exists.
.pairs_within <- function(units) {
  team_key <- if ("team" %in% names(units)) units$team else rep("", nrow(units))
  by_team <- split(
    seq_len(nrow(units)),
    factor(team_key, levels = unique(team_key))
  )
  ij <- do.call(rbind, lapply(by_team, \(ix) {
    if (length(ix) < 2L) {
      return(NULL)
    }
    t(utils::combn(ix, 2L))
  }))
  .check(!is.null(ij),
    "Fewer than two sequences in every team: no pair to analyse.",
    class = "dynrqa_no_pairs"
  )
  i <- ij[, 1L]
  j <- ij[, 2L]
  label <- paste(units$unit[i], units$unit[j], sep = " ~ ")
  out <- data.frame(unit = label, stringsAsFactors = FALSE)
  if ("team" %in% names(units)) {
    out$unit <- paste(units$team[i], label, sep = " | ")
    out$team <- units$team[i]
  }
  # two pairs can paste to the same label when a name contains " ~ "
  out$unit <- make.unique(out$unit)
  out$x <- units$unit[i]
  out$y <- units$unit[j]
  if ("group" %in% names(units)) {
    out$group <- ifelse(units$group[i] == units$group[j], units$group[i],
      NA_character_
    )
  }
  list(i = i, j = j, units = out)
}

# Team members as the variables of one multidimensional sequence.
.team_matrices <- function(input) {
  units <- input$units
  .check("team" %in% names(units), "`team` was not resolved from the data.")
  team_f <- factor(units$team, levels = unique(units$team))
  by_team <- split(seq_len(nrow(units)), team_f)
  seqs <- lapply(by_team, \(ix) {
    lens <- vapply(input$seqs[ix], NROW, integer(1))
    .check(length(unique(lens)) == 1L,
      sprintf(
        paste0(
          "Team %s: member sequences have unequal lengths (%s). ",
          "Multidimensional RQA needs one value per member at ",
          "every position."
        ),
        sQuote(units$team[ix[1L]], FALSE),
        paste(sprintf("%s = %d", units$unit[ix], lens), collapse = ", ")
      ),
      class = "dynrqa_unequal_lengths"
    )
    m <- do.call(cbind, input$seqs[ix])
    colnames(m) <- units$unit[ix]
    m
  })
  team_units <- data.frame(
    unit = names(by_team), team = names(by_team),
    members = vapply(by_team, \(ix) {
      paste(units$unit[ix], collapse = ", ")
    }, character(1)),
    stringsAsFactors = FALSE
  )
  if ("group" %in% names(units)) {
    team_units$group <- vapply(by_team, \(ix) {
      g <- unique(units$group[ix])
      if (length(g) == 1L) g else NA_character_
    }, character(1))
  }
  rownames(team_units) <- NULL
  list(seqs = unname(seqs), units = team_units)
}

# Several variables per sequence (multi-column `action`, or a matrix).
.variable_matrices <- function(input, action) {
  members <- if (length(action) >= 2L) {
    paste(action, collapse = ", ")
  } else {
    paste(
      colnames(input$seqs[[1L]]) %||%
        as.character(seq_len(NCOL(input$seqs[[1L]]))),
      collapse = ", "
    )
  }
  .check(all(vapply(input$seqs, \(s) NCOL(s) >= 2L, logical(1))),
    "md() needs at least two variables.",
    class = "dynrqa_not_multivariate"
  )
  units <- input$units
  units$members <- members
  list(seqs = lapply(input$seqs, .as_series_matrix), units = units)
}

# ---- result object -----------------------------------------------------------

# raw: one list(x, y, labels) per unit; y = NULL for auto and md analyses.
.prepare_pairs <- function(raw, settings) {
  if (isTRUE(settings$joint)) {
    return(lapply(raw, \(r) {
      p <- .prepare_joint(r$x, r$labels, settings)
      list(px = p, py = p)
    }))
  }
  lapply(raw, \(r) {
    seqs <- if (is.null(r$y)) list(r$x) else list(r$x, r$y)
    p <- .prepare_set(
      seqs, r$labels, settings$type, settings$embed,
      settings$delay, settings$normalize
    )
    list(px = p[[1L]], py = p[[length(p)]])
  })
}

.new_dynrqa <- function(raw, units, settings, kind, call) {
  pairs <- .prepare_pairs(raw, settings)
  res <- .rqa_batch(pairs, units, settings)
  sizes <- if (kind == "cross") {
    data.frame(
      n_x = vapply(pairs, \(p) p$px$n, integer(1)),
      n_y = vapply(pairs, \(p) p$py$n, integer(1))
    )
  } else {
    data.frame(n = vapply(pairs, \(p) p$px$n, integer(1)))
  }
  metrics <- cbind(units, sizes, res$metrics)
  if (!is.null(settings$target_rr)) {
    metrics <- cbind(units, sizes, radius = res$radii, res$metrics)
  }
  rownames(metrics) <- NULL
  settings$scales <- res$scales
  settings$radii <- res$radii
  structure(
    list(
      metrics = metrics, lines = res$lines, pairs = pairs, raw = raw,
      units = units, settings = settings, kind = kind, call = call
    ),
    class = "dynrqa"
  )
}

.kind_label <- function(kind) {
  switch(kind,
    joint = "Joint RQA",
    auto = "Auto-RQA",
    cross = "Cross-RQA",
    md = "Multidimensional RQA"
  )
}

#' @rdname rqa
#' @export
print.dynrqa <- function(x, digits = 2L, ...) {
  .print_result(x, digits)
}

#' @rdname rqa
#' @export
summary.dynrqa <- function(object, digits = 2L, ...) {
  .tidy_table(object$metrics, digits)
}

# Resolve `unit` (label or row number) to one row index.
.match_unit <- function(units, unit) {
  if (is.null(unit)) {
    return(1L)
  }
  idx <- if (is.numeric(unit)) {
    as.integer(unit)
  } else {
    match(as.character(unit), units)
  }
  .check(length(idx) == 1L && !is.na(idx) && idx >= 1L && idx <= length(units),
    sprintf(
      "Unknown `unit` %s. Use a label from the `unit` column of summary().",
      sQuote(paste(unit, collapse = ", "), FALSE)
    ),
    class = "dynrqa_unknown_unit"
  )
  idx
}

#' @rdname rqa
#' @export
plot.dynrqa <- function(x, type = c("recurrence", "lines", "metrics"),
                        unit = NULL, measure = "DET",
                        style = c(
                          "clean", "sequence", "states", "structure",
                          "distance", "difference"
                        ),
                        digits = 2L, point_size = 1,
                        scale = c("rank", "linear"), breaks = NULL,
                        colors = NULL, ...) {
  type <- match.arg(type)
  style <- match.arg(style)
  scale <- match.arg(scale)
  .check(
    is.null(colors) || (is.character(colors) && length(colors) >= 2L &&
      .are_colours(colors)),
    "`colors` must be NULL or at least two valid colour names."
  )
  digits <- .check_digits(digits)
  .check(
    is.numeric(point_size) && length(point_size) == 1L &&
      is.finite(point_size) && point_size >= 1,
    "`point_size` must be a single number of at least 1."
  )
  switch(type,
    recurrence = {
      idx <- .match_unit(x$metrics$unit, unit)
      pp <- x$pairs[[idx]]
      s <- x$settings
      s$scale <- s$scales[idx]
      s$radius <- s$radii[idx]
      row <- x$metrics[idx, , drop = FALSE]
      labels <- .axis_labels(x, idx)
      if (style %in% c("distance", "difference")) {
        .check(pp$px$kind == "continuous",
          sprintf(paste0(
            "style = \"%s\" colours every cell by a distance: it needs ",
            "continuous data with one radius (not a joint plot)."
          ), style),
          class = "dynrqa_bad_input"
        )
        .check(style != "difference" || ncol(pp$px$v) == 1L,
          paste(
            "style = \"difference\" needs one variable and embed = 1:",
            "a difference between vectors has no sign."
          ),
          class = "dynrqa_bad_input"
        )
        .plot_unthresholded(
          if (style == "distance") {
            .distance_matrix(pp$px, pp$py, s)
          } else {
            .difference_matrix(pp$px, pp$py)
          },
          style, scale, breaks, colors, digits,
          main = sprintf(
            "%s plot (%s): %s",
            if (style == "distance") "Distance" else "Difference",
            .kind_label(x$kind), row$unit
          ),
          subtitle = if (style == "distance") {
            sprintf(
              "dark: close   light: far   radius %s   %s steps",
              .fmt_num(s$radius, digits), scale
            )
          } else {
            sprintf(
              "%s   %s steps",
              if (is.null(colors)) {
                "blue: horizontal time point higher   red: lower"
              } else {
                "first colour: horizontal time point lower   last: higher"
              },
              scale
            )
          },
          xlab = labels[1L], ylab = labels[2L]
        )
        return(invisible(NULL))
      }
      if (style == "structure") {
        .plot_structure(.rp_matrix(pp$px, pp$py, s),
          s$min_diag, s$min_vert,
          main = sprintf(
            "Recurrence plot (%s): %s", .kind_label(x$kind), row$unit
          ),
          subtitle = sprintf(
            "DET %s%%   LAM %s%%   lines of at least %d (diagonal) and %d (vertical)",
            .fmt_num(row$DET, digits), .fmt_num(row$LAM, digits),
            s$min_diag, s$min_vert
          ),
          xlab = labels[1L], ylab = labels[2L], point_size = point_size
        )
        return(invisible(NULL))
      }
      .check(style != "states" || pp$px$kind == "categorical",
        "style = \"states\" colours cells by state: it needs categorical data.",
        class = "dynrqa_bad_input"
      )
      .check(
        style != "sequence" || pp$px$kind == "categorical" ||
          (pp$px$kind == "continuous" && x$kind %in% c("auto", "cross") &&
            NCOL(x$raw[[idx]]$x) == 1L),
        paste(
          "style = \"sequence\" draws one sequence per axis;",
          "use \"clean\" for several variables."
        ),
        class = "dynrqa_bad_input"
      )
      .plot_recurrence(.rp_matrix(pp$px, pp$py, s), pp$px, pp$py, style,
        main = sprintf(
          "Recurrence plot (%s): %s", .kind_label(x$kind), row$unit
        ),
        subtitle = sprintf(
          "RR %s%%   DET %s%%   LAM %s%%",
          .fmt_num(row$RR, digits),
          .fmt_num(row$DET, digits),
          .fmt_num(row$LAM, digits)
        ),
        xlab = labels[1L], ylab = labels[2L], point_size = point_size,
        state_cols = if (pp$px$kind == "categorical") {
          .state_palette(.fit_states(x))
        }
      )
    },
    lines = {
      lines <- if (is.null(unit)) {
        x$lines
      } else {
        line_lengths(x, unit = unit)
      }
      .plot_line_lengths(lines, x$settings$min_diag, x$settings$min_vert,
        main = sprintf(
          "%s: line lengths%s", .kind_label(x$kind),
          if (is.null(unit)) "" else paste0(" (", unit, ")")
        )
      )
    },
    metrics = {
      .check(
        measure %in% .rqa_measures,
        sprintf("Unknown measure %s.", sQuote(measure, FALSE))
      )
      grp <- if ("group" %in% names(x$metrics)) x$metrics$group else NULL
      .plot_metric_strip(x$metrics[[measure]], grp, measure,
        main = sprintf(
          "%s: %s per %s", .kind_label(x$kind),
          measure,
          if (x$kind == "cross") "pair" else "unit"
        )
      )
    }
  )
  invisible(NULL)
}

.axis_labels <- function(x, idx) {
  if (x$kind == "cross") {
    row <- x$metrics[idx, , drop = FALSE]
    c(
      sprintf("x: %s (time point)", row$x),
      sprintf("y: %s (time point)", row$y)
    )
  } else {
    c("time point", "time point")
  }
}

#' Line-length distribution of an RQA result
#'
#' @description
#' The line measures of recurrence quantification analysis summarize two
#' distributions: the lengths of the diagonal lines and the lengths of the
#' vertical lines of the recurrence plot (Marwan et al. 2007). The
#' distributions show what a single measure condenses, such as whether a
#' mean line length reflects many short lines or a few long ones.
#'
#' `line_lengths()` returns both distributions for the units of a result,
#' tabulated by length. Runs shorter than the minimum line length are
#' included and flagged, so that the table gives the full distribution
#' behind `DET`, `L`, `ENTR`, `LAM` and `TT`.
#'
#' @param x A result of [rqa()], [cross()], [md()] or
#'   [joint()].
#' @param unit Optional. Unit labels from the `unit` column of `summary()`,
#'   or row numbers. Default `NULL`, every unit.
#' @param type `"all"` (default), `"diagonal"` or `"vertical"`.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit, line
#'   type and length that occurs, with the columns
#'   \describe{
#'     \item{`unit`}{character: the label of the unit.}
#'     \item{`type`}{character: `"diagonal"` or `"vertical"`.}
#'     \item{`length`}{integer: the length of the run, from 1.}
#'     \item{`count`}{integer: the number of runs of that length.}
#'     \item{`counted`}{logical: whether the length reaches the minimum
#'       line length and so enters the line measures.}
#'   }
#'   A unit without a recurrent point has no row.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Marwan, N., Romano, M. C., Thiel, M., & Kurths, J. (2007). Recurrence
#' plots for the analysis of complex systems. *Physics Reports, 438*(5-6),
#' 237-329. \doi{10.1016/j.physrep.2006.11.001}
#'
#' @seealso [rqa()] for the measures. [white_lines()] for the white
#'   vertical lines. [bootstrapped()], which resamples these lists.
#'
#' @examples
#' fit <- rqa(c("a", "b", "a", "b", "a", "c", "a", "b"))
#' line_lengths(fit)
#' line_lengths(fit, type = "diagonal")
#' @export
line_lengths <- function(x, unit = NULL,
                         type = c("all", "diagonal", "vertical")) {
  .check(
    inherits(x, "dynrqa"),
    "`x` must be a result of rqa(), cross() or md()."
  )
  type <- match.arg(type)
  lines <- x$lines
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$metrics$unit, u), integer(1))
    lines <- lines[lines$unit %in% x$metrics$unit[idx], , drop = FALSE]
  }
  if (type != "all") lines <- lines[lines$type == type, , drop = FALSE]
  .tidy_table(lines)
}

# Print method of every tidy table; here so that the help topic is `rqa`.
#' @rdname rqa
#' @export
print.dynrqa_table <- function(x, digits = attr(x, "digits") %||% 2L,
                               n = NULL, ...) {
  digits <- .check_digits(digits)
  .check(
    is.null(n) || (is.numeric(n) && length(n) == 1L && !is.na(n) && n >= 1),
    "`n` must be NULL or a single positive number (Inf prints every row)."
  )
  rows <- if (is.null(n)) .preview_rows(nrow(x)) else min(n, nrow(x))
  .print_block(.fmt_table(utils::head(x, rows), digits))
  if (nrow(x) > rows) {
    cat(sprintf(
      "# ... %d more rows: print(x, n = Inf) shows them all.\n",
      nrow(x) - rows
    ))
  }
  invisible(x)
}
