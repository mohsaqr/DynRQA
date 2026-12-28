# Accessor verbs: radius_curve() and surrogate_draws().

# ---- radius_curve() ---------------------------------------------------------

test_that("radius_curve() of c(0, 1, 3) matches the distances by hand", {
  # distances: 0 on the diagonal (3 cells), 1, 2 and 3 off it (2 cells each)
  r <- radius(c(0, 1, 3), target = 50)
  curve <- radius_curve(r)
  expect_s3_class(curve, "dynrqa_table")
  expect_identical(
    names(curve), c("unit", "radius", "recurrent", "cells", "rr")
  )
  expect_identical(curve$unit, rep("1", 4))
  expect_identical(curve$radius, c(0, 1, 2, 3))
  expect_identical(curve$recurrent, c(3L, 5L, 7L, 9L))
  expect_identical(curve$cells, rep(9, 4))
  expect_equal(curve$rr, 100 * c(3, 5, 7, 9) / 9, tolerance = 1e-12)
  expect_identical(.row_names_info(curve), -4L)
})

test_that("the rr at the chosen radius is the RR of rqa() at that radius", {
  r <- radius(c(0, 1, 3), target = 50)
  curve <- radius_curve(r)
  chosen <- r$radii$radius
  expect_identical(chosen, 1)
  fit <- rqa(c(0, 1, 3), radius = chosen)
  expect_equal(curve$rr[curve$radius == chosen], fit$metrics$RR,
    tolerance = 1e-12
  )
  expect_equal(fit$metrics$RR, 500 / 9, tolerance = 1e-12)
})

test_that("a Theiler window and missing values follow the fit's mask", {
  # theiler = 1 drops the diagonal from the recurrent cells, not the cells
  r <- radius(c(0, 1, 3), target = 30, theiler = 1)
  curve <- radius_curve(r)
  expect_identical(curve$radius, c(1, 2, 3))
  expect_identical(curve$recurrent, c(2L, 4L, 6L))
  expect_identical(curve$cells, rep(9, 3))
  fit <- rqa(c(0, 1, 3), radius = r$radii$radius, theiler = 1)
  expect_equal(curve$rr[curve$radius == r$radii$radius], fit$metrics$RR,
    tolerance = 1e-12
  )
  # a missing value never recurs: finite distances 0, 0, 1, 1 of 9 cells
  na_curve <- radius_curve(radius(c(0, NA, 1), target = 20))
  expect_identical(na_curve$radius, c(0, 1))
  expect_identical(na_curve$recurrent, c(2L, 4L))
  expect_identical(na_curve$cells, c(9, 9))
})

test_that("distances within the tie margin share one row", {
  # 1 - 0.9 and 1.1 - 1 differ in the last bits; both are 0.1 on paper
  r <- radius(c(0.9, 1, 1.1), target = 50)
  curve <- radius_curve(r)
  expect_identical(nrow(curve), 3L)
  expect_identical(curve$recurrent, c(3L, 7L, 9L))
  fit <- rqa(c(0.9, 1, 1.1), radius = 0.1)
  expect_equal(curve$rr[2], fit$metrics$RR, tolerance = 1e-12)
})

test_that("radius_curve() is monotone, ends at the finite share, keeps digits", {
  r <- radius(list(a = c(0, 1, 3, 2), b = c(5, 4, 4, 1)), target = 25)
  curve <- radius_curve(r, digits = 4)
  expect_identical(attr(curve, "digits"), 4L)
  expect_identical(unique(curve$unit), c("a", "b"))
  by_unit <- split(curve$rr, curve$unit)
  expect_true(all(vapply(by_unit, \(v) all(diff(v) > 0), logical(1))))
  expect_equal(unname(vapply(by_unit, max, numeric(1))), c(100, 100))
  expect_identical(unique(radius_curve(r, unit = "b")$unit), "b")
  expect_identical(unique(radius_curve(r, unit = 2)$unit), "b")
})

test_that("radius_curve() errors by class", {
  fit <- rqa(c(0, 1, 3), radius = 1)
  expect_error(radius_curve(fit), class = "dynrqa_not_radius")
  r <- radius(c(0, 1, 3), target = 50)
  expect_error(radius_curve(r, unit = "zz"), class = "dynrqa_unknown_unit")
  expect_error(radius_curve(r, digits = -1), class = "dynrqa_bad_input")
})

# ---- surrogate_draws() ------------------------------------------------------

seqs <- list(
  a = c("a", "b", "a", "b", "a", "c"),
  b = c("x", "y", "y", "x", "x", "y")
)

test_that("surrogate_draws() has one row per unit, measure and draw", {
  null <- surrogate(rqa(seqs), iter = 5, seed = 1)
  draws <- surrogate_draws(null)
  expect_s3_class(draws, "dynrqa_table")
  expect_identical(
    names(draws), c("unit", "measure", "draw", "value", "observed")
  )
  expect_identical(nrow(draws), 2L * 13L * 5L)
  expect_identical(draws$draw, rep(seq_len(5), 26))
  expect_identical(unique(draws$unit), c("a", "b"))
  expect_type(draws$draw, "integer")
  expect_identical(attr(surrogate_draws(null, digits = 5), "digits"), 5L)
})

test_that("surrogate_draws() agrees with the summary and keeps NA draws", {
  null <- surrogate(rqa(seqs), iter = 5, seed = 1)
  draws <- surrogate_draws(null, unit = "a", measure = "TT")
  tests <- null$tests[null$tests$unit == "a" & null$tests$measure == "TT", ]
  # NA draws stay in the table; the summary counts the defined ones
  expect_identical(nrow(draws), 5L)
  expect_identical(sum(!is.na(draws$value)), tests$surrogates)
  det <- surrogate_draws(null, unit = "a", measure = "DET")
  det_test <- null$tests[null$tests$unit == "a" &
    null$tests$measure == "DET", ]
  expect_equal(mean(det$value), det_test$surrogate_mean, tolerance = 1e-12)
  expect_equal(unique(det$observed), det_test$observed, tolerance = 1e-12)
})

test_that("surrogate_draws() filters measures and units in the order asked", {
  null <- surrogate(rqa(seqs), iter = 5, seed = 1)
  two <- surrogate_draws(null, unit = c("b", "a"), measure = c("LAM", "DET"))
  expect_identical(nrow(two), 2L * 2L * 5L)
  expect_identical(unique(two$unit), c("b", "a"))
  expect_identical(unique(two$measure), c("LAM", "DET"))
  expect_identical(unique(surrogate_draws(null, unit = 2)$unit), "b")
})

test_that("surrogate_draws() errors by class", {
  fit <- rqa(seqs)
  null <- surrogate(fit, iter = 5, seed = 1)
  expect_error(surrogate_draws(fit), class = "dynrqa_not_surrogate")
  expect_error(surrogate_draws(null, measure = "XX"),
    class = "dynrqa_unknown_measure"
  )
  expect_error(surrogate_draws(null, measure = 1),
    class = "dynrqa_unknown_measure"
  )
  expect_error(surrogate_draws(null, unit = "zz"),
    class = "dynrqa_unknown_unit"
  )
})

test_that("a result and its tables print the table and nothing else", {
  r <- radius(c(0, 1, 3), target = 50)
  # the column names and one unit
  shown <- utils::capture.output(print(r))
  expect_length(shown, 2L)
  expect_match(shown[1L], "^ *unit +target +radius +RR$")
  # distances 0, 1, 2 and 3 between 0, 1 and 3: the column names and 4 radii
  curve <- utils::capture.output(print(radius_curve(r)))
  expect_length(curve, 5L)
  expect_match(curve[1L], "^ *unit +radius")
})
