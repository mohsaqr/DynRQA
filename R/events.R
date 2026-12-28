#' Unfold a log of timed events into a regularly sampled series of states
#'
#' @description
#' `event_series()` turns a log of events that have a start and a duration
#' (an utterance, a button press, a visit to a page) into a series with one
#' state per time step. One row of the result is one time step of a team, or
#' of an actor.
#'
#' Recurrence analysis of a log treats every event as one position, whatever
#' its length, and leaves out the time in which nothing happens. A regularly
#' sampled series keeps both: an event of ten seconds fills ten steps of one
#' second, and the time without an event is a state of its own. Landfair et
#' al. (2026) call the two forms the sequential and the time series structure
#' of communication data, and show that the measures of the two differ.
#'
#' The result is the input of [rqa()], with the states that should not count
#' as repetition (silence) named in `non_recurrent`. It does not say which of
#' the two structures suits a question: that depends on whether the timing
#' and the duration of the events carry meaning.
#'
#' @details
#' Time is divided into steps of `step` seconds, starting at the first event
#' of the team (of the data without `team`). An actor is active in a step
#' when one of its events overlaps the step: an event of 4.14 seconds that
#' starts at 0 is active in the five steps from 0 to 4. An event without
#' duration is active in the step in which it starts. The series ends with
#' the step in which the last event ends.
#'
#' With `by = "team"` the state of a step names the actors that are active
#' in it, in alphabetical order and joined by `" + "`: the state of the team
#' as a whole (Landfair et al. 2026). With `action`, each actor is named
#' with its action, as `"actor: action"`. With `by = "actor"` every actor
#' has a series of its own, for [cross()], [joint()] or [md()] with `team`.
#'
#' When two events of one actor overlap the same step, the step takes the
#' action of the event that starts first.
#'
#' @param data A data frame with one row per event.
#' @param actor Name of the column that identifies who produced the event.
#' @param start Name of the column with the start of each event: numbers in
#'   seconds, date-times (`POSIXct`), dates, or text in a standard date-time
#'   format.
#' @param duration Name of the column with the length of each event in
#'   seconds. Give `duration` or `end`, not both.
#' @param end Name of the column with the end of each event, in the form of
#'   `start`.
#' @param action Name of a column with the kind of each event (default
#'   `NULL`). When `NULL`, an actor is either active or not.
#' @param team Name of a column that identifies the team of each event
#'   (default `NULL`: all actors form one team). Each team has its own time
#'   axis, which starts at its first event.
#' @param step Length of a time step in seconds (default 1). A shorter step
#'   gives a longer series, in which a state of some duration repeats itself
#'   over more steps.
#' @param by What one row of the result is:
#'   \itemize{
#'     \item `"team"` (default): one time step of a team, with the joint
#'       state of its actors.
#'     \item `"actor"`: one time step of an actor, with the state of that
#'       actor.
#'   }
#' @param silent Label of the state in which no event takes place (default
#'   `"silent"`).
#'
#' @return A data frame with one row per time step, sorted by time within
#'   team (and actor), with the columns:
#'   \describe{
#'     \item{`team`}{character: the team. Present when `team` is given.}
#'     \item{`actor`}{character: the actor. Present with `by = "actor"`.}
#'     \item{`time`}{numeric: the start of the step, in seconds from the
#'       first event of the team.}
#'     \item{`state`}{character: the state in that step. `silent` when no
#'       event overlaps it.}
#'     \item{`active`}{integer: the number of active actors in the step.
#'       Present with `by = "team"`.}
#'   }
#'
#' @section Errors:
#' \describe{
#'   \item{`dynrqa_missing_column`}{A named column is not in `data`.}
#'   \item{`dynrqa_bad_time`}{A start, end or duration is missing, infinite
#'     or negative, or an event ends before it starts.}
#'   \item{`dynrqa_bad_input`}{Neither or both of `duration` and `end` are
#'     given, `step` is not a positive number, an actor is missing, or the
#'     series would have more than ten million rows (use a longer `step`).}
#' }
#'
#' @references
#' Landfair, J. T., Peel, M. A., Johnson, C. J., Amazeen, P. G., & Cooke,
#' N. J. (2026). Applications of categorical recurrence quantification
#' analysis to communications in teams: Lessons learned and best practices.
#' *Journal of Cognitive Engineering and Decision Making*.
#' \doi{10.1177/15553434261494809}
#'
#' @seealso [rqa()] for the analysis of the series, with `non_recurrent` for
#'   the silent state; [md()] and [joint()] for the series of several actors.
#'
#' @examples
#' # Three radio transmissions of two operators, in seconds
#' radio <- data.frame(
#'   operator = c("ana", "ben", "ana"),
#'   start = c(0, 3, 6),
#'   seconds = c(2, 2, 1)
#' )
#'
#' # One state per second: who is transmitting
#' series <- event_series(radio, actor = "operator", start = "start",
#'                        duration = "seconds")
#' series
#'
#' # Silence at two moments is not counted as a repetition
#' rqa(series, action = "state", order = "time", non_recurrent = "silent")
#'
#' # One series per operator
#' event_series(radio, actor = "operator", start = "start",
#'              duration = "seconds", by = "actor")
#' @export
event_series <- function(data, actor, start, duration = NULL, end = NULL,
                         action = NULL, team = NULL, step = 1,
                         by = c("team", "actor"), silent = "silent") {
  by <- match.arg(by)
  .check(is.data.frame(data) && nrow(data) >= 1L,
    "`data` must be a data frame with one row per event."
  )
  .check(
    !missing(actor) && !missing(start),
    "`actor` and `start` must name columns of `data`."
  )
  .check(
    xor(is.null(duration), is.null(end)),
    "Give the length of the events as `duration` or as `end`, not both."
  )
  .check(
    is.numeric(step) && length(step) == 1L && is.finite(step) && step > 0,
    "`step` must be a single positive number of seconds."
  )
  .check(
    is.character(silent) && length(silent) == 1L && !is.na(silent),
    "`silent` must be a single label."
  )
  .check_cols(data, c(actor, start, duration, end, action, team), "column")
  who <- as.character(data[[actor]])
  .check(!anyNA(who), sprintf(
    "`actor` column %s has %d missing value(s) (%s).",
    sQuote(actor, FALSE), sum(is.na(who)), .row_list(which(is.na(who)))
  ))
  from <- .time_seconds(data[[start]], start)
  to <- if (is.null(end)) {
    len <- data[[duration]]
    bad <- which(!is.numeric(len) | !is.finite(len) | len < 0)
    .check(is.numeric(len) && length(bad) == 0L,
      sprintf(
        paste0(
          "`duration` column %s must hold finite numbers of seconds >= 0",
          " (%s)."
        ),
        sQuote(duration, FALSE), .row_list(bad)
      ),
      class = "dynrqa_bad_time"
    )
    from + len
  } else {
    .time_seconds(data[[end]], end)
  }
  early <- which(to < from)
  .check(length(early) == 0L,
    sprintf(
      "%d event(s) end before they start (%s).",
      length(early), .row_list(early)
    ),
    class = "dynrqa_bad_time"
  )
  group <- if (is.null(team)) rep("all", nrow(data)) else as.character(data[[team]])
  .check(!anyNA(group), sprintf(
    "`team` column %s has missing values.", sQuote(team %||% "", FALSE)
  ))
  label <- if (is.null(action)) rep("active", nrow(data)) else as.character(data[[action]])
  .check(!anyNA(label), sprintf(
    "`action` column %s has missing values.", sQuote(action %||% "", FALSE)
  ))

  # steps of each team, counted from its first event; a small tolerance
  # keeps an event that ends exactly on a step boundary out of the next step
  teams <- unique(group)
  origin <- tapply(from, factor(group, levels = teams), min)
  final <- tapply(to, factor(group, levels = teams), max)
  eps <- 1e-9
  n_steps <- pmax(1, ceiling((final - origin) / step - eps))
  members <- lapply(teams, \(tm) sort(unique(who[group == tm])))
  rows <- sum(n_steps * if (by == "team") 1 else lengths(members))
  .check(rows <= 1e7, sprintf(
    "The series would have %.0f rows: use a longer `step`.", rows
  ))
  rel <- from - origin[match(group, teams)]
  first <- floor(rel / step + eps)
  last <- pmax(first, ceiling((to - origin[match(group, teams)]) / step - eps) - 1)
  first <- as.integer(first)
  last <- as.integer(last)
  span <- last - first + 1L

  # one row per event and step that it overlaps, earliest event first
  by_start <- order(from)
  event <- rep(by_start, span[by_start])
  occupied <- data.frame(
    team = group[event], actor = who[event],
    bin = sequence(span[by_start], from = first[by_start]),
    label = label[event], stringsAsFactors = FALSE
  )
  key <- paste(occupied$team, occupied$actor, occupied$bin, sep = "\r")
  occupied <- occupied[!duplicated(key), , drop = FALSE]

  out <- if (by == "actor") {
    .actor_steps(occupied, teams, members, n_steps, step, silent)
  } else {
    .team_steps(occupied, teams, n_steps, step, silent, !is.null(action))
  }
  if (is.null(team)) out$team <- NULL
  rownames(out) <- NULL
  out
}

# One row per actor and step: the action of the actor, or `silent`.
.actor_steps <- function(occupied, teams, members, n_steps, step, silent) {
  grid <- do.call(rbind, Map(\(tm, who, n) {
    data.frame(
      team = tm, actor = rep(who, each = n), bin = rep(seq_len(n) - 1L, length(who)),
      stringsAsFactors = FALSE
    )
  }, teams, members, n_steps))
  at <- match(
    paste(grid$team, grid$actor, grid$bin, sep = "\r"),
    paste(occupied$team, occupied$actor, occupied$bin, sep = "\r")
  )
  data.frame(
    team = grid$team, actor = grid$actor, time = grid$bin * step,
    state = ifelse(is.na(at), silent, occupied$label[at]),
    stringsAsFactors = FALSE
  )
}

# One row per team and step: the active actors (with their actions).
.team_steps <- function(occupied, teams, n_steps, step, silent, named) {
  grid <- do.call(rbind, Map(\(tm, n) {
    data.frame(team = tm, bin = seq_len(n) - 1L, stringsAsFactors = FALSE)
  }, teams, n_steps))
  occupied <- occupied[order(occupied$actor), , drop = FALSE]
  part <- if (named) {
    paste(occupied$actor, occupied$label, sep = ": ")
  } else {
    occupied$actor
  }
  key <- paste(occupied$team, occupied$bin, sep = "\r")
  joint <- tapply(part, key, paste, collapse = " + ")
  count <- tapply(part, key, length)
  at <- match(paste(grid$team, grid$bin, sep = "\r"), names(joint))
  data.frame(
    team = grid$team, time = grid$bin * step,
    state = ifelse(is.na(at), silent, unname(joint[at])),
    active = ifelse(is.na(at), 0L, as.integer(count[at])),
    stringsAsFactors = FALSE
  )
}
