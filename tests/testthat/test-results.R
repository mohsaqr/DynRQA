# A verb returns an object; its tables are data frames, returned by summary()
# and by get_results().

test_that("a result is an object and its tables are data frames", {
  # a b a b: 4 x 4 cells, 8 recurrent (4 on the line of identity and the
  # 4 cells where a meets a or b meets b two steps apart)
  fit <- rqa(c("a", "b", "a", "b"))
  expect_s3_class(fit, "dynrqa")
  expect_false(is.data.frame(fit))
  measures <- summary(fit)
  expect_identical(class(measures), c("dynrqa_table", "data.frame"))
  expect_identical(nrow(measures), 1L)
  expect_equal(measures$RR, 50)
  expect_named(attributes(measures), c("names", "row.names", "digits", "class"),
    ignore.order = TRUE
  )
  # 1 / 3 is rounded to the digits asked for
  thirds <- rqa(c("a", "b", "c", "a", "b", "c"))
  expect_identical(summary(thirds)$RR, 33.33)
  expect_identical(get_results(thirds, digits = 4)$RR, 33.3333)
})

test_that("get_results() returns the primary table and the others by name", {
  fit <- rqa(c("a", "b", "a", "b"))
  expect_identical(get_results(fit), summary(fit))
  expect_identical(get_results(fit, what = "measures"), summary(fit))
  expect_identical(get_results(fit, what = "lines"), line_lengths(fit))
  expect_identical(
    get_results(fit, what = "lines", type = "diagonal"),
    line_lengths(fit, type = "diagonal")
  )
  all_tables <- get_results(fit, what = "all")
  expect_named(all_tables, c("measures", "lines"))
  expect_identical(all_tables$lines, line_lengths(fit))
})

test_that("get_results() reaches the tables of the other results", {
  fit <- rqa(c("a", "b", "a", "b", "a", "c", "a", "b"))
  null <- surrogate(fit, iter = 5, seed = 1)
  expect_identical(get_results(null), summary(null))
  expect_identical(get_results(null, what = "draws"), surrogate_draws(null))
  expect_named(get_results(null, what = "all"), c("tests", "draws"))
  windows <- windowed(fit, window = 4)
  expect_identical(get_results(windows), summary(windows))
})

test_that("get_results() refuses a table the result does not have", {
  fit <- rqa(c("a", "b", "a", "b"))
  expect_error(get_results(fit, what = "draws"), class = "dynrqa_bad_input")
  expect_error(get_results(fit, what = "all", digits = 3),
    class = "dynrqa_bad_input"
  )
  expect_error(get_results(fit, unit = 1), class = "dynrqa_bad_input")
  # a data frame is a table of a result, not a result
  expect_error(get_results(data.frame(a = 1)), class = "dynrqa_bad_input")
  expect_error(get_results(summary(fit)), class = "dynrqa_bad_input")
})

test_that("get_results() takes the arguments of a table by name only", {
  fit <- rqa(list(one = c("a", "b", "a", "b"), two = rep("a", 4)))
  expect_identical(
    get_results(fit, what = "lines", unit = "two"),
    line_lengths(fit, unit = "two")
  )
  expect_error(get_results(fit, "lines", "two"), class = "dynrqa_bad_input")
  expect_error(get_results(fit, "lines", digits = 3),
    class = "dynrqa_bad_input"
  )
  expect_error(get_results(fit, "lines", typo = TRUE),
    class = "dynrqa_bad_input"
  )
  expect_error(get_results(fit, 3), class = "dynrqa_bad_input")
})

test_that("a result and its data frame print the table and nothing else", {
  # a b a b a c a b: NRLINE and maxL are counts, DET is not
  null <- surrogate(rqa(c("a", "b", "a", "b", "a", "c", "a", "b")),
    iter = 5, seed = 1
  )
  old <- options(width = 40)
  on.exit(options(old))
  shown <- utils::capture.output(returned <- print(null))
  expect_identical(returned, null)
  # the column names and 13 measures
  expect_length(shown, 14L)
  expect_match(shown[1L], "^ *unit +measure.*p_adjusted$")
  max_l <- shown[grepl(" maxL ", shown, fixed = TRUE)]
  expect_match(max_l, " maxL +8 ")
  expect_false(grepl("8.00", max_l, fixed = TRUE))
  # the data frame prints the same
  expect_identical(utils::capture.output(print(summary(null))), shown)
})

test_that("an empty `unit` gives a table without rows", {
  null <- surrogate(rqa(c("a", "b", "a", "b", "a", "c", "a", "b")),
    iter = 5, seed = 1
  )
  draws <- surrogate_draws(null, unit = integer(0))
  expect_identical(nrow(draws), 0L)
  expect_named(draws, c("unit", "measure", "draw", "value", "observed"))
  expect_identical(
    utils::capture.output(print(draws)), "unit measure draw value observed"
  )
  curve <- radius_curve(radius(c(0, 1, 3), target = 50),
    unit = integer(0)
  )
  expect_identical(nrow(curve), 0L)
  expect_named(curve, c("unit", "radius", "recurrent", "cells", "rr"))
  joined <- joint(cbind(a = c(0, 1, 3, 2), b = c(1, 0, 2, 3)), radius = 1)
  radii <- joint_radii(joined, unit = integer(0))
  expect_identical(nrow(radii), 0L)
  expect_named(radii, c("unit", "variable", "radius", "scale"))
})

test_that("get_results() reads the kind of result and refuses anything else", {
  fit <- rqa(c("a", "b", "a", "b"))
  # one method for each kind of result
  expect_identical(get_results(windowed(fit, window = 3)),
    summary(windowed(fit, window = 3))
  )
  expect_error(get_results(1:3), class = "dynrqa_bad_input")
  expect_error(get_results(list(a = 1)), class = "dynrqa_bad_input")
})
