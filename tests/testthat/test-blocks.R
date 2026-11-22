test_that("block entropy is the entropy of the block areas", {
  # a a b b b: a 2 x 2 block (area 4) and a 3 x 3 block (area 9).
  # Two blocks, two different areas: catH = log(2).
  two <- block_entropy(rqa(c("a", "a", "b", "b", "b")), digits = 10)
  expect_identical(two$blocks, 2L)
  expect_equal(two$catH, log(2))

  # a a b b b a: "a" is at 1, 2, 6 and "b" at 3, 4, 5. Blocks:
  #   rows 1-2 x columns 1-2: 4    rows 1-2 x column 6: 2
  #   rows 3-5 x columns 3-5: 9    row 6 x columns 1-2: 2
  #   the cell (6, 6): area 1, left out
  # Areas 2, 2, 4, 9: p = (1/2, 1/4, 1/4),
  # catH = log(2) / 2 + 2 * log(4) / 4 = 1.5 * log(2)
  four <- block_entropy(rqa(c("a", "a", "b", "b", "b", "a")), digits = 10)
  expect_identical(four$blocks, 4L)
  expect_equal(four$catH, 1.5 * log(2))

  # a a b b a a: five blocks, each 2 x 2: one area only, catH = 0
  same <- block_entropy(rqa(c("a", "a", "b", "b", "a", "a")), digits = 10)
  expect_identical(same$blocks, 5L)
  expect_equal(same$catH, 0)
})

test_that("single points are not blocks", {
  # a b a: five recurrent cells, none next to another
  none <- block_entropy(rqa(c("a", "b", "a")))
  expect_identical(none$blocks, 0L)
  expect_true(is.na(none$catH))
  # one state throughout: one 3 x 3 block
  one <- block_entropy(rqa(c("a", "a", "a")))
  expect_identical(one$blocks, 1L)
  expect_equal(one$catH, 0)
})

test_that("cross plots and Theiler windows use the plot of the analysis", {
  # x = 1 1 2 1 3 3 1 against y = 1 2 2 1 1 3 3. Recurrent cells by x
  # position (rows) and y position (columns):
  #   x1, x2 (state 1): columns 1, 4, 5 -> blocks {1-2} x {1} (area 2)
  #                                        and {1-2} x {4-5} (area 4)
  #   x3 (state 2): columns 2, 3        -> area 2
  #   x4 (state 1): columns 1 (area 1) and 4, 5 (area 2)
  #   x5, x6 (state 3): columns 6, 7    -> area 4
  #   x7 (state 1): columns 1 (area 1) and 4, 5 (area 2)
  # Areas above 1: 2, 4, 2, 2, 4, 2: p = (4/6, 2/6)
  x <- c("1", "1", "2", "1", "3", "3", "1")
  y <- c("1", "2", "2", "1", "1", "3", "3")
  cross <- block_entropy(cross_rqa(x, y), digits = 10)
  expect_identical(cross$blocks, 6L)
  expect_equal(cross$catH, -(2 / 3) * log(2 / 3) - (1 / 3) * log(1 / 3))

  # a a a with theiler = 1: the main diagonal is blanked. Visiting by x
  # then y: (1,2) opens A, (1,3) joins A, (2,1) opens B, (2,3) joins A
  # from above, (3,1) joins B from above, (3,2) joins B. Two blocks of 3.
  tw <- block_entropy(rqa(c("a", "a", "a"), theiler = 1), digits = 10)
  expect_identical(tw$blocks, 2L)
  expect_equal(tw$catH, 0)
})

test_that("blocks follow crqa's joining rule, which never merges", {
  # x index in rows, y index in columns:
  #   . #      (1,2) opens A; (2,1) opens B; (2,2) joins the point before
  #   # #      it in its row (B), although A is above it: areas 1 and 2
  corner <- matrix(c(FALSE, TRUE, TRUE, TRUE), nrow = 2L)
  expect_identical(sort(.block_areas(corner)), c(1L, 2L))
  # The rule depends on which sequence is read first:
  #   # . #    (1,1) A; (1,3) B; (2,1) A; (2,2) A; (2,3) A: areas 4, 1
  #   # # #
  # transposed:
  #   # #      (1,1) A; (1,2) A; (2,2) A (from above); (3,1) B; (3,2) B:
  #   . #      areas 3, 2
  #   # #
  bridge <- matrix(c(TRUE, TRUE, FALSE, TRUE, TRUE, TRUE), nrow = 2L)
  expect_identical(sort(.block_areas(bridge)), c(1L, 4L))
  expect_identical(sort(.block_areas(t(bridge))), c(2L, 3L))
  expect_identical(.block_areas(matrix(FALSE, 2L, 3L)), integer(0))
})

test_that("invariants: every point is in one block, labels do not matter", {
  states <- c("a", "a", "b", "c", "c", "c", "a", "b", "b", "a", "a", "c")
  fit <- rqa(states)
  # the areas of all blocks add up to the recurrent points: per state the
  # squared count, 5^2 + 3^2 + 4^2 = 50
  settings <- fit$settings
  settings$scale <- 1
  pair <- fit$pairs[[1L]]
  areas <- .block_areas(.rp_matrix(pair$px, pair$py, settings))
  expect_identical(sum(areas), 50L)
  out <- block_entropy(fit, digits = 10)
  expect_gte(out$catH, 0)
  expect_lte(out$catH, log(out$blocks))
  # renaming the states changes nothing
  renamed <- chartr("abc", "zxy", states)
  expect_identical(
    block_entropy(rqa(renamed), digits = 10)$catH,
    out$catH
  )
  # one row per unit, unit columns first
  both <- block_entropy(rqa(list(first = states, second = renamed)))
  expect_named(both, c("unit", "blocks", "catH"))
  expect_identical(both$unit, c("first", "second"))
  expect_identical(both$catH[1L], both$catH[2L])
})

test_that("bad input raises classed errors", {
  expect_error(block_entropy("a"), class = "dynrqa_bad_input")
  expect_error(
    block_entropy(rqa(c(1, 2, 4, 3, 5, 2), radius = 1)),
    class = "dynrqa_bad_input"
  )
  expect_error(block_entropy(rqa(c("a", "b", "a")), digits = -1),
    class = "dynrqa_bad_input"
  )
})
