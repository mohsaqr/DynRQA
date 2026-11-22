#' DynRQA: Recurrence Quantification Analysis of Sequences, Dyads and Teams
#'
#' Recurrence quantification analysis (RQA) for categorical and continuous
#' sequences. [rqa()] analyses each sequence against itself, [cross_rqa()]
#' analyses pairs, [md_rqa()] analyses several variables or team members at
#' once, [diagonal_profile()] measures lead and lag within pairs and
#' [sync_network()] builds directed team synchrony networks with surrogate
#' tests. Every table comes from `summary()` or a verb named after what it
#' returns.
#'
#' @keywords internal
"_PACKAGE"

# ---- Okabe-Ito palette (values of Nestimate's R/plot-utils.R) --------------
.okabe_ito <- c(
  "#E69F00", "#56B4E9", "#009E73", "#F0E442",
  "#0072B2", "#D55E00", "#CC79A7", "#999999", "#000000"
)

# ---- classed conditions ----------------------------------------------------
.abort <- function(msg, class = "dynrqa_bad_input") {
  stop(errorCondition(msg, class = c(class, "dynrqa_error"), call = NULL))
}

.warn <- function(msg, class) {
  warning(warningCondition(msg,
    class = c(class, "dynrqa_warning"),
    call = NULL
  ))
}

# Argument guard: one line per contract, always a classed error.
.check <- function(ok, msg, class = "dynrqa_bad_input") {
  if (!isTRUE(ok)) .abort(msg, class)
  invisible(TRUE)
}

.is_count <- function(x, min = 1) {
  is.numeric(x) && length(x) == 1L && is.finite(x) && x >= min &&
    abs(x - round(x)) < sqrt(.Machine$double.eps)
}

.check_digits <- function(digits) {
  .check(.is_count(digits, min = 0), "`digits` must be a single integer >= 0.")
  as.integer(digits)
}

# ---- local seed ------------------------------------------------------------
# Evaluate `code` under `seed` and restore the caller's RNG state afterwards.
.with_seed <- function(seed, code) {
  if (is.null(seed)) {
    return(code)
  }
  .check(
    .is_count(seed, min = 0) || (is.numeric(seed) && length(seed) == 1L),
    "`seed` must be NULL or a single number."
  )
  genv <- globalenv()
  had_seed <- exists(".Random.seed", envir = genv, inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = genv) else NULL
  on.exit(
    if (had_seed) {
      assign(".Random.seed", old_seed, envir = genv)
    } else if (exists(".Random.seed", envir = genv, inherits = FALSE)) {
      rm(".Random.seed", envir = genv)
    },
    add = TRUE
  )
  set.seed(seed)
  code
}

# ---- tidy tables (Nestimate's .cn_tidy / .cn_fmt / .cn_zap pattern) --------
.is_p_col <- function(nm) grepl("(^|_)p($|_)", nm)

.zap <- function(v) {
  v[!is.na(v) & abs(v) < 1e-10] <- 0
  v
}

# Round every numeric column except p-values, drop row names, mark the table
# so it prints with exact zeros as "0".
.tidy_table <- function(tab, digits = 2L) {
  digits <- .check_digits(digits)
  num <- vapply(tab, is.double, logical(1)) & !.is_p_col(names(tab))
  tab[num] <- lapply(tab[num], \(v) round(.zap(v), digits))
  rownames(tab) <- NULL
  attr(tab, "digits") <- digits
  class(tab) <- c("dynrqa_table", "data.frame")
  tab
}

.fmt_num <- function(v, digits = 2L) {
  r <- round(v, digits)
  ifelse(is.na(v), "NA",
    ifelse(abs(r) < 1e-10, "0", sprintf(paste0("%.", digits, "f"), r))
  )
}

.fmt_table <- function(tab, digits = 2L) {
  shown <- as.data.frame(unclass(tab), stringsAsFactors = FALSE)
  attr(shown, "digits") <- NULL
  num <- vapply(shown, is.double, logical(1))
  is_p <- .is_p_col(names(shown))
  shown[num & !is_p] <- lapply(shown[num & !is_p], .fmt_num, digits = digits)
  shown[num & is_p] <- lapply(shown[num & is_p], format)
  shown
}

#' @rdname rqa
#' @export
print.dynrqa_table <- function(x, digits = attr(x, "digits") %||% 2L,
                               n = 10L, ...) {
  digits <- .check_digits(digits)
  .check(
    is.numeric(n) && length(n) == 1L && !is.na(n) && n >= 1,
    "`n` must be a single positive number (Inf prints every row)."
  )
  shown <- utils::head(x, min(n, nrow(x)))
  print(.fmt_table(shown, digits), row.names = FALSE, right = TRUE)
  if (nrow(x) > n) {
    cat(sprintf(
      "# ... %d more rows: print(x, n = Inf) shows them all.\n",
      nrow(x) - nrow(shown)
    ))
  }
  invisible(x)
}

# Short preview used by print methods: first `n` rows plus a pointer.
.print_preview <- function(tab, digits, verb, n = 10L) {
  shown <- utils::head(tab, n)
  print(.fmt_table(shown, digits), row.names = FALSE, right = TRUE)
  if (nrow(tab) > n) {
    cat(sprintf(
      "# ... %d more rows: %s returns them all.\n",
      nrow(tab) - n, verb
    ))
  }
}
