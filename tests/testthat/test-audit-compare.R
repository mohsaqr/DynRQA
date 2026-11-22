# Four teams of three: every pair within a team shares a participant.
# Teams t1, t2 are group A and t3, t4 group B; within a group all pairs have
# the same sequences, so all pairs of a group share one RR value.
triads <- data.frame(
  actor = rep(sprintf("p%02d", 1:12), each = 6),
  team = rep(sprintf("t%d", 1:4), each = 18),
  cond = rep(c("A", "B"), each = 36),
  step = rep(1:6, 12),
  act = c(
    rep(c("a", "a", "b", "b", "a", "b"), 18),
    rep(c("a", "b", "c", "a", "c", "b"), 18)
  ),
  stringsAsFactors = FALSE
)
# The same design with two members per team: one pair per team, so no two
# pairs share a participant.
dyads <- subset(triads, actor %in% sprintf("p%02d", c(1, 2, 4, 5, 7, 8, 10, 11)))
dyads$team <- rep(sprintf("d%d", 1:4), each = 12)

cross_fit <- function(data) {
  cross_rqa(data,
    actor = "actor", action = "act", order = "step",
    team = "team", group = "cond"
  )
}

test_that("pairs sharing a participant give estimates without inference", {
  fit <- cross_fit(triads)
  expect_warning(
    cmp <- compare_rqa(fit, measures = "RR", iter = 200, seed = 1),
    class = "dynrqa_dependent_units"
  )
  tab <- summary(cmp, digits = 10)
  per_pair <- summary(fit, digits = 10)
  expect_identical(c(tab$n_a, tab$n_b), c(6L, 6L))
  expect_equal(
    tab$difference,
    mean(per_pair$RR[per_pair$group == "A"]) -
      mean(per_pair$RR[per_pair$group == "B"])
  )
  expect_true(is.na(tab$p) && is.na(tab$p_adjusted))
  expect_true(is.na(tab$ci_lower) && is.na(tab$ci_upper))
  expect_true(is.na(tab$n_blocks_a) && is.na(tab$n_blocks_b))
  expect_identical(tab$permutations, 0L)
  expect_false(cmp$inference)
})

test_that("a named block column restores the test at the block level", {
  fit <- cross_fit(triads)
  expect_no_warning(
    cmp <- compare_rqa(fit, measures = "RR", iter = 200, seed = 1, block = "team")
  )
  tab <- summary(cmp, digits = 10)
  expect_identical(c(tab$n_blocks_a, tab$n_blocks_b), c(2L, 2L))
  # choose(4, 2) - 1 relabellings of the teams; only the swapped split
  # reaches the observed absolute difference: p = (1 + 1) / (5 + 1)
  expect_identical(tab$permutations, 5L)
  expect_equal(tab$p, 1 / 3)
})

test_that("pairs that share no participant keep the ordinary test", {
  expect_no_warning(
    cmp <- compare_rqa(cross_fit(dyads), measures = "RR", iter = 200, seed = 1)
  )
  tab <- summary(cmp, digits = 10)
  expect_identical(c(tab$n_blocks_a, tab$n_blocks_b), c(2L, 2L))
  expect_identical(tab$permutations, 5L)
  expect_equal(tab$p, 1 / 3)
  expect_true(cmp$inference)
})

test_that("two units of one block count as one independent block", {
  res <- DynRQA:::.compare_two(c(1, 2, 3, 4), c(TRUE, TRUE, FALSE, FALSE),
    c("a", "a", "b", "b"),
    iter = 100, ci = 0.95
  )
  expect_identical(c(res$n_a, res$n_b), c(2L, 2L))
  expect_identical(c(res$n_blocks_a, res$n_blocks_b), c(1L, 1L))
  expect_equal(res$difference, 1.5 - 3.5)
  expect_true(is.na(res$p) && is.na(res$ci_lower))
  expect_identical(res$permutations, 0L)
})

test_that("compare_rqa and group_measures need distinct valid measures", {
  fit <- cross_fit(dyads)
  expect_error(compare_rqa(fit, measures = character()),
    class = "dynrqa_bad_input"
  )
  expect_error(compare_rqa(fit, measures = c("RR", "RR")),
    class = "dynrqa_bad_input"
  )
  expect_error(compare_rqa(fit, measures = c("RR", NA)),
    class = "dynrqa_bad_input"
  )
  expect_error(group_measures(fit, measures = character()),
    class = "dynrqa_bad_input"
  )
  expect_error(group_measures(fit, measures = c("DET", "DET")),
    class = "dynrqa_bad_input"
  )
})

test_that("the group column is one unit column and not a measure", {
  fit <- cross_fit(dyads)
  expect_error(compare_rqa(fit, group = "RR"), class = "dynrqa_bad_input")
  err <- tryCatch(compare_rqa(fit, group = c("group", "team")),
    error = function(e) e
  )
  expect_s3_class(err, "dynrqa_bad_input")
  expect_length(conditionMessage(err), 1L)
  expect_error(compare_rqa(fit, block = "nope"),
    class = "dynrqa_missing_column"
  )
})
