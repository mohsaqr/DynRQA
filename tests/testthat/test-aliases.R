# The full names of the renamed verbs are aliases of the same functions.

test_that("each full name is the function under its short name", {
  expect_identical(cross_rqa, cross)
  expect_identical(md_rqa, md)
  expect_identical(joint_rqa, joint)
  expect_identical(window_rqa, windowed)
  expect_identical(surrogate_rqa, surrogate)
  expect_identical(compare_rqa, compared)
  expect_identical(sensitivity_rqa, varied)
  expect_identical(bootstrap_rqa, bootstrapped)
  expect_identical(estimate_delay, delay)
  expect_identical(estimate_embedding, embedding)
  expect_identical(choose_radius, radius)
  expect_identical(recurrence_lacunarity, lacunarity)
  expect_identical(lag_recurrence, lags)
  expect_identical(state_recurrence, state_measures)
  expect_identical(heterogeneous_recurrence, heterogeneous)
})

test_that("a full name gives the result of the short one", {
  # a b a b: 8 of 16 cells recurrent in each of two windows of 3
  fit <- rqa(c("a", "b", "a", "b"))
  expect_identical(summary(window_rqa(fit, window = 3)),
    summary(windowed(fit, window = 3))
  )
})
