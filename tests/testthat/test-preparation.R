# States that never recur, event logs, shared embedding parameters and
# correlations with an outcome. Every expected value is counted by hand.

test_that("non_recurrent states recur with nothing and keep their positions", {
  s <- c("a", "0", "a", "0", "b", "a")
  # a three times (9 points), 0 twice (4), b once (1): 14 of 36
  expect_equal(summary(rqa(s), digits = 6)$RR, 100 * 14 / 36, tolerance = 1e-6)
  marked <- rqa(s, non_recurrent = "0")
  # without the four points of 0: 10 of 36
  expect_equal(summary(marked, digits = 6)$RR, 100 * 10 / 36, tolerance = 1e-6)
  expect_identical(summary(marked)$n, 6L)
  # the same series coded with missing values
  na <- rqa(c("a", NA, "a", NA, "b", "a"))
  expect_equal(summary(marked, digits = 6)$RR, summary(na, digits = 6)$RR)
  both <- cross(s, y = s, non_recurrent = "0")
  expect_equal(summary(both, digits = 6)$RR, 100 * 10 / 36, tolerance = 1e-6)
})

test_that("md() sets a time point aside when every variable is non-recurrent", {
  m <- data.frame(
    A = c("0", "1", "0", "1", "0", "0"), B = c("0", "0", "0", "1", "1", "0")
  )
  # rows 1, 3 and 6 are equal (9 points) and three rows are unique: 12 of 36
  expect_equal(
    summary(md(m, type = "categorical"), digits = 6)$RR, 100 * 12 / 36,
    tolerance = 1e-6
  )
  # rows 1, 3 and 6 never recur: the three unique rows are left
  expect_equal(
    summary(md(m, type = "categorical", non_recurrent = "0"), digits = 6)$RR,
    100 * 3 / 36, tolerance = 1e-6
  )
  # joint(): each variable separately, so only row 4 (1, 1) recurs
  expect_equal(
    summary(joint(m, type = "categorical", non_recurrent = "0"), digits = 6)$RR,
    100 * 1 / 36, tolerance = 1e-6
  )
})

test_that("non_recurrent refuses unknown states and continuous data", {
  expect_error(
    rqa(c("a", "b", "a"), non_recurrent = "z"), class = "dynrqa_bad_input"
  )
  expect_error(
    rqa(c(1.5, 2.5, 1.5, 3.5), radius = 1, non_recurrent = "1.5"),
    class = "dynrqa_bad_input"
  )
})

test_that("event_series() fills every step that an event overlaps", {
  radio <- data.frame(
    operator = c("ana", "ben", "ana"), start = c(0, 3, 6), seconds = c(2, 2, 1)
  )
  team <- event_series(radio, actor = "operator", start = "start",
                       duration = "seconds")
  expect_identical(names(team), c("time", "state", "active"))
  expect_identical(team$time, c(0, 1, 2, 3, 4, 5, 6))
  expect_identical(
    team$state, c("ana", "ana", "silent", "ben", "ben", "silent", "ana")
  )
  expect_identical(team$active, c(1L, 1L, 0L, 1L, 1L, 0L, 1L))

  actors <- event_series(radio, actor = "operator", start = "start",
                         duration = "seconds", by = "actor")
  expect_identical(nrow(actors), 14L)
  expect_identical(
    actors$state[actors$actor == "ben"],
    c("silent", "silent", "silent", "active", "active", "silent", "silent")
  )
  # `end` gives the same series as `duration`
  ends <- transform(radio, stop = start + seconds)
  expect_identical(
    event_series(ends, actor = "operator", start = "start", end = "stop"), team
  )
})

test_that("event_series() names overlapping actors and their actions", {
  # 4.14 seconds from 0 fill five steps of one second
  log <- data.frame(
    op = c("cs01", "cs02"), start = c(0, 2.5), dur = c(4.14, 1),
    channel = c("P", "S")
  )
  team <- event_series(log, actor = "op", start = "start", duration = "dur",
                       action = "channel")
  expect_identical(nrow(team), 5L)
  expect_identical(
    team$state,
    c("cs01: P", "cs01: P", "cs01: P + cs02: S", "cs01: P + cs02: S", "cs01: P")
  )
  expect_identical(team$active, c(1L, 1L, 2L, 2L, 1L))
  # steps of two seconds: 0-2, 2-4, 4-6
  wide <- event_series(log, actor = "op", start = "start", duration = "dur",
                       step = 2)
  expect_identical(wide$time, c(0, 2, 4))
  expect_identical(wide$state, c("cs01", "cs01 + cs02", "cs01"))
})

test_that("event_series() checks its input", {
  log <- data.frame(op = "a", start = 0, dur = 1)
  expect_error(
    event_series(log, actor = "op", start = "start"),
    class = "dynrqa_bad_input"
  )
  expect_error(
    event_series(log, actor = "op", start = "start", duration = "nope"),
    class = "dynrqa_missing_column"
  )
  expect_error(
    event_series(transform(log, dur = -1), actor = "op", start = "start",
                 duration = "dur"),
    class = "dynrqa_bad_time"
  )
})

test_that("shared_embedding() applies the mean and the largest value", {
  expect_identical(DynRQA:::.shared_value(c(5, 6), "mean", "delay"), 6L)
  expect_identical(DynRQA:::.shared_value(c(4, 5), "mean", "delay"), 5L)
  expect_identical(DynRQA:::.shared_value(c(2, 7, 3), "mean", "delay"), 4L)
  expect_identical(DynRQA:::.shared_value(c(2, 7, 3), "max", "delay"), 7L)
  expect_identical(DynRQA:::.shared_value(c(2, 7, 3), "median", "delay"), 3L)
  # the median of 1, 2, 3 and 9 is 2.5, rounded up
  expect_identical(DynRQA:::.shared_value(c(1, 2, 3, 9), "median", "delay"), 3L)
  expect_warning(
    DynRQA:::.shared_value(c(2, NA), "max", "delay"),
    class = "dynrqa_no_estimate"
  )
  expect_error(shared_embedding(), class = "dynrqa_bad_input")
  expect_error(shared_embedding(delays = 3), class = "dynrqa_bad_input")
})

test_that("outcome_correlations() correlates the measures over units", {
  seqs <- data.frame(
    who = c("u1", "u1", "u2", "u2", "u3", "u3", "u3"),
    s = c("a", "a", "a", "b", "a", "a", "b")
  )
  # RR: a a = 100, a b = 50, a a b = 5 of 9
  fit <- rqa(seqs, actor = "who", action = "s")
  scores <- data.frame(who = c("u1", "u2", "u3"), score = c(3, 1, 2))
  tab <- outcome_correlations(fit, scores, id = "who", measures = "RR",
                              digits = 6)
  expect_s3_class(tab, "dynrqa_table")
  expect_identical(tab$n, 3L)
  # by hand: deviations of RR (31.48, -18.52, -12.96) and of score (1, -1, 0)
  # give 50 / sqrt(1502.058 * 2)
  expect_equal(tab$r, 0.9122455, tolerance = 1e-6)
  # three units give no interval
  expect_true(is.na(tab$lower))
  # an outcome that does not vary has no correlation
  flat <- outcome_correlations(fit, transform(scores, score = 1), id = "who",
                               measures = "RR")
  expect_true(is.na(flat$r))
  expect_error(
    outcome_correlations(fit, scores, id = "nope"),
    class = "dynrqa_missing_column"
  )
})
