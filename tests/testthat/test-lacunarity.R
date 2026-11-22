# recurrence_lacunarity(): hand-computed values on tiny plots.
# With c the recurrent points per box: lacunarity = 1 + var(c) / mean(c)^2
# (population variance); normalised = 2 - (1 / L + 1 / L of box^2 - c).

lac <- function(s, ...) {
  recurrence_lacunarity(rqa(s, type = "categorical"), ..., digits = 12)
}

test_that("a checkerboard: a b a b", {
  # plot (1 = recurrent)   1 0 1 0
  #                        0 1 0 1
  #                        1 0 1 0
  #                        0 1 0 1
  # box 1: 16 boxes holding 0 or 1, mean 0.5, variance 0.25: L = 2; the
  #        complement is the same pattern: normalised = 2 - (1/2 + 1/2) = 1.
  # box 2: 4 boxes with 2 points each, variance 0: L = 1, normalised 0.
  # box 4: one box: L = 1, normalised 0.
  # box 5: larger than the plot: no box, NA.
  out <- lac(c("a", "b", "a", "b"), box = c(1, 2, 4, 5))
  expect_identical(out$box, c(1L, 2L, 4L, 5L))
  expect_identical(out$boxes, c(16L, 4L, 1L, 0L))
  expect_equal(out$lacunarity, c(2, 1, 1, NA))
  expect_equal(out$normalized, c(1, 0, 0, NA))
})

test_that("uneven boxes: a a b c", {
  # plot   1 1 0 0
  #        1 1 0 0
  #        0 0 1 0
  #        0 0 0 1
  # box 2 counts 4, 0, 0, 2: mean 1.5, variance (2.5^2 + 1.5^2 + 1.5^2 +
  # 0.5^2) / 4 = 2.75: L = 1 + 2.75 / 2.25 = 20 / 9.
  # complement counts 0, 4, 4, 2: mean 2.5, variance 2.75:
  # L' = 1 + 2.75 / 6.25 = 1.44; normalised = 2 - (9 / 20 + 1 / 1.44).
  out <- lac(c("a", "a", "b", "c"), box = 2)
  expect_identical(out$boxes, 4L)
  expect_equal(out$lacunarity, 20 / 9, tolerance = 1e-10)
  expect_equal(out$normalized, 2 - (9 / 20 + 1 / 1.44), tolerance = 1e-10)
  # a fifth point does not fill a box of 2: the same four boxes are covered
  longer <- lac(c("a", "a", "b", "c", "a"), box = 2)
  expect_identical(longer$boxes, 4L)
  expect_equal(longer$lacunarity, out$lacunarity)
  expect_equal(longer$normalized, out$normalized)
})

test_that("the Theiler window of the fit applies", {
  # a a b c with theiler = 1 loses its main diagonal:
  #   0 1 0 0
  #   1 0 0 0
  #   0 0 0 0
  #   0 0 0 0
  # box 2 counts 2, 0, 0, 0: mean 0.5, variance (1.5^2 + 3 * 0.5^2) / 4
  # = 0.75: L = 1 + 0.75 / 0.25 = 4. Complement 2, 4, 4, 4: mean 3.5,
  # variance 0.75: L' = 1 + 0.75 / 12.25 = 52 / 49.
  fit <- rqa(c("a", "a", "b", "c"), type = "categorical", theiler = 1)
  out <- recurrence_lacunarity(fit, box = 2, digits = 12)
  expect_equal(out$lacunarity, 4, tolerance = 1e-10)
  expect_equal(out$normalized, 2 - (1 / 4 + 49 / 52), tolerance = 1e-10)
})

test_that("a cross plot is covered along each side", {
  # x = a b a b (rows), y = a a b b a b (columns):
  #   1 1 0 0 1 0
  #   0 0 1 1 0 1
  #   1 1 0 0 1 0
  #   0 0 1 1 0 1
  # box 2: 2 x 3 boxes, 2 points in each: L = 1, normalised 0.
  # box 3: 1 x 2 boxes over the first 3 rows: counts 5 and 4, mean 4.5,
  # variance 0.25: L = 1 + 0.25 / 20.25 = 82 / 81; the complement counts
  # 4 and 5 give the same: normalised = 2 - 2 * 81 / 82 = 2 / 82.
  fit <- cross_rqa(c("a", "b", "a", "b"), c("a", "a", "b", "b", "a", "b"),
    type = "categorical"
  )
  out <- recurrence_lacunarity(fit, box = c(2, 3), digits = 12)
  expect_identical(out$boxes, c(6L, 2L))
  expect_equal(out$lacunarity, c(1, 82 / 81), tolerance = 1e-10)
  expect_equal(out$normalized, c(0, 2 / 82), tolerance = 1e-10)
  # exchanging the two sequences transposes the plot and the boxes
  swapped <- cross_rqa(c("a", "a", "b", "b", "a", "b"), c("a", "b", "a", "b"),
    type = "categorical"
  )
  expect_equal(
    recurrence_lacunarity(swapped, box = c(2, 3), digits = 12)$lacunarity,
    out$lacunarity
  )
})

test_that("undefined cases are NA", {
  # every cell recurrent: L = 1, but the complement has no point
  full <- lac(c("a", "a"), box = 1)
  expect_equal(full$lacunarity, 1)
  expect_true(is.na(full$normalized))
  # no recurrent cell at all (two different states, diagonal excluded)
  empty <- recurrence_lacunarity(
    rqa(c("a", "b"), type = "categorical", theiler = 1),
    box = 1
  )
  expect_identical(empty$boxes, 4L)
  expect_true(is.na(empty$lacunarity))
  expect_true(is.na(empty$normalized))
})

test_that("relabelling and time reversal leave lacunarity unchanged", {
  s <- c("a", "b", "b", "a", "c", "a", "a", "b", "c", "c", "a", "b")
  base <- lac(s, box = c(1, 2, 3, 4, 6))
  renamed <- lac(c(a = "z", b = "y", c = "x")[s], box = c(1, 2, 3, 4, 6))
  expect_equal(renamed$lacunarity, base$lacunarity)
  expect_equal(renamed$normalized, base$normalized)
  # reversal turns the plot by 180 degrees; every box size here divides 12,
  # so boxes map onto boxes
  reversed <- lac(rev(s), box = c(1, 2, 3, 4, 6))
  expect_equal(reversed$lacunarity, base$lacunarity)
  expect_equal(reversed$normalized, base$normalized)
  # box 1 holds single cells: lacunarity is 1 / recurrence rate
  rr <- mean(outer(s, s, `==`))
  expect_equal(base$lacunarity[1], 1 / rr, tolerance = 1e-10)
  # never below 1; the normalised form lies in [0, 1]
  expect_true(all(base$lacunarity >= 1))
  expect_true(all(base$normalized >= 0 & base$normalized <= 1))
})

test_that("default box sizes are powers of two up to a fifth of the plot", {
  # 100 points: 100 / 5 = 20, so 2, 4, 8, 16
  long <- lac(rep(c("a", "b", "b", "c", "a"), 20))
  expect_identical(long$box, c(2L, 4L, 8L, 16L))
  expect_identical(long$boxes, c(2500L, 625L, 144L, 36L))
  # a short plot keeps box 2
  expect_identical(lac(c("a", "b", "a", "b", "a", "b"))$box, 2L)
  # one row per unit and box size, unit columns first
  d <- data.frame(
    who = rep(c("u1", "u2"), c(40, 12)),
    act = rep(c("a", "b", "b", "c"), 13)
  )
  out <- recurrence_lacunarity(rqa(d, actor = "who", action = "act"))
  expect_identical(names(out), c(
    "unit", "actor", "box", "boxes", "lacunarity", "normalized"
  ))
  expect_identical(out$unit, c("u1", "u1", "u1", "u2"))
  expect_identical(out$box, c(2L, 4L, 8L, 2L))
})

test_that("bad input is refused by class", {
  fit <- rqa(c("a", "b", "a", "b"), type = "categorical")
  expect_error(recurrence_lacunarity(1), class = "dynrqa_bad_input")
  expect_error(recurrence_lacunarity(fit, box = 0), class = "dynrqa_bad_input")
  expect_error(recurrence_lacunarity(fit, box = 1.5), class = "dynrqa_bad_input")
  expect_error(recurrence_lacunarity(fit, box = "2"), class = "dynrqa_bad_input")
  expect_error(
    recurrence_lacunarity(fit, box = c(2, 2)),
    class = "dynrqa_bad_input"
  )
  expect_error(
    recurrence_lacunarity(fit, box = numeric(0)),
    class = "dynrqa_bad_input"
  )
})
