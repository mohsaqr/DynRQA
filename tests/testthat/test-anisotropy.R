# x = a a b b b c, y = a a a b c c. Recurrent cells (x position, y position):
#   x1 = a: y1 y2 y3      x2 = a: y1 y2 y3
#   x3 = b: y4            x4 = b: y4            x5 = b: y4
#   x6 = c: y5 y6                                  (11 recurrent points)
# Vertical lines (one x position, consecutive y positions), length >= 2:
#   3, 3, 2 -> points 8, LAM 8 / 11, mean 8 / 3, longest 3,
#   entropy -(2/3 log 2/3 + 1/3 log 1/3)
# Horizontal lines (one y position, consecutive x positions), length >= 2:
#   y1: x1 x2; y2: x1 x2; y3: x1 x2; y4: x3 x4 x5 -> 2, 2, 2, 3
#   -> points 9, LAM 9 / 11, mean 9 / 4, longest 3,
#   entropy -(3/4 log 3/4 + 1/4 log 1/4)
x <- c("a", "a", "b", "b", "b", "c")
y <- c("a", "a", "a", "b", "c", "c")

test_that("anisotropy is (H - V) / (H + V) of the line measures", {
  out <- anisotropy(cross_rqa(x, y = y), digits = 12)
  expect_equal(out$points_anisotropy, (9 - 8) / (9 + 8))
  expect_equal(out$LAM_anisotropy, (9 - 8) / (9 + 8))
  expect_equal(out$TT_anisotropy, (9 / 4 - 8 / 3) / (9 / 4 + 8 / 3))
  expect_equal(out$maxV_anisotropy, 0)
  ent_v <- -(2 / 3 * log(2 / 3) + 1 / 3 * log(1 / 3))
  ent_h <- -(3 / 4 * log(3 / 4) + 1 / 4 * log(1 / 4))
  expect_equal(out$VENTR_anisotropy, (ent_h - ent_v) / (ent_h + ent_v))
})

test_that("exchanging the sequences reverses every ratio", {
  forward <- anisotropy(cross_rqa(x, y = y), digits = 12)
  back <- anisotropy(cross_rqa(y, y = x), digits = 12)
  ratios <- c(
    "points_anisotropy", "LAM_anisotropy", "TT_anisotropy",
    "maxV_anisotropy", "VENTR_anisotropy"
  )
  expect_equal(unlist(back[ratios]), -unlist(forward[ratios]))
  expect_true(all(abs(unlist(forward[ratios])) <= 1))
})

test_that("a side without a line counts as 0; no line on either side is NA", {
  # x = a b c d, y = a a a b: x1 recurs with y1 y2 y3 (one vertical line of
  # 3), x2 with y4. No y position recurs with two consecutive x positions:
  # no horizontal line. H = 0 -> every ratio is (0 - V) / V = -1; the
  # entropies are 0 on both sides -> NA.
  one_sided <- anisotropy(cross_rqa(c("a", "b", "c", "d"),
    y = c("a", "a", "a", "b")
  ))
  expect_equal(one_sided$points_anisotropy, -1)
  expect_equal(one_sided$LAM_anisotropy, -1)
  expect_equal(one_sided$TT_anisotropy, -1)
  expect_equal(one_sided$maxV_anisotropy, -1)
  expect_true(is.na(one_sided$VENTR_anisotropy))
  # a b c d against itself: only the main diagonal recurs, no line at all
  no_line <- anisotropy(cross_rqa(c("a", "b", "c", "d"),
    y = c("a", "b", "c", "d")
  ))
  expect_true(is.na(no_line$points_anisotropy))
  expect_true(is.na(no_line$TT_anisotropy))
})

test_that("a symmetric cross plot has no anisotropy", {
  # a a b b against itself: the plot equals its transpose, so H = V
  same <- anisotropy(cross_rqa(c("a", "a", "b", "b"),
    y = c("a", "a", "b", "b")
  ))
  expect_equal(same$points_anisotropy, 0)
  expect_equal(same$LAM_anisotropy, 0)
  expect_equal(same$TT_anisotropy, 0)
  expect_equal(same$maxV_anisotropy, 0)
})

test_that("anisotropy() returns one tidy row per pair", {
  out <- anisotropy(cross_rqa(x, y = y))
  expect_s3_class(out, "dynrqa_table")
  expect_named(out, c(
    "unit", "x", "y", "points_anisotropy", "LAM_anisotropy",
    "TT_anisotropy", "maxV_anisotropy", "VENTR_anisotropy"
  ))
  expect_equal(nrow(out), 1L)
})

test_that("anisotropy() refuses anything but a cross_rqa() result", {
  expect_error(anisotropy(rqa(x)), class = "dynrqa_bad_input")
  expect_error(anisotropy(1:10), class = "dynrqa_bad_input")
  expect_error(anisotropy(cross_rqa(x, y = y), digits = -1),
    class = "dynrqa_bad_input"
  )
})
