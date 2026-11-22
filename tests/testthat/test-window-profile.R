# n = 8, window = 4, step = 2. Full windows start at seq(1, 8 - 4 - 1, 2) =
# 1, 3; the last, shorter window runs from 3 + 4 = 7 to 8.
#   position  1 2 3 4 5 6 7 8
#   x         a b a b a b a b
#   y         b a b a a a b b
# Lag k pairs x[j] with y[j + k] inside the window.
# Window 1 (1..4): x = a b a b, y = b a b a
#   lag  0: ab ba ab ba -> 0;  lag 1: aa bb aa -> 100;  lag -1: bb aa bb -> 100
# Window 2 (3..6): x = a b a b, y = b a a a
#   lag  0: ab ba aa ba -> 25; lag 1: aa ba aa -> 200 / 3
#   lag -1: bb aa ba -> 200 / 3
# Window 3 (7..8): x = a b, y = b b
#   lag  0: ab bb -> 50;       lag 1: ab -> 0;          lag -1: bb -> 100
x <- c("a", "b", "a", "b", "a", "b", "a", "b")
y <- c("b", "a", "b", "a", "a", "a", "b", "b")

test_that("window_profile() gives the profile of every window", {
  out <- window_profile(x,
    y = y, window = 4, step = 2, max_lag = 1,
    digits = 10
  )
  expect_s3_class(out, "dynrqa_table")
  expect_named(out, c(
    "unit", "x", "y", "window", "start", "end", "lag", "recurrence"
  ))
  expect_equal(out$window, rep(1:3, each = 3))
  expect_equal(out$start, rep(c(1L, 3L, 7L), each = 3))
  expect_equal(out$end, rep(c(4L, 6L, 8L), each = 3))
  expect_equal(out$lag, rep(-1:1, 3))
  expect_equal(out$recurrence, c(
    100, 0, 100,
    200 / 3, 25, 200 / 3,
    100, 50, 0
  ))
})

test_that("lags a window is too short for are not returned", {
  # the last window has 2 points: lags -1, 0, 1 only, whatever max_lag is
  out <- window_profile(x, y = y, window = 4, step = 2, max_lag = 3)
  expect_equal(out$lag, c(-3:3, -3:3, -1:1))
})

test_that("the default step is window %/% 5, at least 1", {
  # window = 4: step 1, full windows start at 1, 2, 3; the last at 3 + 4 = 7
  out <- window_profile(x, y = y, window = 4, max_lag = 0)
  expect_equal(out$start, c(1L, 2L, 3L, 7L))
  expect_equal(out$end, c(4L, 5L, 6L, 8L))
})

test_that("series are normalised once, before the windows are cut", {
  # 0 1 0 1 0 1 10 10 on the unit interval is 0 .1 0 .1 0 .1 1 1. In window
  # 1 (0 .1 0 .1) every distance is at most 0.1 < radius 0.5: 100 at every
  # lag. Normalised inside the window it would be 0 1 0 1: 0 at lag 1.
  v <- c(0, 1, 0, 1, 0, 1, 10, 10)
  scaled <- window_profile(v,
    y = v, radius = 0.5, normalize = "unit",
    window = 4, step = 2, max_lag = 1
  )
  expect_equal(scaled$recurrence, rep(100, 9))
  # without normalisation: |0 - 1| = 1 > 0.5, so lags -1 and 1 of the full
  # windows never recur; the last window (10 10) recurs everywhere
  raw <- window_profile(v,
    y = v, radius = 0.5, window = 4, step = 2,
    max_lag = 1
  )
  expect_equal(raw$recurrence, c(0, 100, 0, 0, 100, 0, 100, 100, 100))
})

test_that("a window is embedded after it is cut", {
  # embed = 3, delay = 1: a full window of 4 points has 2 embedded points
  # (lags -1..1); the last window (2 points) cannot be embedded: left out
  v <- c(0, 1, 0, 1, 0, 1, 10, 10)
  out <- window_profile(v,
    y = v, radius = 0.5, embed = 3, window = 4,
    step = 2, max_lag = 5
  )
  expect_equal(out$window, rep(1:2, each = 3))
  # embedded points of window 1: (0 1 0) and (1 0 1), at distance sqrt(3)
  expect_equal(out$recurrence, c(0, 100, 0, 0, 100, 0))
})

test_that("exchanging the sequences mirrors the lags", {
  forward <- window_profile(x,
    y = y, window = 4, step = 2, max_lag = 1,
    digits = 10
  )
  back <- window_profile(y,
    y = x, window = 4, step = 2, max_lag = 1,
    digits = 10
  )
  mirrored <- merge(forward, transform(back, lag = -lag),
    by = c("window", "lag"), suffixes = c("_forward", "_back")
  )
  expect_equal(nrow(mirrored), 9L)
  expect_equal(mirrored$recurrence_forward, mirrored$recurrence_back)
  expect_true(all(forward$recurrence >= 0 & forward$recurrence <= 100))
})

test_that("window_profile() takes long data with actors and teams", {
  long <- data.frame(
    who = rep(c("p", "q"), each = 8), act = c(x, y),
    step = rep(1:8, 2), team = "t"
  )
  out <- window_profile(long,
    actor = "who", action = "act", order = "step",
    team = "team", window = 4, step = 2, max_lag = 1, digits = 10
  )
  direct <- window_profile(x,
    y = y, window = 4, step = 2, max_lag = 1,
    digits = 10
  )
  expect_equal(out$recurrence, direct$recurrence)
  expect_true(all(c("unit", "team", "x", "y") %in% names(out)))
})

test_that("pairs shorter than window + 2 are reported by class", {
  expect_error(window_profile(x, y = y, window = 7),
    class = "dynrqa_window_too_long"
  )
  long <- data.frame(
    who = rep(c("p", "q", "r"), c(8, 8, 4)),
    act = c(x, y, "a", "b", "a", "b"), team = "t"
  )
  expect_warning(
    out <- window_profile(long,
      actor = "who", action = "act", team = "team",
      window = 4, step = 2, max_lag = 1
    ),
    class = "dynrqa_window_too_long"
  )
  expect_equal(unique(out$unit), "t | p ~ q")
})

test_that("window_profile() rejects bad arguments by class", {
  expect_error(window_profile(x, y = y), class = "dynrqa_bad_input")
  expect_error(window_profile(x, y = y, window = 1),
    class = "dynrqa_bad_input"
  )
  expect_error(window_profile(x, y = y, window = 4, step = 0),
    class = "dynrqa_bad_input"
  )
  expect_error(window_profile(x, y = y, window = 4, max_lag = -1),
    class = "dynrqa_bad_input"
  )
  expect_error(window_profile(c(1, 2, 3, 4, 5, 6, 7, 8),
    y = c(2, 1, 4, 3, 6, 5, 8, 7), window = 4
  ), class = "dynrqa_missing_radius")
})
