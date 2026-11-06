test_that("print shows the settings and a short table", {
  fit <- rqa(list(s1 = c("a", "b", "a", "b", "a"), s2 = c("a", "a", "b")))
  expect_snapshot(print(fit))
  expect_snapshot(print(summary(fit)))
})

test_that("exact zeros print as 0 and p-values are not rounded", {
  raw <- data.frame(a = c(0, 1.234567), p = c(0.0123456, 1))
  tab <- DynRQA:::.tidy_table(raw)
  shown <- DynRQA:::.fmt_table(tab, 2L)
  expect_equal(shown$a, c("0", "1.23"))
  expect_equal(tab$p, c(0.0123456, 1))
})

test_that("every plot view draws without error", {
  skip_on_cran()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  fit <- rqa(list(
    s1 = c("a", "b", "a", "b", "a", "a"),
    s2 = c("a", "a", "b", "b")
  ))
  expect_no_error(plot(fit))
  expect_no_error(plot(fit, type = "lines"))
  expect_no_error(plot(fit, type = "metrics", measure = "RR"))
  prof <- diagonal_profile(c("a", "b", "c", "a", "b", "c"),
    y = c("c", "a", "b", "c", "a", "b"),
    max_lag = 2, iter = 0
  )
  expect_no_error(plot(prof))
  d <- data.frame(
    actor = rep(c("A", "B"), each = 6),
    act = c("a", "b", "c", "a", "b", "c", "c", "a", "b", "c", "a", "b")
  )
  sync <- sync_network(d,
    actor = "actor", action = "act", max_lag = 1, iter = 0
  )
  expect_no_error(plot(sync, type = "heatmap"))
})

test_that("the network view draws through cograph", {
  skip_on_cran()
  skip_if_not_installed("cograph")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  d <- data.frame(
    actor = rep(c("A", "B"), each = 6),
    act = c("a", "b", "c", "a", "b", "c", "c", "a", "b", "c", "a", "b")
  )
  sync <- sync_network(d,
    actor = "actor", action = "act", max_lag = 1, iter = 0
  )
  expect_no_error(plot(sync))
})

test_that("recurrence plot styles draw, and states need categorical data", {
  skip_on_cran()
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  fit <- rqa(c("a", "b", "a", "c", "a", "b", "b", "a"))
  expect_no_error(plot(fit))
  expect_no_error(plot(fit, style = "sequence"))
  expect_no_error(plot(fit, style = "states"))
  pair <- cross_rqa(c("a", "b", "a", "c"), y = c("b", "a", "c", "a"))
  expect_no_error(plot(pair, style = "states"))
  sun <- rqa(as.numeric(sunspot.year), radius = 0.3, normalize = "zscore")
  expect_no_error(plot(sun, style = "sequence"))
  expect_error(plot(sun, style = "states"), class = "dynrqa_bad_input")
})
