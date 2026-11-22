# Percent recurrence on diagonal k of the plot of a b a b a a (n = 6; diagonal
# k pairs position j with position j + k and has 6 - k cells):
#   k = 1: ab ba ab ba aa -> 1 of 5 = 20
#   k = 2: aa bb aa ba    -> 3 of 4 = 75
#   k = 3: ab ba aa       -> 1 of 3 = 100 / 3
#   k = 4: aa ba          -> 1 of 2 = 50
#   k = 5: aa             -> 1 of 1 = 100
series <- c("a", "b", "a", "b", "a", "a")

test_that("TREND is 1000 x the least-squares slope of diagonal recurrence", {
  # border = 0: k = 1..5, centred k = -2 -1 0 1 2, sum of squares 10
  # slope = (-2 * 20 - 75 + 50 + 2 * 100) / 10 = 13.5
  all_diagonals <- recurrence_trend(rqa(series), border = 0, digits = 10)
  expect_equal(all_diagonals$diagonals, 5L)
  expect_equal(all_diagonals$TREND, 13500)
  # border = 2: k = 1..3, slope = (100 / 3 - 20) / 2 = 20 / 3
  inner <- recurrence_trend(rqa(series), border = 2, digits = 10)
  expect_equal(inner$diagonals, 3L)
  expect_equal(inner$TREND, 20000 / 3)
})

test_that("the default border is round(0.1 * n)", {
  # n = 6: border = round(0.6) = 1, k = 1..4, centred k = -1.5 -0.5 0.5 1.5,
  # sum of squares 5
  # slope = (-1.5 * 20 - 0.5 * 75 + 0.5 * 100 / 3 + 1.5 * 50) / 5 = 29 / 6
  default <- recurrence_trend(rqa(series), digits = 10)
  expect_equal(default$diagonals, 4L)
  expect_equal(default$TREND, 29000 / 6)
  expect_equal(default, recurrence_trend(rqa(series), border = 1, digits = 10))
})

test_that("a Theiler window moves the first diagonal to k = theiler", {
  # theiler = 2, border = 0: k = 2..5 with 75, 100 / 3, 50, 100
  # slope = (-1.5 * 75 - 0.5 * 100 / 3 + 0.5 * 50 + 1.5 * 100) / 5 = 55 / 6
  out <- recurrence_trend(rqa(series, theiler = 2), border = 0, digits = 10)
  expect_equal(out$diagonals, 4L)
  expect_equal(out$TREND, 55000 / 6)
})

test_that("a cross plot has one trend on each side of the main diagonal", {
  # x = a b a b, y = a b b b, border = 1: k = 1, 2 on each side.
  # positive lags (x[j] with y[j + k]):
  #   k = 1: ab bb ab -> 100 / 3;  k = 2: ab bb -> 50
  #   slope = 50 - 100 / 3 = 50 / 3
  # negative lags (x[j] with y[j - k]):
  #   k = 1: ba ab bb -> 100 / 3;  k = 2: aa bb -> 100
  #   slope = 100 - 100 / 3 = 200 / 3
  x <- c("a", "b", "a", "b")
  y <- c("a", "b", "b", "b")
  out <- recurrence_trend(cross_rqa(x, y = y), border = 1, digits = 10)
  expect_equal(out$diagonals, 2L)
  expect_equal(out$TREND, 50000 / 3)
  expect_equal(out$diagonals_negative, 2L)
  expect_equal(out$TREND_negative, 200000 / 3)
  # invariant: exchanging the sequences exchanges the two sides
  back <- recurrence_trend(cross_rqa(y, y = x), border = 1, digits = 10)
  expect_equal(back$TREND, out$TREND_negative)
  expect_equal(back$TREND_negative, out$TREND)
})

test_that("an auto plot has one trend and a constant series has none", {
  expect_named(recurrence_trend(rqa(series)), c("unit", "diagonals", "TREND"))
  # every diagonal of a constant series is 100% recurrent: slope 0
  expect_equal(recurrence_trend(rqa(rep("a", 8)))$TREND, 0)
  # invariant: a series crossed with itself gives its own trend on both sides
  own <- recurrence_trend(rqa(series), digits = 10)
  twice <- recurrence_trend(cross_rqa(series, y = series), digits = 10)
  expect_equal(twice$TREND, own$TREND)
  expect_equal(twice$TREND_negative, own$TREND)
})

test_that("fewer than two diagonals give NA", {
  one <- recurrence_trend(rqa(series), border = 4)
  expect_equal(one$diagonals, 1L)
  expect_true(is.na(one$TREND))
  none <- recurrence_trend(rqa(series), border = 9)
  expect_equal(none$diagonals, 0L)
  expect_true(is.na(none$TREND))
})

test_that("recurrence_trend() returns one tidy row per unit", {
  seqs <- data.frame(
    id = rep(c("p", "q"), each = 6),
    act = c(series, rev(series))
  )
  out <- recurrence_trend(rqa(seqs, actor = "id", action = "act"))
  expect_s3_class(out, "dynrqa_table")
  expect_equal(nrow(out), 2L)
  expect_true(all(c("unit", "diagonals", "TREND") %in% names(out)))
})

test_that("recurrence_trend() rejects bad input by class", {
  expect_error(recurrence_trend(1:10), class = "dynrqa_bad_input")
  expect_error(recurrence_trend(rqa(series), border = -1),
    class = "dynrqa_bad_input"
  )
  expect_error(recurrence_trend(rqa(series), border = 1.5),
    class = "dynrqa_bad_input"
  )
  expect_error(recurrence_trend(rqa(series), border = c(1, 2)),
    class = "dynrqa_bad_input"
  )
})
