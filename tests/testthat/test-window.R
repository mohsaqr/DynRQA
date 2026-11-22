
test_that("a constant window under rescaling gives NA measures and a warning", {
  # the first window (1 1 1 1) has only zero distances, so its mean distance
  # cannot rescale anything; the second (0 2 0 2) is analysed
  fit <- rqa(c(1, 1, 1, 1, 0, 2, 0, 2), radius = 0.5, rescale = "mean")
  expect_warning(
    windows <- window_rqa(fit, window = 4, step = 4),
    class = "dynrqa_constant_series"
  )
  tab <- summary(windows, digits = 10)
  expect_true(is.na(tab$RR[1]))
  # 0 2 0 2: the two zeros recur and the two twos recur, 8 of 16 cells
  expect_equal(tab$RR[2], 50)
})
