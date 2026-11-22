# The series of Bandt & Pompe (2002, p. 2): x = (4, 7, 9, 10, 6, 11, 3).
bp <- c(4, 7, 9, 10, 6, 11, 3)

test_that("order patterns are the ranks of each delay vector", {
  # embed 3, delay 1: five delay vectors
  #   (4, 7, 9)   rising                      -> "123"
  #   (7, 9, 10)  rising                      -> "123"
  #   (9, 10, 6)  middle, high, low           -> "231"
  #   (10, 6, 11) middle, low, high           -> "213"
  #   (6, 11, 3)  middle, high, low           -> "231"
  expect_identical(
    order_patterns(bp, embed = 3),
    c("123", "123", "231", "213", "231")
  )
  # embed 2: four of the six neighbouring pairs rise, two fall (Bandt &
  # Pompe count the same 4 and 2)
  expect_identical(
    order_patterns(bp, embed = 2),
    c("12", "12", "12", "21", "12", "21")
  )
  # embed 2, delay 2: (4, 9) (7, 10) (9, 6) (10, 11) (6, 3)
  expect_identical(
    order_patterns(bp, embed = 2, delay = 2),
    c("12", "12", "21", "12", "21")
  )
  # a ts is read as its values
  expect_identical(
    order_patterns(stats::ts(bp), embed = 3),
    order_patterns(bp, embed = 3)
  )
})

test_that("ties follow the documented rule", {
  tied <- c(1, 3, 2, 2, 5, 4)
  # delay vectors (1, 3, 2) (3, 2, 2) (2, 2, 5) (2, 5, 4)
  # "first": of two equal values the earlier ranks lower:
  #   (3, 2, 2) -> 3 is largest, the first 2 is rank 1, the second rank 2
  #   (2, 2, 5) -> ranks 1, 2, 3
  expect_identical(
    order_patterns(tied, embed = 3),
    c("132", "312", "123", "132")
  )
  # "equal": equal values share a rank, the next distinct value follows:
  #   (3, 2, 2) -> "211", (2, 2, 5) -> "112"
  expect_identical(
    order_patterns(tied, embed = 3, ties = "equal"),
    c("132", "211", "112", "132")
  )
  # a constant vector: "123" by time order, "111" with shared ranks
  expect_identical(order_patterns(c(5, 5, 5), embed = 3), "123")
  expect_identical(order_patterns(c(5, 5, 5), embed = 3, ties = "equal"), "111")
  # no ties: the two rules agree
  expect_identical(
    order_patterns(bp, embed = 3, ties = "equal"),
    order_patterns(bp, embed = 3)
  )
})

test_that("a missing value makes its delay vectors NA", {
  # embed 2, delay 2: (1, NA) (3, 2) (NA, 5) (2, 4) (5, 0)
  expect_identical(
    order_patterns(c(1, 3, NA, 2, 5, 4, 0), embed = 2, delay = 2),
    c(NA, "21", NA, "12", "21")
  )
})

test_that("patterns are invariant to increasing transformations", {
  x <- c(0.3, -1.2, 2.5, 0.9, -0.4, 1.7, 3.1, -2.2, 0.1, 1.1)
  base <- order_patterns(x, embed = 3, delay = 2)
  expect_length(base, length(x) - (3 - 1) * 2)
  expect_identical(order_patterns(exp(x), embed = 3, delay = 2), base)
  expect_identical(order_patterns(3 * x + 100, embed = 3, delay = 2), base)
  expect_identical(order_patterns(x^3, embed = 3, delay = 2), base)
  # reversing the order of the values reverses every rank: 1 <-> 3
  expect_identical(
    order_patterns(-x, embed = 3, delay = 2),
    chartr("123", "321", base)
  )
})

test_that("the patterns go straight into rqa()", {
  # patterns 123 123 231 213 231: the five points of the main diagonal,
  # the pair (1, 2) twice and the pair (3, 5) twice: 9 of 25 cells
  fit <- rqa(order_patterns(bp, embed = 3), type = "categorical")
  expect_equal(summary(fit, digits = 10)$RR, 100 * 9 / 25)
})

test_that("several sequences give one row per sequence and delay vector", {
  tab <- order_patterns(list(one = bp, two = rev(bp)), embed = 3)
  expect_s3_class(tab, "dynrqa_table")
  expect_named(tab, c("unit", "position", "pattern"))
  expect_identical(tab$unit, rep(c("one", "two"), each = 5L))
  expect_identical(tab$position, rep(seq_len(5L), 2L))
  # rev(bp) = (3, 11, 6, 10, 9, 7, 4):
  #   (3, 11, 6) "132", (11, 6, 10) "312", (6, 10, 9) "132",
  #   (10, 9, 7) "321", (9, 7, 4) "321"
  expect_identical(
    tab$pattern,
    c("123", "123", "231", "213", "231", "132", "312", "132", "321", "321")
  )
  fit <- rqa(tab, actor = "unit", action = "pattern")
  expect_identical(summary(fit)$unit, c("one", "two"))
  expect_identical(summary(fit)$n, c(5L, 5L))

  long <- data.frame(
    who = rep(c("p", "q"), each = 7L), step = rep(seq_len(7L), 2L),
    score = c(bp, rev(bp))
  )
  from_long <- order_patterns(long,
    actor = "who", value = "score", order = "step", embed = 3
  )
  expect_named(from_long, c("unit", "actor", "position", "pattern"))
  expect_identical(from_long$pattern, tab$pattern)
  expect_identical(from_long$actor, rep(c("p", "q"), each = 5L))
})

test_that("bad input raises classed errors", {
  expect_error(order_patterns(c("a", "b", "c")), class = "dynrqa_bad_input")
  expect_error(order_patterns(bp, embed = 1), class = "dynrqa_bad_input")
  expect_error(order_patterns(bp, embed = 10), class = "dynrqa_bad_input")
  expect_error(order_patterns(bp, delay = 0), class = "dynrqa_bad_input")
  expect_error(order_patterns(bp, ties = "random"))
  expect_error(order_patterns(c(1, 2), embed = 3), class = "dynrqa_too_short")
  expect_error(
    order_patterns(data.frame(a = bp, b = bp), value = c("a", "b")),
    class = "dynrqa_not_univariate"
  )
})
