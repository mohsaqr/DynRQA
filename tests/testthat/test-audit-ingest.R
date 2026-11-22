# Long logs never lose an observed event or a whole unit silently: a
# missing timestamp, a colliding id or a missing team is either kept as a
# unit of its own or rejected with a classed error.

test_that("a missing timestamp is rejected, not dropped (c(1, NA, 3))", {
  d <- data.frame(a = c("x", "y", "x"), t = c(1, NA, 3))
  expect_error(rqa(d, action = "a", time = "t"), class = "dynrqa_bad_time")
  expect_error(rqa(d, action = "a", time = "t"), "1 missing or infinite")
})

test_that("an infinite timestamp is rejected", {
  d <- data.frame(a = c("x", "y", "x"), t = c(1, 2, Inf))
  expect_error(rqa(d, action = "a", time = "t"), class = "dynrqa_bad_time")
})

test_that("missing timestamps are rejected with a session or an order too", {
  d <- data.frame(
    s = c("1", "1", "1"), o = c(1, 2, 3),
    a = c("x", "y", "x"), t = c(1, NA, 3)
  )
  expect_error(rqa(d, action = "a", time = "t", session = "s"),
    class = "dynrqa_bad_time"
  )
  expect_error(rqa(d, action = "a", time = "t", order = "o"),
    class = "dynrqa_bad_time"
  )
})

test_that("a missing text or date-time timestamp is rejected", {
  txt <- data.frame(
    a = c("x", "y", "x"),
    t = c("2026-01-01 10:00:00", NA, "2026-01-01 10:02:00"),
    stringsAsFactors = FALSE
  )
  expect_error(rqa(txt, action = "a", time = "t"), class = "dynrqa_bad_time")
  posix <- data.frame(a = c("x", "y", "x"))
  posix$t <- as.POSIXct("2026-01-01 10:00:00", tz = "UTC") + c(0, NA, 60)
  expect_error(rqa(posix, action = "a", time = "t"), class = "dynrqa_bad_time")
})

test_that("finite timestamps keep every event", {
  d <- data.frame(a = c("x", "y", "x"), t = c(1, 2, 3))
  expect_equal(summary(rqa(d, action = "a", time = "t"))$n, 3L)
})

test_that("a missing actor and the text \"NA\" are two sequences", {
  d <- data.frame(
    w = c(NA, NA, "NA", "NA"), a = c("x", "y", "x", "x"),
    stringsAsFactors = FALSE
  )
  s <- summary(rqa(d, actor = "w", action = "a"))
  expect_equal(s$unit, c("<NA>", "NA"))
  expect_equal(s$n, c(2L, 2L))
})

test_that("a separator inside an id cannot join two actor / session keys", {
  d <- data.frame(
    w = c("a\rb", "a\rb", "a", "a"), s = c("c", "c", "b\rc", "b\rc"),
    a = c("x", "y", "x", "x"), stringsAsFactors = FALSE
  )
  s <- summary(rqa(d, actor = "w", session = "s", action = "a"))
  expect_equal(s$actor, c("a\rb", "a"))
  expect_equal(s$session, c("c", "b\rc"))
  expect_equal(s$n, c(2L, 2L))
})

test_that("a missing team is rejected, not dropped with its pairs", {
  d <- data.frame(
    actor = rep(c("p", "q", "r", "s"), each = 3),
    team = rep(c("T1", NA), each = 6),
    act = rep(c("a", "b", "a"), 4), stringsAsFactors = FALSE
  )
  expect_error(
    cross_rqa(d, actor = "actor", action = "act", team = "team"),
    class = "dynrqa_bad_grouping"
  )
})
