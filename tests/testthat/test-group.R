# Two actors, each with two stretches (g1 then g2) of four positions.
# "a b a b" has 8 recurrent cells of 16 (RR 50); "a a a a" has 16 (RR 100).
split_log <- data.frame(
  id = rep(c("p", "q"), each = 8),
  step = rep(1:8, times = 2),
  state = c("a", "b", "a", "b", "a", "a", "a", "a",
            "a", "a", "a", "a", "a", "b", "a", "b"),
  phase = rep(rep(c("g1", "g2"), each = 4), times = 2),
  cohort = rep(c("x", "y"), each = 8),
  stringsAsFactors = FALSE
)

test_that("group splits each sequence into one unit per group value", {
  fit <- rqa(split_log,
    actor = "id", action = "state", order = "step", group = "phase"
  )
  tab <- summary(fit)
  expect_identical(tab$unit, c("p / g1", "p / g2", "q / g1", "q / g2"))
  expect_identical(tab$group, c("g1", "g2", "g1", "g2"))
  expect_identical(tab$n, rep(4L, 4))
  expect_equal(tab$RR, c(50, 100, 100, 50))
})

test_that("a group that is constant within a sequence only labels it", {
  fit <- rqa(split_log,
    actor = "id", action = "state", order = "step", group = "cohort"
  )
  tab <- summary(fit)
  expect_identical(tab$unit, c("p", "q"))
  expect_identical(tab$group, c("x", "y"))
  expect_identical(tab$n, c(8L, 8L))
})

test_that("several group columns are joined in the group label", {
  fit <- rqa(split_log,
    actor = "id", action = "state", order = "step",
    group = c("cohort", "phase")
  )
  expect_identical(
    summary(fit)$group, c("x / g1", "x / g2", "y / g1", "y / g2")
  )
})

test_that("a group value that returns within a sequence is an error", {
  back <- transform(split_log, phase = rep(c("g1", "g2", "g1", "g2"), each = 2, times = 2))
  expect_error(
    rqa(back, actor = "id", action = "state", order = "step", group = "phase"),
    class = "dynrqa_bad_grouping"
  )
})

test_that("pairs are not split: several group columns are refused", {
  expect_error(
    cross_rqa(split_log,
      actor = "id", action = "state", order = "step",
      group = c("cohort", "phase")
    ),
    class = "dynrqa_bad_input"
  )
})

test_that("value names the same column as action", {
  by_action <- rqa(split_log, actor = "id", action = "state", order = "step")
  by_value <- rqa(split_log, actor = "id", value = "state", order = "step")
  expect_identical(summary(by_value), summary(by_action))
  # each actor has six a and two b: (36 + 4) of 64 cells recur
  expect_equal(summary(by_value)$RR, c(62.5, 62.5))
  expect_error(
    rqa(split_log,
      actor = "id", action = "state", value = "state", order = "step"
    ),
    class = "dynrqa_bad_input"
  )
})

test_that("group_measures averages the units of each group", {
  fit <- rqa(split_log,
    actor = "id", action = "state", order = "step", group = "phase"
  )
  tab <- group_measures(fit, measures = "RR", block = "none")
  expect_identical(tab$group, c("g1", "g2"))
  expect_identical(tab$n, c(2L, 2L))
  expect_equal(tab$mean, c(75, 75))
  # sd of 50 and 100
  expect_equal(tab$sd, rep(round(sqrt(1250), 2), 2))
  # fewer than three blocks: no interval
  expect_true(all(is.na(tab$lower)) && all(is.na(tab$upper)))
})

test_that("group_measures gives a seeded interval around the mean", {
  many <- do.call(rbind, lapply(1:6, \(k) transform(split_log, id = paste(id, k))))
  fit <- rqa(many, actor = "id", action = "state", order = "step", group = "phase")
  first <- group_measures(fit, measures = "RR", iter = 200, seed = 1)
  again <- group_measures(fit, measures = "RR", iter = 200, seed = 1)
  expect_identical(first, again)
  expect_identical(first$n_blocks, c(12L, 12L))
  expect_true(all(first$lower <= first$mean & first$mean <= first$upper))
  # the units differ (RR 50 and 100), so the interval has a width
  expect_true(all(first$upper > first$lower))
})

test_that("group_measures refuses a column the units do not have", {
  fit <- rqa(split_log, actor = "id", action = "state", order = "step")
  expect_error(group_measures(fit), class = "dynrqa_missing_column")
})

test_that("group_measures summarises a windowed result per unit first", {
  fit <- rqa(split_log,
    actor = "id", action = "state", order = "step", group = "cohort"
  )
  windows <- window_rqa(fit, window = 4, step = 4)
  tab <- group_measures(windows, measures = "RR")
  # each actor has one window at RR 50 and one at RR 100
  expect_equal(tab$mean, c(75, 75))
  expect_identical(tab$n, c(1L, 1L))
})

test_that("the BCa interval equals the percentile one without bias or skewness", {
  # half the replicates lie below the estimate (w = 0) and the influence
  # values are symmetric (a = 0), so the BCa levels are the nominal ones
  t <- c(1, 2, 3, 4, 5, 6, 7, 8)
  expect_equal(
    .bca_ci(t, 4.5, c(-2, -1, 1, 2), 0.8),
    .percentile_ci(t, 0.8)
  )
  # level 5/9 asks for (8 + 1) * 2/9 and (8 + 1) * 7/9: the 2nd and 7th value
  expect_equal(.bca_ci(t, 4.5, c(-2, -1, 1, 2), 5 / 9), c(2, 7))
})

test_that("the bias correction moves the BCa interval towards the estimate", {
  # six of eight replicates lie below the estimate, so both ends move up
  t <- c(1, 2, 3, 4, 5, 6, 7, 8)
  shifted <- .bca_ci(t, 6.5, c(-2, -1, 1, 2), 0.5)
  plain <- .percentile_ci(t, 0.5)
  expect_true(all(shifted > plain))
})

test_that("the BCa interval is NA when every replicate is on one side", {
  expect_true(all(is.na(.bca_ci(c(1, 2, 3), 10, c(-1, 0, 1), 0.9))))
})

test_that("jackknife influence values of a mean are the centred values", {
  # (n - 1) * (mean - mean without i) = x_i - mean
  v <- c(2, 4, 9)
  expect_equal(
    .jack_influence(\(rows) mean(v[rows]), as.list(1:3), rep(1L, 3)),
    v - mean(v)
  )
})
