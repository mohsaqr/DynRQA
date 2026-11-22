log_data <- data.frame(
  who = c("A", "A", "A", "B", "B", "B", "A", "A"),
  act = c("x", "y", "x", "y", "y", "x", "z", "x"),
  at = as.POSIXct("2026-01-01 10:00:00", tz = "UTC") +
    c(0, 60, 120, 0, 30, 90, 5000, 5060),
  cond = c("c1", "c1", "c1", "c2", "c2", "c2", "c1", "c1"),
  stringsAsFactors = FALSE
)

test_that("a long log becomes one sequence per actor, split at time gaps", {
  fit <- rqa(log_data,
    actor = "who", action = "act", time = "at", group = "cond"
  )
  s <- summary(fit)
  # once any sequence is split, every unit carries its session number
  expect_equal(s$unit, c("A / 1", "A / 2", "B / 1"))
  expect_equal(s$session, c("1", "2", "1"))
  expect_equal(s$n, c(3L, 2L, 3L))
  expect_equal(s$group, c("c1", "c1", "c2"))
})

test_that("events are ordered by time, not by row", {
  shuffled <- log_data[c(3, 1, 2, 6, 4, 5, 8, 7), ]
  a <- summary(rqa(log_data, actor = "who", action = "act", time = "at"))
  b <- summary(rqa(shuffled, actor = "who", action = "act", time = "at"))
  expect_equal(a, b)
})

test_that("wide rows, lists and vectors are sequences", {
  wide <- data.frame(
    id = c("s1", "s2"), t1 = c("a", "b"), t2 = c("b", "b"),
    t3 = c("a", NA), stringsAsFactors = FALSE
  )
  s <- summary(rqa(wide, actor = "id"))
  expect_equal(s$unit, c("s1", "s2"))
  expect_equal(s$n, c(3L, 2L))
  l <- summary(rqa(list(s1 = c("a", "b", "a"), s2 = c("b", "b"))))
  expect_equal(l$unit, c("s1", "s2"))
  expect_equal(summary(rqa(factor(c("a", "b", "a"))))$n, 3L)
})

test_that("team pairs stay within teams", {
  d <- data.frame(
    actor = rep(c("p", "q", "r", "s"), each = 4),
    team = rep(c("T1", "T2"), each = 8),
    act = rep(c("a", "b", "a", "c"), 4), stringsAsFactors = FALSE
  )
  s <- summary(cross_rqa(d, actor = "actor", action = "act", team = "team"))
  expect_equal(s$unit, c("T1 | p ~ q", "T2 | r ~ s"))
})

test_that("tna objects are read through their sequence data", {
  skip_if_not_installed("tna")
  wide <- data.frame(
    t1 = c("a", "b", "a"), t2 = c("b", "a", "a"),
    t3 = c("a", "b", "b"), stringsAsFactors = FALSE
  )
  model <- tna::tna(wide)
  expect_equal(summary(rqa(model))$RR, summary(rqa(wide))$RR)
})

test_that("saqrsteps is one complete daily series", {
  expect_identical(dim(saqrsteps), c(861L, 4L))
  expect_identical(names(saqrsteps), c("date", "Steps", "Seq", "ID"))
  expect_false(anyNA(saqrsteps))
  expect_identical(saqrsteps$Seq, seq_len(861L))
  expect_true(all(diff(as.Date(saqrsteps$date)) == 1))
  expect_identical(saqrsteps$Steps[1:3], c(4067, 8596, 8087))
  expect_identical(unique(saqrsteps$ID), "Saqr")
})

test_that("a sequence with no observed value is left out with a warning", {
  wide <- data.frame(
    t1 = c("a", NA, "b"), t2 = c("b", NA, "b"), t3 = c("a", NA, "a"),
    stringsAsFactors = FALSE
  )
  expect_warning(fit <- rqa(wide), class = "dynrqa_empty_sequence")
  # rows 1 and 3 remain: a b a has 5 of 9 recurrent cells, b b a also 5
  expect_identical(summary(fit)$unit, c("1", "3"))
  expect_equal(summary(fit, digits = 10)$RR, c(500 / 9, 500 / 9))
  empty <- data.frame(t1 = NA_character_, t2 = NA_character_)
  expect_error(rqa(empty), class = "dynrqa_too_short")
})
