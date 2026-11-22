test_that("input errors carry classes", {
  d <- data.frame(
    actor = c("A", "A", "B"), act = c("a", "b", "a"),
    grp = c("g1", "g2", "g1"), stringsAsFactors = FALSE
  )
  expect_error(rqa(d, actor = "nope", action = "act"),
    class = "dynrqa_missing_column"
  )
  # a group that changes within an actor splits the sequence in rqa() ...
  expect_identical(
    summary(rqa(d, actor = "actor", action = "act", group = "grp"))$unit,
    c("A / g1", "A / g2", "B / g1")
  )
  # ... but pairs are not split, so there it is still an error
  expect_error(
    cross_rqa(d, actor = "actor", action = "act", group = "grp"),
    class = "dynrqa_bad_grouping"
  )
  # and a group value that comes back within a sequence cannot be split
  back <- data.frame(
    actor = "A", act = c("a", "b", "a"), grp = c("g1", "g2", "g1"),
    stringsAsFactors = FALSE
  )
  expect_error(rqa(back, actor = "actor", action = "act", group = "grp"),
    class = "dynrqa_bad_grouping"
  )
  expect_error(rqa(c(1.2, 3.4, 2.2)), class = "dynrqa_missing_radius")
  expect_error(rqa(c(1, 1, 1), radius = 0.1, normalize = "zscore"),
    class = "dynrqa_constant_series"
  )
  expect_error(rqa(c("a", "b"), embed = 3), class = "dynrqa_too_short")
  expect_error(cross_rqa(d, actor = "actor", action = "act", team = "grp"),
    class = "dynrqa_bad_grouping"
  )
  expect_error(md_rqa(c("a", "b", "a")), class = "dynrqa_not_multivariate")
  expect_error(rqa(c("a", "b"), min_diag = 0), class = "dynrqa_bad_input")
  expect_error(plot(rqa(c("a", "b", "a")), unit = "missing"),
    class = "dynrqa_unknown_unit"
  )
})

test_that("md_rqa refuses teams with unequal sequence lengths", {
  d <- data.frame(
    actor = c("A", "A", "A", "B", "B"), team = "T",
    act = c("a", "b", "a", "a", "b"), stringsAsFactors = FALSE
  )
  expect_error(md_rqa(d, actor = "actor", action = "act", team = "team"),
    class = "dynrqa_unequal_lengths"
  )
})

test_that("sequences too short for a shift test warn and give NA", {
  expect_warning(
    s <- summary(diagonal_profile(c("a", "b", "a"),
      y = c("b", "a", "b"),
      max_lag = 2, iter = 10
    )),
    class = "dynrqa_short_for_surrogates"
  )
  expect_true(is.na(s$p))
})
