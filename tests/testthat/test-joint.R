keys <- c("RR", "DET", "LAM", "L", "TT")

test_that("a joint recurrence is the AND of the variables' recurrences", {
  x <- c(0, 0.1, 1, 1.05, 0, 2)
  y <- c(5, 5.2, 5.1, 9, 9.1, 5)
  rx <- abs(outer(x, x, "-")) <= 0.2
  ry <- abs(outer(y, y, "-")) <= 0.3
  jr <- summary(joint_rqa(x, y = y, radius = c(0.2, 0.3)), digits = 15)
  expect_equal(jr$RR, 100 * sum(rx & ry) / 36)
})

test_that("categorical joint RQA equals multidimensional RQA", {
  m <- cbind(
    p = c("a", "a", "b", "a", "b", "b", "a"),
    q = c("x", "y", "x", "x", "y", "y", "x")
  )
  expect_equal(
    unlist(summary(joint_rqa(m), digits = 15)[keys]),
    unlist(summary(md_rqa(m), digits = 15)[keys])
  )
})

test_that("maximum-norm MdRQA is joint RQA with equal radii", {
  set.seed(2)
  v <- cbind(rnorm(60), rnorm(60))
  expect_equal(
    unlist(summary(joint_rqa(v, radius = 0.6, metric = "maximum"),
                   digits = 15)[keys]),
    unlist(summary(md_rqa(v, radius = 0.6, metric = "maximum"),
                   digits = 15)[keys])
  )
})

test_that("target_rr sets each variable's own recurrence rate", {
  set.seed(3)
  x <- rnorm(50)
  y <- 100 * rnorm(50)
  jr <- joint_rqa(x, y = y, target_rr = 10)
  rx <- summary(rqa(x, target_rr = 10), digits = 15)$radius
  ry <- summary(rqa(y, target_rr = 10), digits = 15)$radius
  expect_equal(jr$pairs[[1]]$px$radii, c(rx, ry))
})

test_that("joint RQA needs equal lengths and several variables", {
  expect_error(joint_rqa(c(1, 2, 3), y = c(1, 2), radius = 0.5),
    class = "dynrqa_unequal_lengths"
  )
  expect_error(joint_rqa(c("a", "b", "a")), class = "dynrqa_not_multivariate")
})
