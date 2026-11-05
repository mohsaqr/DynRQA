seq_ab <- c("a", "b", "a", "b", "a", "a", "b", "b", "a", "b", "a", "b")

test_that("a single full-length window reproduces the whole analysis", {
  fit <- rqa(seq_ab)
  w <- summary(window_rqa(fit, window = 12, step = 1), digits = 10)
  expect_equal(nrow(w), 1L)
  expect_equal(
    unlist(w[c("RR", "DET", "LAM")]),
    unlist(summary(fit, digits = 10)[c("RR", "DET", "LAM")])
  )
})

test_that("windows start every `step` positions", {
  w <- summary(window_rqa(rqa(seq_ab), window = 5, step = 2))
  expect_equal(w$start, c(1L, 3L, 5L, 7L))
  expect_equal(w$end, w$start + 4L)
})

test_that("units shorter than the window warn and are left out", {
  fit <- rqa(list(long = seq_ab, short = c("a", "b", "a")))
  expect_warning(w <- window_rqa(fit, window = 6),
    class = "dynrqa_window_too_long"
  )
  expect_equal(unique(summary(w)$unit), "long")
})

test_that("shuffles keep categorical RR and are enumerated when few", {
  sur <- surrogate_rqa(rqa(c("a", "b", "a", "c")),
    method = "shuffle", iter = 199, seed = 1
  )
  s <- summary(sur, digits = 10)
  rr <- subset(s, measure == "RR")
  expect_equal(rr$surrogate_sd, 0)
  expect_true(is.na(rr$z))
  expect_equal(rr$surrogates, 23L) # 4! - 1 non-identity orders
})

test_that("Markov surrogates keep the states and the missing positions", {
  set.seed(3)
  v <- c("a", "b", NA, "b", "c", "a", "b", NA, "c", "c")
  sims <- replicate(50, DynRQA:::.markov_surrogate(v), simplify = FALSE)
  same_gaps <- vapply(sims, function(s) identical(is.na(s), is.na(v)), TRUE)
  expect_true(all(same_gaps))
  drawn <- unlist(lapply(sims, function(s) s[!is.na(s)]))
  expect_true(all(drawn %in% c("a", "b", "c")))
})

test_that("surrogate p is (b + 1) / (m + 1)", {
  st <- DynRQA:::.surrogate_stats(5, c(1, 2, 6, 7), "greater")
  expect_equal(st$p, (2 + 1) / (4 + 1))
  st <- DynRQA:::.surrogate_stats(5, c(1, 2, 6, 7), "less")
  expect_equal(st$p, (2 + 1) / (4 + 1))
})

test_that("surrogate methods are checked against the result", {
  expect_error(surrogate_rqa(rqa(seq_ab), method = "shift"),
    class = "dynrqa_bad_surrogate"
  )
  expect_error(
    surrogate_rqa(rqa(c(0.1, 0.5, 0.2, 0.9), radius = 0.2),
      method = "markov"
    ),
    class = "dynrqa_bad_surrogate"
  )
})

grouped <- data.frame(
  actor = rep(paste0("s", 1:6), each = 6),
  cond = rep(c("A", "B"), each = 18),
  act = c(
    rep(c("a", "a", "b", "b", "a", "a"), 3),
    rep(c("a", "b", "c", "a", "c", "b"), 3)
  ),
  stringsAsFactors = FALSE
)

test_that("compare_rqa reports hand-checkable means, g and an exact test", {
  fit <- rqa(grouped, actor = "actor", action = "act", group = "cond")
  per_unit <- summary(fit, digits = 10)
  cmp <- summary(compare_rqa(fit, measures = "DET", iter = 1000, seed = 1),
    digits = 10
  )
  a <- per_unit$DET[per_unit$group == "A"]
  b <- per_unit$DET[per_unit$group == "B"]
  expect_equal(cmp$mean_a, mean(a))
  expect_equal(cmp$difference, mean(a) - mean(b))
  pooled <- sqrt((2 * var(a) + 2 * var(b)) / 4)
  if (pooled > 0) {
    expect_equal(cmp$g, (mean(a) - mean(b)) / pooled * (1 - 3 / 15))
  }
  expect_equal(cmp$permutations, 19L) # choose(6, 3) - 1 relabellings
  expect_gte(cmp$p, 1 / 20)
})

test_that("compare_rqa needs a group and blocks sessions of an actor", {
  expect_error(compare_rqa(rqa(seq_ab)), class = "dynrqa_missing_column")
  two_sessions <- transform(grouped, sess = rep(1:2, each = 3, times = 6))
  fit <- rqa(two_sessions,
    actor = "actor", action = "act", session = "sess",
    group = "cond"
  )
  cmp <- compare_rqa(fit, measures = "RR", iter = 200, seed = 1)
  expect_true(cmp$blocked)
  expect_equal(summary(cmp)$permutations, 19L) # 6 actors, not 12 units
})

test_that("sensitivity_rqa reruns every combination", {
  sun <- rqa(c(0.1, 0.5, 0.2, 0.9, 0.4, 0.45, 0.8, 0.3), radius = 0.2)
  sg <- summary(sensitivity_rqa(sun, radius = c(0.1, 0.2), theiler = c(0, 1)),
    digits = 10
  )
  expect_equal(nrow(sg), 4L)
  same <- subset(sg, radius == 0.2 & theiler == 0)
  expect_equal(same$DET, summary(sun, digits = 10)$DET)
})

test_that("state recurrence adds up to the whole plot", {
  fit <- rqa(seq_ab)
  st <- summary_states <- state_recurrence(fit, digits = 10)
  whole <- summary(fit, digits = 10)
  expect_equal(sum(st$points), whole$RR * 12^2 / 100)
  expect_equal(sum(st$points * st$DET) / sum(st$points), whole$DET)
  expect_equal(sum(st$points * st$LAM) / sum(st$points), whole$LAM)
  dwell <- state_recurrence(rqa(c("a", "a", "b", "b", "b")), digits = 10)
  expect_equal(dwell$TT, c(2, 3))
})

test_that("recurrence times are the gaps between occurrences", {
  rt <- recurrence_times(rqa(c("a", "b", "a", "a", "b", "a")), digits = 10)
  expect_equal(rt$mean[rt$state == "a"], 5 / 3)
  expect_equal(rt$max[rt$state == "b"], 3L)
  expect_error(recurrence_times(cross_rqa(c("a", "b"), y = c("b", "a"))),
    class = "dynrqa_bad_input"
  )
})

test_that("the Markov surrogate keeps every transition count exactly", {
  set.seed(5)
  ids <- sample.int(4, 120, TRUE)
  bigrams <- function(v) table(paste(head(v, -1), tail(v, -1)))
  sims <- replicate(30, DynRQA:::.doublet_shuffle(ids), simplify = FALSE)
  same_counts <- vapply(sims, function(s) {
    identical(bigrams(s), bigrams(ids))
  }, TRUE)
  same_ends <- vapply(sims, function(s) {
    s[1] == ids[1] && s[120] == ids[120]
  }, TRUE)
  expect_true(all(same_counts))
  expect_true(all(same_ends))
  # a b a b b a has exactly two sequences with its transitions: both appear
  tiny <- c(1L, 2L, 1L, 2L, 2L, 1L)
  draws <- unique(replicate(200, {
    paste(DynRQA:::.doublet_shuffle(tiny), collapse = "")
  }))
  expect_setequal(draws, c("121221", "122121"))
})

test_that("percentile intervals follow boot's order-statistic rule", {
  # (R + 1) * alpha integral: plain order statistics
  expect_equal(DynRQA:::.percentile_ci(19:1, 0.9), c(1, 19))
  # otherwise interpolated on the normal scale (Davison & Hinkley 1997)
  t <- seq_len(99)
  z <- qnorm(c(0.025, 2 / 100, 3 / 100))
  lower <- 2 + (z[1] - z[2]) / (z[3] - z[2]) * (3 - 2)
  expect_equal(DynRQA:::.percentile_ci(t, 0.95)[1], lower)
})

test_that("effect_size is the difference over the SD of permuted differences", {
  v <- c(1, 2, 3, 4, 5, 6)
  in_a <- c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE)
  res <- DynRQA:::.compare_two(v, in_a, as.character(1:6),
    iter = 100, ci = 0.95
  )
  splits <- utils::combn(6, 3, simplify = FALSE)[-1] # drop the observed split
  null <- vapply(splits, function(s) mean(v[s]) - mean(v[-s]), 0)
  expect_equal(res$effect_size, -3 / sd(null))
  expect_equal(res$p, (sum(abs(null) >= 3) + 1) / 20)
})
