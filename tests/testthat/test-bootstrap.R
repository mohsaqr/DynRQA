# Plot of a b c a b d c with the main diagonal blanked (theiler = 1).
# Recurrent pairs of positions: a 1-4, b 2-5, c 3-7, each in both triangles.
#   diagonal 3 holds (1,4) (2,5): one line of 2; diagonal 4 holds (3,7): one
#   point; the same below the main diagonal.
#   diagonal list {2, 2, 1, 1}; each of the six points is alone in its
#   column: vertical list {1, 1, 1, 1, 1, 1}.
# Observed: DET = 4 of 6 points = 66.67, L = 2, LAM = 0, TT undefined.
# A resample draws 4 diagonal lines, each a line of 2 with probability 1/2;
# with a lines of 2, DET = 2a / (2a + 4 - a):
#   a = 0: 0 (1/16)   a = 1: 40 (4/16)   a = 2: 66.67 (6/16)
#   a = 3: 600/7 (4/16)   a = 4: 100 (1/16)
# cumulative: 0 .0625, 40 .3125, 66.67 .6875, 600/7 .9375, 100 1
#   2.5% and 97.5% quantiles: 0 and 100; 25% and 75%: 40 and 600/7.
# L is 2 whenever a >= 1 and undefined when a = 0 (probability 1/16).
series <- c("a", "b", "c", "a", "b", "d", "c")
fit <- rqa(series, theiler = 1)

test_that("the fit holds the line lists that are resampled", {
  lines <- line_lengths(fit)
  expect_equal(lines$type, c("diagonal", "diagonal", "vertical"))
  expect_equal(lines$length, c(1L, 2L, 1L))
  expect_equal(lines$count, c(2L, 2L, 6L))
})

test_that("observed values are the fit's and bounds are the hand quantiles", {
  wide <- bootstrap_rqa(fit, iter = 2000, seed = 1, digits = 10)
  expect_s3_class(wide, "dynrqa_table")
  expect_named(
    wide, c("unit", "measure", "observed", "lower", "upper", "resamples")
  )
  expect_equal(wide$measure, c("DET", "L", "LAM", "TT"))
  expect_equal(wide$observed, c(200 / 3, 2, 0, NA))
  expect_equal(wide$lower, c(0, 2, 0, NA))
  expect_equal(wide$upper, c(100, 2, 0, NA))
  half <- bootstrap_rqa(fit, iter = 2000, ci = 0.5, seed = 1, digits = 10)
  expect_equal(half$lower, c(40, 2, 0, NA))
  expect_equal(half$upper, c(600 / 7, 2, 0, NA))
})

test_that("resamples counts the resamples in which the measure is defined", {
  tab <- bootstrap_rqa(fit, iter = 2000, seed = 1)
  # DET and LAM always; TT never (no vertical line of 2); L in about 15/16
  expect_equal(tab$resamples[c(1L, 3L, 4L)], c(2000L, 2000L, 0L))
  # binomial(2000, 15/16): mean 1875, sd 10.8; 1875 +- 6 sd
  expect_gt(tab$resamples[2L], 1810L)
  expect_lt(tab$resamples[2L], 1940L)
})

test_that("the interval is a point when every resample is identical", {
  # a b c a b c, theiler = 1: diagonals +3 and -3 each hold one line of 3,
  # diagonal list {3, 3}: every resample is {3, 3}, DET = 100, L = 3.
  # Six points in six columns: vertical list of ones, LAM = 0.
  period <- bootstrap_rqa(
    rqa(c("a", "b", "c", "a", "b", "c"), theiler = 1),
    iter = 50, seed = 3
  )
  expect_equal(period$observed, c(100, 3, 0, NA))
  expect_equal(period$lower, c(100, 3, 0, NA))
  expect_equal(period$upper, c(100, 3, 0, NA))
  expect_equal(period$resamples, c(50L, 50L, 50L, 0L))
})

test_that("share, mean and entropy of a line list follow the definitions", {
  # lengths 1 2 3, minimum 2; one column per list
  #   {1, 1, 2, 2}: 4 of 6 points on lines, mean 2, one length: entropy 0
  #   {2, 3}: all points on lines, mean 2.5, two lengths: entropy log(2)
  #   {1, 1, 1}: share 0, no line: mean and entropy undefined
  #   {}: nothing is defined
  counts <- cbind(c(2L, 2L, 0L), c(0L, 1L, 1L), c(3L, 0L, 0L), c(0L, 0L, 0L))
  stats <- .line_stats(c(1L, 2L, 3L), counts, 2L)
  expect_equal(unname(stats[, "share"]), c(200 / 3, 100, 0, NA))
  expect_equal(unname(stats[, "mean"]), c(2, 2.5, NA, NA))
  expect_equal(unname(stats[, "entropy"]), c(0, log(2), NA, NA))
  expect_false(any(is.nan(stats)))
})

test_that("entropies can be bootstrapped and a plot without points is NA", {
  # a a a b, theiler = 1: both lists are {2, 2, 1, 1}; one length reaches
  # the minimum, so ENTR = VENTR = 0 in the plot and in every resample.
  both <- bootstrap_rqa(
    rqa(c("a", "a", "a", "b"), theiler = 1),
    measures = c("ENTR", "VENTR", "LAM", "TT"), iter = 200, seed = 4,
    digits = 10
  )
  expect_equal(both$observed, c(0, 0, 200 / 3, 2))
  expect_equal(both$lower, c(0, 0, 0, 2))
  expect_equal(both$upper, c(0, 0, 100, 2))
  empty <- bootstrap_rqa(rqa(c("a", "b", "c", "d"), theiler = 1), iter = 5)
  expect_true(all(is.na(empty$lower)) && all(is.na(empty$upper)))
  expect_equal(empty$resamples, rep(0L, 4L))
})

test_that("a seed reproduces the table and leaves the random state alone", {
  set.seed(11)
  before <- .Random.seed
  first <- bootstrap_rqa(fit, iter = 100, seed = 5, digits = 10)
  expect_identical(.Random.seed, before)
  expect_identical(first, bootstrap_rqa(fit, iter = 100, seed = 5, digits = 10))
  # without a seed the caller's stream is used and moves on
  bootstrap_rqa(fit, iter = 100)
  expect_false(identical(.Random.seed, before))
})

test_that("a measure's row does not depend on the other measures asked for", {
  sun <- rqa(sunspot.year, target_rr = 5, normalize = "zscore", theiler = 1)
  every <- bootstrap_rqa(
    sun,
    measures = c("DET", "L", "ENTR", "LAM", "TT", "VENTR"), iter = 200,
    seed = 2, digits = 10
  )
  alone <- bootstrap_rqa(sun, measures = "TT", iter = 200, seed = 2,
    digits = 10
  )
  expect_equal(alone$lower, every$lower[every$measure == "TT"])
  expect_equal(alone$upper, every$upper[every$measure == "TT"])
  expect_true(all(every$lower <= every$upper))
  expect_true(all(every$resamples == 200L))
  # shares are percentages
  shares <- every$measure %in% c("DET", "LAM")
  expect_true(all(every$lower[shares] >= 0 & every$upper[shares] <= 100))
  # the lists of the plot give back the measures of the fit
  lines <- line_lengths(sun, type = "diagonal")
  whole <- .line_stats(lines$length, matrix(lines$count), 2L)
  expect_equal(
    unname(whole[1L, ]),
    c(sun$metrics$DET, sun$metrics$L, sun$metrics$ENTR)
  )
})

test_that("there is one row per unit and measure, unit columns first", {
  students <- subset(group_regulation_long, Group <= 2)
  per_student <- rqa(students,
    actor = "Actor", action = "Action", time = "Time", group = "Achiever",
    theiler = 1
  )
  tab <- bootstrap_rqa(per_student, measures = c("DET", "LAM"), iter = 20,
    seed = 1
  )
  n_units <- nrow(summary(per_student))
  expect_equal(nrow(tab), 2L * n_units)
  expect_named(tab, c(
    "unit", "actor", "group", "measure", "observed", "lower", "upper",
    "resamples"
  ))
  expect_equal(tab$measure, rep(c("DET", "LAM"), n_units))
  expect_equal(
    tab$observed[tab$measure == "DET"],
    round(summary(per_student, digits = 10)$DET, 2)
  )
})

test_that("a kept line of identity is used as it is, with a warning", {
  # a b c d, theiler = 0: the only line is the main diagonal, list {4};
  # every resample is {4}: DET = 100, L = 4. Four columns of one point.
  expect_warning(
    loi <- bootstrap_rqa(rqa(c("a", "b", "c", "d")), iter = 20, seed = 1),
    class = "dynrqa_line_of_identity"
  )
  expect_equal(loi$lower, c(100, 4, 0, NA))
  expect_equal(loi$upper, c(100, 4, 0, NA))
  # a cross plot has no line of identity
  cross <- cross_rqa(c("a", "b", "a", "b", "c"), c("a", "b", "a", "c", "b"))
  expect_no_warning(bootstrap_rqa(cross, iter = 20, seed = 1))
})

test_that("bad input raises classed errors", {
  expect_error(bootstrap_rqa(series), class = "dynrqa_bad_input")
  expect_error(
    bootstrap_rqa(fit, measures = "RR"), class = "dynrqa_bad_measure"
  )
  expect_error(
    bootstrap_rqa(fit, measures = c("DET", "maxL")),
    class = "dynrqa_bad_measure"
  )
  expect_error(
    bootstrap_rqa(fit, measures = character(0)), class = "dynrqa_bad_measure"
  )
  expect_error(bootstrap_rqa(fit, iter = 0), class = "dynrqa_bad_input")
  expect_error(bootstrap_rqa(fit, iter = 2.5), class = "dynrqa_bad_input")
  expect_error(bootstrap_rqa(fit, ci = 1), class = "dynrqa_bad_input")
  expect_error(bootstrap_rqa(fit, digits = -1), class = "dynrqa_bad_input")
})
