# One resolver turns every supported input into a set of sequences plus a
# tidy table describing them (the role Nestimate's .as_sequences() plays).
# Adapted from lagdynamics (R/prepare-long.R, R/ingest-objects.R): objects
# from tna / Nestimate / TraMineR are read through their plain list, matrix
# and attribute structure, never through those packages' functions.
#
# Missing values: a trailing NA run in wide data is padding and is dropped;
# an internal NA is a position that recurs with nothing, so it ends lines
# but keeps the time axis intact. No other value is ever removed.

.seq_object_classes <- c(
  "tna", "group_tna", "tna_seq_data", "tna_data",
  "nestimate_data", "netobject", "netobject_group",
  "stslist"
)

# Returns list(seqs = <list of vectors or matrices>, units = <data.frame>).
# `wide_as`: in wide input, are rows sequences ("sequences") or is the
# whole table one multivariate sequence with variables in columns
# ("variables", used by md())?
.resolve_sequences <- function(data, actor = NULL, action = NULL, time = NULL,
                               session = NULL, order = NULL, group = NULL,
                               team = NULL, time_threshold = 900,
                               wide_as = c("sequences", "variables"),
                               split_group = FALSE) {
  .drop_empty(.read_sequences(
    data,
    actor = actor, action = action, time = time, session = session,
    order = order, group = group, team = team,
    time_threshold = time_threshold, wide_as = wide_as,
    split_group = split_group
  ))
}

# A sequence with no position has nothing to analyse: a wide row that is
# entirely missing, say. It is left out with a warning that names it, so the
# other sequences are still analysed. No observed value is ever removed.
.drop_empty <- function(input) {
  empty <- vapply(input$seqs, \(s) NROW(s) == 0L, logical(1))
  if (!any(empty)) {
    return(input)
  }
  .check(!all(empty), "No sequence has an observed value.",
    class = "dynrqa_too_short"
  )
  .warn(
    sprintf(
      "%d sequence(s) have no observed value and are left out: %s%s.",
      sum(empty),
      paste(utils::head(input$units$unit[empty], 5L), collapse = ", "),
      if (sum(empty) > 5L) ", ..." else ""
    ),
    "dynrqa_empty_sequence"
  )
  units <- input$units[!empty, , drop = FALSE]
  rownames(units) <- NULL
  list(seqs = input$seqs[!empty], units = units)
}

.read_sequences <- function(data, actor = NULL, action = NULL, time = NULL,
                            session = NULL, order = NULL, group = NULL,
                            team = NULL, time_threshold = 900,
                            wide_as = c("sequences", "variables"),
                            split_group = FALSE) {
  wide_as <- match.arg(wide_as)
  .check(!is.null(data), "`data` is NULL.")
  .check(
    is.numeric(time_threshold) && length(time_threshold) == 1L &&
      is.finite(time_threshold) && time_threshold > 0,
    "`time_threshold` must be a single positive number of seconds."
  )

  if (inherits(data, .seq_object_classes)) {
    return(.sequences_from_object(data))
  }
  if (is.data.frame(data) && !is.null(action)) {
    return(.sequences_from_long(
      data, actor, action, time, session, order,
      group, team, time_threshold, split_group
    ))
  }
  .check(
    is.null(team),
    "`team` needs long-format data with `actor` and `action`."
  )
  if (wide_as == "variables" && (is.data.frame(data) || is.matrix(data))) {
    # as.matrix() pads numbers to a common width in a table of mixed types
    # ("1" becomes " 1" beside "10"); convert column by column instead.
    # Only tables as.matrix() would turn into text are affected: a column of
    # text or a factor beside others. Numbers with logicals stay numeric.
    mixed <- is.data.frame(data) &&
      all(vapply(data, \(col) is.null(dim(col)), logical(1))) &&
      any(vapply(data, \(col) is.character(col) || is.factor(col), logical(1)))
    m <- if (mixed) {
      matrix(
        unlist(lapply(data, as.character), use.names = FALSE),
        nrow = nrow(data), dimnames = list(NULL, names(data))
      )
    } else {
      as.matrix(data)
    }
    .check(ncol(m) >= 1L && nrow(m) >= 1L, "`data` has no rows or columns.")
    return(list(
      seqs = list(m),
      units = data.frame(unit = "1", stringsAsFactors = FALSE)
    ))
  }
  if (is.data.frame(data) || is.matrix(data)) {
    return(.sequences_from_wide(
      as.data.frame(data, stringsAsFactors = FALSE),
      actor, group
    ))
  }
  if (is.list(data)) {
    return(.sequences_from_list(data))
  }
  if (is.atomic(data) || stats::is.ts(data)) {
    v <- if (is.factor(data)) as.character(data) else as.vector(data)
    return(list(
      seqs = list(v),
      units = data.frame(unit = "1", stringsAsFactors = FALSE)
    ))
  }
  .abort(sprintf(
    "Unsupported input of class %s.",
    paste(class(data), collapse = "/")
  ))
}

# ---- states that never recur ------------------------------------------------
# The positions of the states named in `non_recurrent` become missing, and a
# missing value recurs with nothing (dead air in a communication log, a state
# outside the question). No position is removed, so the time axis is kept.
# A vector is marked value by value. A matrix is marked by row when `whole`
# is TRUE (md(): a configuration recurs or not as a whole, so only a time
# point at which every variable is in such a state is marked) and value by
# value otherwise (joint(): every variable has a plot of its own).
.non_recurrent <- function(seqs, states, type, whole = TRUE) {
  if (is.null(states)) {
    return(seqs)
  }
  .check(
    is.atomic(states) && length(states) >= 1L && !anyNA(states),
    "`non_recurrent` must name one or more states."
  )
  .check(
    type == "categorical",
    paste(
      "`non_recurrent` names states of categorical data. Continuous",
      "data recur within a radius; code a value as NA instead."
    )
  )
  states <- as.character(states)
  present <- unique(unlist(lapply(seqs, \(s) unique(as.character(s)))))
  absent <- setdiff(states, present)
  .check(
    length(absent) == 0L,
    sprintf(
      "`non_recurrent` names %d state(s) that the data do not hold: %s.",
      length(absent), paste(sQuote(absent, FALSE), collapse = ", ")
    )
  )
  lapply(seqs, \(s) {
    hit <- as.character(s) %in% states
    if (!is.matrix(s)) {
      s[hit] <- NA
      return(s)
    }
    hit <- matrix(hit, nrow = nrow(s))
    if (whole) {
      s[rowSums(hit) == ncol(s), ] <- NA
    } else {
      s[hit] <- NA
    }
    s
  })
}

# ---- long event logs --------------------------------------------------------
# `split_group`: FALSE keeps `group` a label that must be constant within a
# sequence; TRUE lets `group` (one or more columns) split each sequence into
# one piece per group value (see .split_by_group()).
.sequences_from_long <- function(data, actor, action, time, session, order,
                                 group, team, time_threshold,
                                 split_group = FALSE) {
  .check(nrow(data) > 0L, "`data` has no rows.")
  cols <- c(
    actor = list(actor), action = list(action), time = list(time),
    session = list(session), order = list(order),
    group = list(group), team = list(team)
  )
  Map(\(v, nm) if (!is.null(v)) .check_cols(data, v, nm), cols, names(cols))
  .check(
    length(actor) <= 1L && length(time) <= 1L && length(session) <= 1L &&
      length(order) <= 1L && length(team) <= 1L,
    "`actor`, `time`, `session`, `order` and `team` each name one column."
  )
  .check(
    split_group || length(group) <= 1L,
    paste(
      "Here `group` names one column: several group columns split",
      "sequences, which is not defined for pairs and teams."
    )
  )
  .check(
    is.null(team) || !is.null(actor),
    "`team` needs `actor`: a team is a set of actors."
  )

  # Every event needs a finite timestamp: a missing or infinite one cannot be
  # placed in time, and gap splitting would lose its row. It is rejected here,
  # before ordering or splitting, so no observed event is ever dropped.
  tsec <- if (!is.null(time)) .time_seconds(data[[time]], time) else NULL
  ordkey <- if (!is.null(order)) {
    data[[order]]
  } else if (!is.null(tsec)) {
    tsec
  } else {
    seq_len(nrow(data))
  }

  key_cols <- c(actor, session)
  # Sequences keep the order in which they first appear in the data. The key
  # joins integer codes, one per distinct value of each column (NA is a value
  # of its own), so no text in the data can make two sequences look alike:
  # neither a separator inside an id nor the text "NA" beside a missing id.
  key <- if (length(key_cols) > 0L) {
    codes <- lapply(data[key_cols], \(v) {
      v <- as.character(v)
      match(v, unique(v))
    })
    do.call(paste, c(unname(codes), sep = "-"))
  } else {
    rep("1", nrow(data))
  }
  grp <- factor(key, levels = unique(key))
  rows_by_grp <- split(seq_len(nrow(data)), grp)
  split_on_gap <- !is.null(tsec) && is.null(session)

  pieces <- lapply(rows_by_grp, \(ix) {
    o <- ix[order(ordkey[ix], ix)]
    if (split_on_gap) {
      cut <- cumsum(c(0, diff(tsec[o])) > time_threshold)
      unname(split(o, cut))
    } else {
      list(o)
    }
  })
  n_pieces <- vapply(pieces, length, integer(1))
  # The actor / session sequences come first, exactly as without `group`;
  # `group` then labels them or splits each one into its pieces.
  parent_rows <- unlist(pieces, recursive = FALSE, use.names = FALSE)

  first_row <- vapply(parent_rows, `[`, integer(1), 1L)
  parents <- data.frame(row.names = seq_along(parent_rows))
  if (!is.null(team)) {
    parents$team <- .constant_within(data, team, parent_rows, "team")
  }
  if (!is.null(actor)) parents$actor <- as.character(data[[actor]][first_row])
  if (!is.null(session)) {
    parents$session <- as.character(data[[session]][first_row])
  } else if (split_on_gap && any(n_pieces > 1L)) {
    parents$session <- as.character(unlist(lapply(n_pieces, seq_len)))
  }
  grouped <- .split_by_group(data, group, parent_rows, split_group)
  rows <- grouped$rows
  units <- parents[grouped$parent, , drop = FALSE]
  if (!is.null(group)) units$group <- grouped$group

  label_cols <- c("actor", "session", if (grouped$split) "group")
  label_parts <- units[intersect(label_cols, names(units))]
  # A missing id is shown as <NA> in the label, apart from the text "NA".
  label_parts[] <- lapply(label_parts, \(v) ifelse(is.na(v), "<NA>", v))
  unit <- if (ncol(label_parts) > 0L) {
    do.call(paste, c(label_parts, sep = " / "))
  } else {
    rep("1", length(rows))
  }
  units <- cbind(
    data.frame(unit = make.unique(unit), stringsAsFactors = FALSE),
    units
  )
  rownames(units) <- NULL

  seqs <- lapply(rows, \(ix) .long_values(data, action, ix))
  list(seqs = seqs, units = units)
}

.long_values <- function(data, action, ix) {
  if (length(action) == 1L) {
    v <- data[[action]][ix]
    if (is.factor(v)) as.character(v) else v
  } else {
    as.matrix(data[ix, action, drop = FALSE])
  }
}

.check_cols <- function(data, cols, arg) {
  .check(
    is.character(cols) && length(cols) >= 1L,
    sprintf("`%s` must name column(s) of `data`.", arg)
  )
  missing_cols <- setdiff(cols, names(data))
  .check(length(missing_cols) == 0L,
    sprintf(
      "`%s`: column(s) %s not found in `data`.", arg,
      paste(sQuote(missing_cols, FALSE), collapse = ", ")
    ),
    class = "dynrqa_missing_column"
  )
}

# `group` applied to the actor / session sequences (`parent_rows`, each in
# time order). Returns the rows of every resulting sequence, the parent each
# one came from, its group label, and whether any parent was split.
# Without `split_group` the group must be constant within a sequence. With
# it, each parent is cut where the group changes. A group value that comes
# back after another one is an error: its two runs are separate stretches of
# time, and joining them would put recurrences across the seam.
.split_by_group <- function(data, group, parent_rows, split_group) {
  whole <- list(
    rows = parent_rows, parent = seq_along(parent_rows),
    group = NULL, split = FALSE
  )
  if (is.null(group)) {
    return(whole)
  }
  if (!split_group) {
    whole$group <- .constant_within(data, group, parent_rows, "group")
    return(whole)
  }
  cols <- unname(lapply(data[group], as.character))
  # The key joins integer codes, one per distinct value (NA is a value of
  # its own), so no text in the data can make two groups look alike.
  key <- do.call(paste, c(lapply(cols, \(v) match(v, unique(v))), sep = "-"))
  # The label shows a missing value as <NA>, apart from the text "NA".
  shown <- if (length(cols) == 1L) {
    cols[[1L]]
  } else {
    pasted <- do.call(paste, c(
      lapply(cols, \(v) ifelse(is.na(v), "<NA>", v)), sep = " / "
    ))
    # Two different combinations can paste to the same text (a value may
    # contain the separator): the later one gets a numbered label, so a
    # label always stands for one combination.
    first <- !duplicated(key)
    labels <- make.unique(pasted[first], sep = " #")
    labels[match(key, key[first])]
  }
  cut <- lapply(parent_rows, \(ix) {
    runs <- rle(key[ix])
    back <- anyDuplicated(runs$values)
    .check(back == 0L,
      sprintf(
        paste0(
          "`group` value %s occurs in separate runs within one sequence, ",
          "so splitting by it would join stretches of time that are not ",
          "adjacent. Add a `session` column that numbers the runs."
        ),
        sQuote(shown[ix[cumsum(runs$lengths)[max(back, 1L)]]], FALSE)
      ),
      class = "dynrqa_bad_grouping"
    )
    unname(split(ix, rep(seq_along(runs$lengths), runs$lengths)))
  })
  n_cut <- vapply(cut, length, integer(1))
  rows <- unlist(cut, recursive = FALSE, use.names = FALSE)
  list(
    rows = rows, parent = rep(seq_along(parent_rows), n_cut),
    group = shown[vapply(rows, `[`, integer(1), 1L)],
    split = any(n_cut > 1L)
  )
}

# `action` and `value` name the same column(s): `action` reads naturally for
# coded events, `value` for measured series. Only one may be given.
.action_arg <- function(action, value) {
  .check(
    is.null(action) || is.null(value),
    "Give `action` or `value`, not both: they name the same column(s)."
  )
  action %||% value
}

# A sequence-level attribute (group, team) must be constant within each
# recovered sequence; otherwise a sequence would belong to two groups.
# A team must also be known: pairs are formed within teams, and a sequence
# with a missing team would belong to none, so its pairs would vanish. A
# missing `group` stays a label of its own (NA) and the sequence is kept.
.constant_within <- function(data, col, rows, arg) {
  if (identical(arg, "team")) {
    no_team <- which(is.na(data[[col]]))
    .check(length(no_team) == 0L,
      sprintf(
        paste0(
          "`team` column %s is missing in %d row(s) (%s). Every actor ",
          "needs a team: give these rows a team value."
        ),
        sQuote(col, FALSE), length(no_team), .row_list(no_team)
      ),
      class = "dynrqa_bad_grouping"
    )
  }
  vals <- lapply(rows, \(ix) unique(as.character(data[[col]][ix])))
  bad <- vapply(vals, length, integer(1)) != 1L
  .check(!any(bad),
    sprintf(
      paste0(
        "`%s` column %s is not constant within a sequence: ",
        "one sequence spans %s."
      ), arg, sQuote(col, FALSE),
      paste(sQuote(vals[[which(bad)[1L]]], FALSE), collapse = ", ")
    ),
    class = "dynrqa_bad_grouping"
  )
  vapply(vals, `[`, character(1), 1L)
}

# Row numbers for a message: the first five, then "...".
.row_list <- function(rows) {
  paste0(
    "row", if (length(rows) > 1L) "s" else "", " ",
    paste(utils::head(rows, 5L), collapse = ", "),
    if (length(rows) > 5L) ", ..." else ""
  )
}

# Timestamps in seconds. Every value must be finite: a missing or infinite
# timestamp is a classed error naming the column and the rows.
.time_seconds <- function(v, col = "time") {
  tsec <- .time_values(v)
  bad <- which(!is.finite(tsec))
  .check(length(bad) == 0L,
    sprintf(
      paste0(
        "`time` column %s has %d missing or infinite value(s) (%s). ",
        "Every event needs a finite timestamp: fill or remove these ",
        "rows before the call."
      ),
      sQuote(col, FALSE), length(bad), .row_list(bad)
    ),
    class = "dynrqa_bad_time"
  )
  tsec
}

.time_values <- function(v) {
  if (inherits(v, "POSIXt")) {
    return(as.numeric(as.POSIXct(v)))
  }
  if (inherits(v, "Date")) {
    return(as.numeric(v) * 86400)
  }
  if (is.numeric(v)) {
    return(as.numeric(v))
  }
  parsed <- as.POSIXct(as.character(v),
    tz = "UTC",
    tryFormats = c(
      "%Y-%m-%d %H:%M:%OS", "%Y/%m/%d %H:%M:%OS",
      "%Y-%m-%d %H:%M", "%Y-%m-%d"
    ),
    optional = TRUE
  )
  .check(!all(is.na(parsed)) && sum(is.na(parsed)) == sum(is.na(v)),
    paste0(
      "`time` could not be read as date-times. Convert it to POSIXct ",
      "(or numeric seconds) before the call."
    ),
    class = "dynrqa_bad_time"
  )
  as.numeric(parsed)
}

# ---- wide tables, lists, objects -------------------------------------------
.drop_trailing_na <- function(v) {
  observed <- which(!is.na(v))
  if (length(observed) == 0L) {
    return(v[0L])
  }
  v[seq_len(max(observed))]
}

.sequences_from_wide <- function(df, actor, group) {
  id_cols <- c(actor, group)
  if (length(id_cols) > 0L) .check_cols(df, id_cols, "actor/group")
  state_cols <- setdiff(names(df), id_cols)
  .check(length(state_cols) >= 1L, "Wide `data` has no state columns.")
  states <- df[state_cols]
  states[] <- lapply(states, \(v) if (is.factor(v)) as.character(v) else v)
  seqs <- lapply(
    seq_len(nrow(states)),
    \(i) .drop_trailing_na(unlist(states[i, ], use.names = FALSE))
  )
  unit <- if (!is.null(actor)) {
    as.character(df[[actor]])
  } else {
    as.character(seq_len(nrow(df)))
  }
  units <- data.frame(unit = make.unique(unit), stringsAsFactors = FALSE)
  if (!is.null(group)) units$group <- as.character(df[[group]])
  list(seqs = seqs, units = units)
}

.sequences_from_list <- function(x) {
  .check(length(x) >= 1L, "`data` is an empty list.")
  ok <- vapply(x, \(v) is.atomic(v) && !is.null(v), logical(1))
  .check(all(ok), "A list `data` must hold one atomic vector per sequence.")
  seqs <- lapply(x, \(v) if (is.factor(v)) as.character(v) else as.vector(v))
  unit <- names(x) %||% as.character(seq_along(x))
  unit[!nzchar(unit)] <- as.character(seq_along(x))[!nzchar(unit)]
  list(
    seqs = unname(seqs),
    units = data.frame(unit = make.unique(unit), stringsAsFactors = FALSE)
  )
}

.sequences_from_object <- function(x) {
  if (inherits(x, c("group_tna", "netobject_group"))) {
    parts <- lapply(unclass(x), .sequences_from_object)
    labels <- names(x) %||% as.character(seq_along(parts))
    units <- do.call(rbind, Map(\(p, g) {
      cbind(p$units, group = g, stringsAsFactors = FALSE)
    }, parts, labels))
    units$unit <- make.unique(paste(units$group, units$unit, sep = " / "))
    rownames(units) <- NULL
    return(list(
      seqs = unlist(lapply(parts, `[[`, "seqs"),
        recursive = FALSE,
        use.names = FALSE
      ),
      units = units
    ))
  }
  if (inherits(x, "tna")) {
    .check(!is.null(x$data),
      paste0(
        "This tna object carries no sequence data (it was built ",
        "from a matrix). Pass the sequences instead."
      ),
      class = "dynrqa_no_sequences"
    )
    return(.sequences_from_code_matrix(x$data))
  }
  if (inherits(x, "tna_seq_data")) {
    return(.sequences_from_code_matrix(x))
  }
  if (inherits(x, c("tna_data", "nestimate_data"))) {
    .check(is.data.frame(x$sequence_data),
      sprintf("This %s object has no $sequence_data.", class(x)[1L]),
      class = "dynrqa_no_sequences"
    )
    return(.sequences_from_wide(x$sequence_data, NULL, NULL))
  }
  if (inherits(x, "netobject")) {
    .check(is.data.frame(x$data),
      "This netobject carries no wide sequence data in $data.",
      class = "dynrqa_no_sequences"
    )
    return(.sequences_from_wide(x$data, NULL, NULL))
  }
  # stslist (TraMineR): factor-coded states; void / missing codes are padding
  m <- as.matrix(as.data.frame(x, stringsAsFactors = FALSE))
  void <- as.character(c(attr(x, "void"), attr(x, "nr")))
  m[m %in% void | !nzchar(m)] <- NA
  .sequences_from_wide(as.data.frame(m, stringsAsFactors = FALSE), NULL, NULL)
}

# tna_seq_data: integer codes (rows = sequences), labels in attr "alphabet".
.sequences_from_code_matrix <- function(d) {
  alphabet <- attr(d, "alphabet")
  codes <- matrix(as.integer(d), nrow = nrow(d))
  states <- if (!is.null(alphabet)) {
    matrix(alphabet[codes], nrow = nrow(codes))
  } else {
    codes
  }
  .sequences_from_wide(
    as.data.frame(states, stringsAsFactors = FALSE),
    NULL, NULL
  )
}
