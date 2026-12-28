# ---- the tables of a result ---------------------------------------------------
#
# A verb that makes a result returns an object. Its tables are parts of the
# object: print() shows the primary one, summary() returns it, and
# get_results() returns every table by name, each as a data frame.

# The primary table of each kind of result.
.primary_table <- c(
  dynrqa = "metrics", dynrqa_window = "windows", dynrqa_surrogate = "tests",
  dynrqa_comparison = "comparisons", dynrqa_delay = "delays",
  dynrqa_embedding = "dimensions", dynrqa_radius = "radii",
  dynrqa_profile = "peaks", dynrqa_sensitivity = "settings_table",
  dynrqa_sync = "edges", dynrqa_network = "global"
)

.result_kind <- function(result) {
  intersect(class(result), names(.primary_table))[1L]
}

# print() of every result: its primary table.
.print_result <- function(x, digits = 2L) {
  .print_table(x[[.primary_table[[.result_kind(x)]]]], digits)
  invisible(x)
}

# The tables of a result by name: for each, the function that returns it and
# the arguments it accepts. The first is the primary table.
.result_tables <- function(x) {
  table <- \(get, accepts) list(get = get, accepts = accepts)
  by_unit <- c("unit", "digits")
  primary <- table(
    \(digits = 2L) .tidy_table(x[[.primary_table[[.result_kind(x)]]]], digits),
    "digits"
  )
  lines <- table(\(...) line_lengths(x, ...), c("unit", "type"))
  switch(.result_kind(x),
    dynrqa = c(
      list(measures = primary, lines = lines),
      if (identical(x$kind, "joint") &&
        identical(x$settings$type, "continuous")) {
        list(radii = table(\(...) joint_radii(x, ...), by_unit))
      }
    ),
    dynrqa_window = list(windows = primary),
    dynrqa_surrogate = list(
      tests = primary,
      draws = table(
        \(...) surrogate_draws(x, ...), c("unit", "measure", "digits")
      )
    ),
    dynrqa_comparison = list(comparisons = primary),
    dynrqa_delay = list(
      delays = primary,
      curve = table(
        if (identical(x$method, "acf")) {
          \(...) autocorrelation(x, ...)
        } else {
          \(...) mutual_information(x, ...)
        },
        by_unit
      )
    ),
    dynrqa_embedding = list(
      dimensions = primary,
      statistics = table(\(...) cao_statistics(x, ...), by_unit)
    ),
    dynrqa_radius = list(
      radii = primary, curve = table(\(...) radius_curve(x, ...), by_unit)
    ),
    dynrqa_profile = list(
      peaks = primary, profile = table(\(...) lags(x, ...), by_unit)
    ),
    dynrqa_sensitivity = list(settings = primary),
    dynrqa_sync = list(
      edges = primary,
      nodes = table(\(digits = 2L) .tidy_table(x$nodes, digits), "digits")
    ),
    dynrqa_network = list(
      measures = primary,
      nodes = table(\(...) recurrence_nodes(x, ...), by_unit)
    )
  )
}

#' Get the tables of a result as data frames
#'
#' @description
#' `get_results()` returns a table of a result as a data frame. A verb that
#' makes a result, such as [rqa()], [windowed()] or [surrogate()],
#' returns an object. Its tables are parts of that object: a primary table
#' with one row per unit, per window or per test, and further tables such
#' as the lengths of the lines behind the measures or the value of a
#' measure in every surrogate. `get_results()` returns each of these tables
#' by its name, so that no part of a result has to be taken out by hand.
#'
#' The tables are the ones the dedicated verbs return, such as
#' [line_lengths()] and [surrogate_draws()]. `get_results()` is one way to
#' reach all of them and to see which a result has.
#'
#' @section How to ask for it:
#' ```
#' get_results(fit)
#' get_results(fit, what = "lines")
#' names(get_results(fit, what = "all"))
#' ```
#'
#' The first call returns the primary table, the second a table by its
#' name. The third lists the names of the tables the result has.
#'
#' @section Tables of each result:
#' The first table of each result is its primary table.
#'
#' * [rqa()], [cross()], [md()], [joint()]: `"measures"`, one
#'   row per unit with its recurrence measures. `"lines"`, one row per unit,
#'   kind of line and length ([line_lengths()]; accepts `unit` and `type`,
#'   and holds counts, so it takes no `digits`). A continuous [joint()]
#'   result also has `"radii"`, one row per unit and variable
#'   ([joint_radii()]; accepts `unit`).
#' * [windowed()]: `"windows"`, one row per unit and window.
#' * [surrogate()]: `"tests"`, one row per unit and measure. `"draws"`,
#'   one row per unit, measure and surrogate ([surrogate_draws()]; accepts
#'   `unit` and `measure`).
#' * [compared()]: `"comparisons"`, one row per measure and pair of
#'   groups.
#' * [delay()]: `"delays"`, one row per unit. `"curve"`, one row
#'   per unit and lag ([mutual_information()] or [autocorrelation()],
#'   whichever the result was made with; accepts `unit`).
#' * [embedding()]: `"dimensions"`, one row per unit.
#'   `"statistics"`, one row per unit and dimension ([cao_statistics()];
#'   accepts `unit`).
#' * [radius()]: `"radii"`, one row per unit. `"curve"`, one row per
#'   unit and radius at which the recurrence plot changes
#'   ([radius_curve()]; accepts `unit`).
#' * [diagonal_profile()]: `"peaks"`, one row per unit. `"profile"`, one
#'   row per unit and lag ([lags()]; accepts `unit`).
#' * [varied()]: `"settings"`, one row per unit and combination of
#'   settings.
#' * [sync_network()]: `"edges"`, one row per team and ordered pair of
#'   members. `"nodes"`, one row per team and member.
#' * [recurrence_network()]: `"measures"`, one row per unit. `"nodes"`, one
#'   row per unit and position ([recurrence_nodes()]; accepts `unit`).
#'
#' The columns of each table are described on the page of the verb named
#' with it, and those of a primary table on the page of the verb that makes
#' the result.
#'
#' @section With other packages:
#' `get_results()` is a generic: it reads what kind of result `x` is.
#' latents has a `get_results()` of its own. With both packages attached,
#' either function returns the tables of a result of either package.
#'
#' @param x A result of one of the verbs listed under Tables of each result.
#' @param what The name of the table, in full.
#'
#'   * `NULL` (default): the primary table of the result.
#'   * A name listed for the result under Tables of each result.
#'   * `"all"`: every table of the result, each with its default arguments.
#' @param ... Arguments of the table, given by name. Every table but
#'   `"lines"` accepts `digits`, the number of decimals (default 2). The
#'   other arguments a table accepts are named with it under Tables of each
#'   result. An argument the table does not accept is refused. Not used
#'   with `what = "all"`.
#'
#' @return For one table, a data frame of class `dynrqa_table`. The primary
#'   tables, the `"nodes"` of [sync_network()] and the tables of
#'   [mutual_information()], [autocorrelation()], [cao_statistics()],
#'   [lags()] and [recurrence_nodes()] hold their numbers rounded
#'   to `digits` decimals. The `"draws"` of [surrogate()], the
#'   `"curve"` of [radius()] and the `"radii"` of [joint()] keep
#'   their precision and print with `digits` decimals. p-values are never
#'   rounded. The primary table is the one `summary()` returns. Printing
#'   a result or a table starts with the column names. By default, tables
#'   longer than 20 rows show the first 10 and the number of rows left.
#'   Use `print(get_results(fit), n = Inf)` to show the full primary table.
#'
#'   For `what = "all"`, a named list of these data frames, in the order
#'   of Tables of each result.
#'
#'   A name that the result does not have stops the call with an error of
#'   class `dynrqa_bad_input` that lists the names it has. So do an `x`
#'   that is not a result, an argument given without its name and an
#'   argument the table does not accept.
#'
#' @seealso [rqa()] for the measures of the primary table.
#'   [line_lengths()], [surrogate_draws()], [mutual_information()],
#'   [cao_statistics()], [radius_curve()], [lags()],
#'   [recurrence_nodes()] and [joint_radii()] for the tables they return.
#'
#' @examples
#' fit <- rqa(c("a", "b", "a", "b", "a", "c", "a", "b"))
#' get_results(fit)
#' get_results(fit, what = "lines", type = "diagonal")
#' names(get_results(fit, what = "all"))
#' @export
get_results <- function(x, what = NULL, ...) {
  UseMethod("get_results")
}

# The method of every result of this package.
#' @export
get_results.dynrqa <- function(x, what = NULL, ...) {
  .get_results(x, what, ...)
}
#' @export
get_results.dynrqa_window <- get_results.dynrqa
#' @export
get_results.dynrqa_surrogate <- get_results.dynrqa
#' @export
get_results.dynrqa_comparison <- get_results.dynrqa
#' @export
get_results.dynrqa_delay <- get_results.dynrqa
#' @export
get_results.dynrqa_embedding <- get_results.dynrqa
#' @export
get_results.dynrqa_radius <- get_results.dynrqa
#' @export
get_results.dynrqa_profile <- get_results.dynrqa
#' @export
get_results.dynrqa_sensitivity <- get_results.dynrqa
#' @export
get_results.dynrqa_sync <- get_results.dynrqa
#' @export
get_results.dynrqa_network <- get_results.dynrqa

# Any other object: the result of another package that has its own
# get_results() goes to that one; anything else is refused.
#' @export
get_results.default <- function(x, what = NULL, ...) {
  other <- .other_get_results(x)
  if (!is.null(other)) {
    return(other(x, what = what, ...))
  }
  .check(
    FALSE,
    paste(
      "`x` must be a result of rqa(), cross(), md(), joint(),",
      "windowed(), surrogate(), compared(), delay(),",
      "embedding(), radius(), diagonal_profile(),",
      "varied(), sync_network() or recurrence_network()."
    )
  )
}

# The get_results() of another loaded package that has a method for `x`.
.other_get_results <- function(x) {
  found <- Filter(Negate(is.null), lapply(
    setdiff(loadedNamespaces(), "DynRQA"), \(package) {
      space <- asNamespace(package)
      if (!exists("get_results", envir = space, inherits = FALSE)) {
        return(NULL)
      }
      methods <- lapply(class(x), \(cl) {
        utils::getS3method("get_results", cl, optional = TRUE, envir = space)
      })
      if (all(vapply(methods, is.null, logical(1)))) {
        return(NULL)
      }
      get("get_results", envir = space, inherits = FALSE)
    }
  ))
  if (length(found) > 0L) found[[1L]] else NULL
}

# Packages with a generic get_results() of their own. The methods of this
# package are registered with it, so that either generic takes the results
# of both packages, whichever was attached last.
.get_results_elsewhere <- "latents"

.register_get_results <- function(package) {
  register <- function(...) {
    space <- asNamespace(package)
    if (exists("get_results", envir = space, inherits = FALSE)) {
      lapply(names(.primary_table), \(cl) {
        registerS3method("get_results", cl, get_results.dynrqa, envir = space)
      })
    }
    invisible(NULL)
  }
  if (isNamespaceLoaded(package)) register()
  setHook(packageEvent(package, "onLoad"), register)
}

.onLoad <- function(libname, pkgname) {
  lapply(.get_results_elsewhere, .register_get_results)
  invisible(NULL)
}

.get_results <- function(x, what = NULL, ...) {
  tables <- .result_tables(x)
  .check(
    is.null(what) || (is.character(what) && length(what) == 1L &&
      what %in% c(names(tables), "all")),
    sprintf(
      "`what` must be NULL, \"all\" or a table of this result: %s.",
      paste(sprintf("\"%s\"", names(tables)), collapse = ", ")
    )
  )
  given <- ...names() %||% rep("", ...length())
  if (identical(what, "all")) {
    .check(
      ...length() == 0L,
      "what = \"all\" returns every table with its default arguments."
    )
    return(lapply(tables, \(table) table$get()))
  }
  table <- tables[[what %||% names(tables)[1L]]]
  .check(
    all(given %in% table$accepts),
    sprintf(
      "The table \"%s\" accepts, by name, only: %s.",
      what %||% names(tables)[1L], paste(table$accepts, collapse = ", ")
    )
  )
  table$get(...)
}
