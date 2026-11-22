test_that("false_neighbors matches a hand-computed case", {
  # 0 1 3 6 at dimension 1, delay 1: points 0, 1, 3 with next values 1, 3, 6.
  # Nearest neighbours: 0-1 (distance 1), 1-0 (1), 3-1 (2).
  # Added coordinate separates them by 2, 2, 3.
  # Test 1 (rtol 1.75): 2/1, 2/1, 3/2 -> false, false, true neighbour.
  # Test 2 (atol 1): sqrt(5), sqrt(5), sqrt(13) over sd = sqrt(5.25).
  tab <- false_neighbors(c(0, 1, 3, 6),
    dim_max = 1, rtol = 1.75, atol = 1, digits = 10
  )
  expect_identical(tab$neighbors, 3L)
  expect_equal(tab$distance, 100 * 2 / 3)
  expect_equal(tab$size, 100 * 1 / 3)
  expect_equal(tab$fnn, 100)
})

test_that("false_neighbors does not depend on the scale of the series", {
  x <- c(2, 5, 3, 8, 6, 9, 4, 7, 1, 10, 12, 11, 15, 13, 14, 16)
  expect_equal(
    false_neighbors(x, dim_max = 3, digits = 10)$fnn,
    false_neighbors(1000 * x + 7, dim_max = 3, digits = 10)$fnn
  )
})

test_that("false_neighbors refuses categorical and too-short input", {
  expect_error(false_neighbors(c("a", "b", "a")), class = "dynrqa_bad_input")
  expect_error(
    false_neighbors(c(1, 2, 3), dim_max = 5),
    class = "dynrqa_too_short"
  )
})
