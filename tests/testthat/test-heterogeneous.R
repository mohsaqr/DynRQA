# heterogeneous_recurrence(): hand-computed values on tiny sequences.
#
# With two states the addresses lie on a line: state 1 moves by
# (cos(pi), sin(pi)) = (-1, 0), state 2 by (cos(2 pi), sin(2 pi)) = (1, 0),
# and the contraction is a = 0.9999 * sin(pi / 2) / (1 + sin(pi / 2))
# = 0.49995. So c[i] = a * c[i - 1] - 1 after state 1 and + 1 after state 2.
a <- 0.49995

hetero <- function(s, ...) {
  heterogeneous_recurrence(rqa(s, type = "categorical"), ..., digits = 12)
}

test_that("two occurrences give one distance: a b a", {
  # codes 1 2 1: c1 = -1, c2 = 1 - a, c3 = a (1 - a) - 1 = -1 + a - a^2.
  # State a sits at positions 1 and 3: |c1 - c3| = a - a^2, and divided by
  # a^order = a the distance is 1 - a = 0.50005.
  # HRR: a 100 * (2 / 3)^2 = 44.44..., b 100 * (1 / 3)^2 = 11.11...
  out <- hetero(c("a", "b", "a"))
  expect_identical(out$state, c("a", "b"))
  expect_identical(out$occurrences, c(2L, 1L))
  expect_equal(out$HRR, c(400 / 9, 100 / 9), tolerance = 1e-10)
  expect_equal(out$mean, c(1 - a, NA), tolerance = 1e-10)
  expect_equal(out$median, c(1 - a, NA), tolerance = 1e-10)
  expect_equal(out$variance, c(0, NA))
  expect_equal(out$iqr, c(0, NA))
  # one distance has no spread: the shape measures are undefined
  expect_true(all(is.na(out$skewness)))
  expect_true(all(is.na(out$kurtosis)))
  expect_true(all(is.na(out$entropy)))
  expect_true(all(is.na(out$gini)))
  # a is the only state with a pair, so it is its own pooled reference
  expect_equal(out$divergence, c(0, NA))
})

test_that("three occurrences: a b a a", {
  # codes 1 2 1 1: c1 = -1, c2 = 1 - a, c3 = -1 + a - a^2,
  # c4 = a c3 - 1 = -1 - a + a^2 - a^3. State a at positions 1, 3, 4:
  #   |c1 - c3| / a = 1 - a          = 0.50005
  #   |c1 - c4| / a = 1 - a + a^2    = 0.7500000025
  #   |c3 - c4| / a = 2 - 2 a + a^2  = 1.2500500025
  d <- c(1 - a, 1 - a + a^2, 2 - 2 * a + a^2)
  m <- sum(d) / 3
  v <- sum((d - m)^2) / 3
  out <- hetero(c("a", "b", "a", "a"), bins = 2L)
  expect_identical(out$occurrences, c(3L, 1L))
  expect_equal(out$HRR, c(56.25, 6.25))
  expect_equal(out$mean, c(m, NA), tolerance = 1e-10)
  expect_equal(out$variance, c(v, NA), tolerance = 1e-10)
  expect_equal(out$skewness, c(sum((d - m)^3) / 3 / v^1.5, NA),
    tolerance = 1e-10
  )
  # three values always have kurtosis 1.5
  expect_equal(out$kurtosis, c(1.5, NA), tolerance = 1e-10)
  # two bins over [0.50005, 1.25005], width 0.375: the two smaller distances
  # fall in the first bin, the largest in the second: shares 2/3 and 1/3.
  expect_equal(out$entropy, c(log2(3) - 2 / 3, NA), tolerance = 1e-10)
  expect_equal(out$gini, c(4 / 9, NA), tolerance = 1e-10)
  # quartiles of three values by linear interpolation: the median is the
  # middle one, the quartiles lie halfway to it.
  expect_equal(out$median, c(1 - a + a^2, NA), tolerance = 1e-10)
  expect_equal(out$iqr, c((1 - a + a^2) / 2, NA), tolerance = 1e-10)
  expect_equal(out$divergence, c(0, NA))
})

test_that("state sequences of length 2: a b a b a b", {
  # codes 1 2 1 2 1 2: c1 = -1, c2 = 1 - a, c3 = -1 + a - a^2,
  # c4 = 1 - a + a^2 - a^3, c5 = -1 + a - a^2 + a^3 - a^4,
  # c6 = 1 - a + a^2 - a^3 + a^4 - a^5. Distances are divided by a^2.
  # "a > b" ends at positions 2, 4, 6:
  #   |c2 - c4| / a^2 = 1 - a,  |c4 - c6| / a^2 = a^2 (1 - a),
  #   |c2 - c6| / a^2 = (1 - a) (1 + a^2)
  # "b > a" ends at positions 3, 5: |c3 - c5| / a^2 = a (1 - a).
  out <- hetero(c("a", "b", "a", "b", "a", "b"), order = 2L)
  expect_identical(out$state, c("a > b", "b > a"))
  expect_identical(out$occurrences, c(3L, 2L))
  expect_equal(out$HRR, c(25, 100 / 9), tolerance = 1e-10)
  d <- (1 - a) * c(1, a^2, 1 + a^2)
  expect_equal(out$mean, c(sum(d) / 3, a * (1 - a)), tolerance = 1e-10)
  expect_equal(out$median, c(1 - a, a * (1 - a)), tolerance = 1e-10)
  expect_equal(out$variance, c(sum((d - sum(d) / 3)^2) / 3, 0),
    tolerance = 1e-10
  )
})

test_that("rotating or reversing the state order changes nothing", {
  s <- c("a", "b", "c", "a", "c", "b", "b", "a", "d", "c", "a", "b", "d", "a")
  fit <- rqa(s, type = "categorical")
  base <- heterogeneous_recurrence(fit, digits = 12)
  by_state <- function(tab) {
    tab <- tab[order(tab$state), setdiff(names(tab), "unit")]
    rownames(tab) <- NULL
    as.data.frame(unclass(tab))
  }
  rotated <- heterogeneous_recurrence(fit,
    states = c("c", "d", "a", "b"), digits = 12
  )
  reversed <- heterogeneous_recurrence(fit,
    states = c("d", "c", "b", "a"), digits = 12
  )
  expect_identical(base$state, c("a", "b", "c", "d"))
  expect_identical(rotated$state, c("c", "d", "a", "b"))
  expect_equal(by_state(rotated), by_state(base), tolerance = 1e-9)
  expect_equal(by_state(reversed), by_state(base), tolerance = 1e-9)
  # another order is another geometry: the distances change
  swapped <- heterogeneous_recurrence(fit,
    states = c("a", "c", "b", "d"), digits = 12
  )
  expect_false(isTRUE(all.equal(by_state(swapped)$mean, by_state(base)$mean)))
})

test_that("renaming the states changes only the labels", {
  s <- c("a", "b", "c", "a", "c", "b", "b", "a", "c", "a")
  base <- hetero(s)
  renamed <- hetero(c(a = "x", b = "k", c = "m")[s])
  expect_identical(renamed$state, c("x", "k", "m"))
  expect_equal(renamed$mean, base$mean)
  expect_equal(renamed$entropy, base$entropy)
  expect_equal(renamed$divergence, base$divergence)
})

test_that("the occurrences of all state sequences fill the sequence", {
  s <- c("a", "b", "c", "a", "c", "b", "b", "a", "c", "a")
  n <- length(s)
  one <- hetero(s)
  two <- hetero(s, order = 2L)
  expect_identical(sum(one$occurrences), n)
  expect_identical(sum(two$occurrences), n - 1L)
  expect_equal(one$HRR, 100 * (one$occurrences / n)^2)
  expect_equal(two$HRR, 100 * (two$occurrences / n)^2)
})

test_that("units share one coding", {
  d <- data.frame(
    who = rep(c("u1", "u2"), c(5, 4)),
    act = c("b", "a", "b", "c", "a", "c", "c", "a", "c")
  )
  out <- heterogeneous_recurrence(rqa(d, actor = "who", action = "act"))
  # coded b, a, c (first appearance across the units); u2 has no b
  expect_identical(out$state, c("b", "a", "c", "a", "c"))
  expect_identical(out$unit, rep(c("u1", "u2"), c(3, 2)))
  expect_identical(out$occurrences, c(2L, 2L, 1L, 1L, 3L))
})

test_that("undefined cases are NA or absent", {
  # a single state: sin(pi / 1) = 0, no contraction, no distances
  one <- hetero(c("a", "a", "a"))
  expect_equal(one$HRR, 100)
  expect_true(is.na(one$mean))
  # shorter than the order: no state sequence, no row
  expect_identical(nrow(hetero(c("a", "b"), order = 3L)), 0L)
  # a missing value: occurrences are counted, addresses are undefined
  expect_warning(
    gap <- hetero(c("a", "b", NA, "a", "b", "a")),
    class = "dynrqa_missing_address"
  )
  expect_identical(gap$occurrences, c(3L, 2L))
  expect_true(all(is.na(gap$mean)))
})

test_that("bad input is refused by class", {
  fit <- rqa(c("a", "b", "a"), type = "categorical")
  expect_error(heterogeneous_recurrence(1), class = "dynrqa_bad_input")
  expect_error(
    heterogeneous_recurrence(rqa(c(1, 2, 4, 2, 1), radius = 1)),
    class = "dynrqa_bad_input"
  )
  expect_error(
    heterogeneous_recurrence(
      cross_rqa(c("a", "b", "a"), c("b", "b", "a"), type = "categorical")
    ),
    class = "dynrqa_bad_input"
  )
  expect_error(
    heterogeneous_recurrence(fit, order = 0),
    class = "dynrqa_bad_input"
  )
  expect_error(
    heterogeneous_recurrence(fit, bins = 1.5),
    class = "dynrqa_bad_input"
  )
  expect_error(
    heterogeneous_recurrence(fit, states = "a"),
    class = "dynrqa_bad_input"
  )
  expect_error(
    heterogeneous_recurrence(fit, states = c("a", "b", "a")),
    class = "dynrqa_bad_input"
  )
})
