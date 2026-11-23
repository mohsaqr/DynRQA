# Audit fixes: state-only verbs on joint fits, sensitivity grid validation
# and joint-target Theiler refits, empty or non-finite plot input.

# ---- states ------------------------------------------------------------------

test_that("state-only verbs reject a categorical joint fit by class", {
  m <- data.frame(
    a = c("x", "y", "x", "y", "x"),
    b = c("p", "p", "q", "q", "p")
  )
  j <- joint_rqa(m, type = "categorical")
  expect_error(state_recurrence(j), class = "dynrqa_bad_input")
  expect_error(recurrence_times(j), class = "dynrqa_bad_input")
})

test_that("recurrence_times() matches hand-computed return times", {
  # a at 1, 3, 4: gaps 2, 1. b at 2, 5: gap 3. c once: no return.
  rt <- recurrence_times(rqa(c("a", "b", "a", "a", "b", "c")))
  expect_identical(rt$state, c("a", "b", "c"))
  expect_identical(rt$occurrences, c(3L, 2L, 1L))
  expect_identical(rt$returns, c(2L, 1L, 0L))
  expect_equal(rt$mean, c(1.5, 3, NA))
  expect_equal(rt$median, c(1.5, 3, NA))
  expect_equal(rt$sd, c(round(sqrt(0.5), 2), NA, NA))
  expect_identical(rt$min, c(1L, 3L, NA))
  expect_identical(rt$max, c(2L, 3L, NA))
})

test_that("recurrence_times() keeps a typed schema with no state", {
  stats <- .return_stats(integer(0), 0L)
  expect_identical(nrow(stats), 0L)
  expect_identical(
    vapply(stats, typeof, character(1)),
    c(
      occurrences = "integer", returns = "integer", mean = "double",
      median = "double", sd = "double", min = "integer", max = "integer"
    )
  )
  fit <- rqa(c("a", "b", "a"))
  fit$pairs[[1]]$px$states <- character(0)
  fit$pairs[[1]]$px$id <- integer(0)
  rt <- recurrence_times(fit)
  expect_s3_class(rt, "dynrqa_table")
  expect_identical(nrow(rt), 0L)
  expect_identical(
    names(rt),
    c(
      "unit", "state", "occurrences", "returns", "mean", "median", "sd",
      "min", "max"
    )
  )
  expect_identical(typeof(rt$state), "character")
  expect_identical(typeof(rt$min), "integer")
})

test_that("state shares are NA, not NaN, without a recurrent point", {
  # three distinct states, Theiler 1 removes the line of identity
  sr <- state_recurrence(rqa(c("a", "b", "c"), theiler = 1))
  expect_identical(sr$points, c(0L, 0L, 0L))
  expect_true(all(is.na(sr$share)))
  expect_false(any(is.nan(sr$share)))
  # with recurrence, shares still sum to 100: a a b, 5 recurrent points
  sr2 <- state_recurrence(rqa(c("a", "a", "b")))
  expect_identical(sr2$points, c(4L, 1L))
  expect_equal(sr2$share, c(80, 20))
})

# ---- sensitivity -------------------------------------------------------------

test_that("sensitivity_rqa() validates grid values before coercion", {
  fit <- rqa(c(1, 3, 2, 5, 4, 6, 7), radius = 1)
  expect_error(sensitivity_rqa(fit, embed = 1.9), class = "dynrqa_bad_input")
  expect_error(sensitivity_rqa(fit, embed = c(1, 2.5)),
    class = "dynrqa_bad_input"
  )
  expect_error(sensitivity_rqa(fit, delay = 0), class = "dynrqa_bad_input")
  expect_error(sensitivity_rqa(fit, theiler = -1), class = "dynrqa_bad_input")
  expect_error(sensitivity_rqa(fit, min_diag = c(2, NA)),
    class = "dynrqa_bad_input"
  )
  expect_error(sensitivity_rqa(fit, min_vert = "2"),
    class = "dynrqa_bad_input"
  )
  expect_error(sensitivity_rqa(fit, theiler = numeric(0)),
    class = "dynrqa_bad_input"
  )
  expect_error(sensitivity_rqa(fit, radius = c(0.5, Inf)),
    class = "dynrqa_bad_input"
  )
  target_fit <- rqa(c(1, 3, 2, 5, 4, 6, 7), target_rr = 20)
  expect_error(sensitivity_rqa(target_fit, target_rr = c(10, 0)),
    class = "dynrqa_bad_input"
  )
  # whole numbers stored as doubles are fine
  expect_s3_class(sensitivity_rqa(fit, theiler = c(0, 1)),
    "dynrqa_sensitivity"
  )
})

test_that("a joint target refits its radii when only Theiler changes", {
  m <- matrix(1:12, nrow = 6, ncol = 2)
  base <- joint_rqa(m, target_rr = 10)
  fresh <- joint_rqa(m, target_rr = 10, theiler = 1)
  sens <- sensitivity_rqa(base, theiler = c(0, 1))
  row <- subset(summary(sens, digits = 10), theiler == 1)
  # 10 of the 36 cells off the Theiler window recur: 27.78 %
  expect_equal(fresh$metrics$RR, 1000 / 36, tolerance = 1e-10)
  expect_equal(row$RR, 1000 / 36, tolerance = 1e-10)
  shared <- c("RR", "DET", "LAM", "NRLINE")
  expect_equal(
    unlist(row[shared]),
    unlist(fresh$metrics[shared]),
    tolerance = 1e-10, ignore_attr = TRUE
  )
})

# ---- plots -------------------------------------------------------------------

test_that("an empty line-length plot raises the classed no-data error", {
  skip_on_cran()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_error(plot(rqa("a", theiler = 2), type = "lines"),
    class = "dynrqa_nothing_to_plot"
  )
})

test_that("linear breaks reject infinite values", {
  skip_on_cran()
  expect_error(.step_cuts(c(1, 2, 3), "linear", c(1, Inf), 2L),
    class = "dynrqa_bad_input"
  )
  expect_identical(.step_cuts(c(1, 2, 3), "linear", c(1, 2), 2L)$at, c(1, 2))
})

test_that("null and curve plots screen non-finite values", {
  skip_on_cran()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_error(.plot_null(c(NaN, Inf, -Inf), 1, "m", "x", 0.5, 2L),
    class = "dynrqa_nothing_to_plot"
  )
  # an undefined observed value: the null is still drawn, without a mark
  expect_null(.plot_null(c(1, 2), NA_real_, "m", "x", NA_real_, 2L))
  expect_null(.plot_null(c(1, 2), Inf, "m", "x", NA_real_, 2L))
  expect_null(.plot_null(c(1, 2, Inf), 1.5, "m", "x", 0.5, 2L))
  expect_error(
    .plot_curve_with_mark(1:3, c(NA, Inf, NaN), 2L, "lag", "AMI", "m",
      "delay", 2L
    ),
    class = "dynrqa_nothing_to_plot"
  )
  expect_null(
    .plot_curve_with_mark(1:3, c(0.5, Inf, 0.2), 2L, "lag", "AMI", "m",
      "delay", 2L
    )
  )
})

test_that("state_recurrence keeps a typed table when no state is complete", {
  # embed = 2 on NA, NA, a leaves no complete embedded state
  s <- state_recurrence(rqa(c(NA, NA, "a"), embed = 2))
  expect_equal(nrow(s), 0L)
  expect_type(s$share, "double")
  expect_type(s$DET, "double")
  expect_type(s$TT, "double")
})
