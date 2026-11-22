# Joint RQA audit fixes: radius length, paired matrix input, joint_radii().

m3 <- cbind(
  a = c(1, 2, 3, 1, 2, 3),
  b = c(2, 2, 4, 4, 2, 2),
  c = c(0, 1, 0, 1, 0, 1)
)

test_that("a radius vector of the wrong length is a classed error", {
  expect_error(joint_rqa(m3, radius = c(1, 2)),
    class = "dynrqa_bad_radius_length"
  )
  expect_error(joint_rqa(m3, radius = c(1, 2, 3, 4)),
    class = "dynrqa_bad_radius_length"
  )
  fit <- joint_rqa(m3, radius = c(1, 2, 0.5))
  expect_identical(joint_radii(fit)$radius, c(1, 2, 0.5))
  expect_identical(joint_radii(joint_rqa(m3, radius = 1))$radius, c(1, 1, 1))
})

test_that("a categorical radius follows the scalar contract", {
  cat2 <- cbind(p = c("a", "b", "a", "b"), q = c("x", "y", "x", "y"))
  expect_error(joint_rqa(cat2, radius = c(0, 5)), class = "dynrqa_bad_input")
  expect_error(joint_rqa(cat2, radius = c(0, 0)), class = "dynrqa_bad_input")
  expect_s3_class(joint_rqa(cat2, radius = 0), "dynrqa")
})

test_that("two 4 x 2 matrices as data and y give four labelled variables", {
  a <- matrix(c(1, 2, 3, 1, 2, 3, 1, 2), 4, 2)
  b <- matrix(c(3, 1, 2, 3, 1, 1, 2, 2), 4, 2)
  fit <- joint_rqa(a, b, radius = 0.5)
  s <- summary(fit)
  expect_identical(s$members, "x_1, x_2, y_1, y_2")
  # rows 1 and 4 match in `a` but differ by 1 in the second column of `b`:
  # only the line of identity recurs, 4 of 16 cells
  expect_equal(s$RR, 25)
  expect_identical(joint_radii(fit)$variable, c("x_1", "x_2", "y_1", "y_2"))
  expect_error(joint_rqa(a, b, radius = c(1, 2)),
    class = "dynrqa_bad_radius_length"
  )
  named <- joint_rqa(c(1, 2, 3, 1), data.frame(u = c(3, 1, 2, 3), w = 1:4),
    radius = c(0.5, 1, 2)
  )
  expect_identical(joint_radii(named)$variable, c("x", "y_u", "y_w"))
  expect_identical(joint_radii(named)$radius, c(0.5, 1, 2))
  vectors <- joint_rqa(1:4, c(2, 1, 4, 3), radius = 0)
  expect_identical(summary(vectors)$members, "x, y")
})

test_that("joint_radii() returns one row per unit and variable", {
  # target 50% of 36 cells = 18th smallest distance: a has 12 zeros then
  # ones (radius 1); b has 20 zeros and c 18 zeros (radius 0)
  fit <- joint_rqa(m3, target_rr = 50)
  tab <- joint_radii(fit)
  expect_s3_class(tab, "dynrqa_table")
  expect_named(tab, c("unit", "variable", "radius", "scale", "target_rr"))
  expect_identical(tab$variable, c("a", "b", "c"))
  expect_identical(tab$radius, c(1, 0, 0))
  expect_identical(tab$target_rr, c(50, 50, 50))

  d <- data.frame(
    actor = rep(c("u", "v"), each = 4),
    x1 = c(1, 2, 1, 2, 4, 4, 4, 4), x2 = c(1, 1, 2, 2, 3, 3, 3, 3)
  )
  two <- joint_rqa(d, actor = "actor", action = c("x1", "x2"), radius = 1)
  all_units <- joint_radii(two)
  expect_identical(all_units$unit, c("u", "u", "v", "v"))
  expect_identical(all_units$variable, c("x1", "x2", "x1", "x2"))
  expect_false("target_rr" %in% names(all_units))
  expect_identical(joint_radii(two, unit = "v")$unit, c("v", "v"))
  expect_error(joint_radii(two, unit = "zz"), class = "dynrqa_unknown_unit")
})

test_that("joint_radii() keeps full precision and prints with digits", {
  fit <- joint_rqa(m3, radius = c(1 / 3, 2, 0.5))
  tab <- joint_radii(fit, digits = 3)
  expect_identical(tab$radius[1], 1 / 3)
  expect_identical(attr(tab, "digits"), 3L)
})

test_that("joint_radii() rejects other fits", {
  expect_error(joint_radii(rqa(c(1, 2, 3, 1), radius = 1)),
    class = "dynrqa_not_joint"
  )
  cat2 <- cbind(p = c("a", "b", "a", "b"), q = c("x", "y", "x", "y"))
  expect_error(joint_radii(joint_rqa(cat2)), class = "dynrqa_not_joint")
  expect_error(joint_radii(list()), class = "dynrqa_not_joint")
})
