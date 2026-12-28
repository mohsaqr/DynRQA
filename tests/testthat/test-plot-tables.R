skip_on_cran()

test_that("states take colours by frequency, the same in every unit", {
  cols <- DynRQA:::.state_palette(c("b", "a", "b", "c", "c", "b"))
  # b occurs three times, c twice, a once
  expect_identical(names(cols), c("b", "c", "a"))
  expect_identical(unname(cols), DynRQA:::.state_colors[1:3])
  # ties go in alphabetical order
  expect_identical(names(DynRQA:::.state_palette(c("z", "y"))), c("y", "z"))
  expect_length(DynRQA:::.state_palette(character(0)), 0L)

  fit <- rqa(list(s1 = c("a", "b", "b"), s2 = c("b", "a", "b", "c")))
  # over both units: b four times, a twice, c once
  expect_identical(
    names(attr(state_measures(fit), "states")), c("b", "a", "c")
  )
  expect_identical(
    attr(state_measures(fit), "states"), attr(recurrence_times(fit), "states")
  )
})

test_that("a marked table is still a plain tidy table", {
  fit <- rqa(list(s1 = c("a", "b", "a", "b", "a", "a")))
  tab <- state_measures(fit)
  expect_s3_class(tab, "dynrqa_table")
  expect_s3_class(tab, "data.frame")
  expect_identical(tab$state, c("a", "b"))
  expect_identical(tab$occurrences, c(4L, 2L))
})

test_that("the tables of categorical fits draw without error", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  fit <- rqa(list(
    s1 = c("a", "b", "a", "b", "a", "a", "c", "a"),
    s2 = c("a", "a", "b", "b", "c", "a")
  ))
  expect_null(plot(fit, style = "states"))
  expect_null(plot(fit, style = "sequence", unit = "s2"))
  expect_null(plot(state_measures(fit)))
  expect_null(plot(state_measures(fit), unit = "s2", measure = "DET"))
  expect_null(plot(recurrence_times(fit)))
  expect_null(plot(heterogeneous(fit), unit = "s2"))
  expect_null(plot(recurrence_trend(fit)))
  expect_null(plot(white_lines(fit)))
  expect_null(plot(lacunarity(fit)))
  expect_null(plot(lacunarity(fit), unit = "s1"))
  expect_error(plot(state_measures(fit), measure = "nope"),
    class = "dynrqa_bad_input"
  )
})

test_that("a plot that needs the whole table says so for a subset", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  fit <- rqa(list(
    s1 = c("a", "b", "a", "b", "a", "a"),
    s2 = c("a", "a", "b", "b")
  ))
  part <- subset(heterogeneous(fit), unit == "s1")
  expect_error(plot(part), class = "dynrqa_bad_input")
  expect_error(plot(subset(white_lines(fit), unit == "s1")),
    class = "dynrqa_bad_input"
  )
  expect_error(plot(subset(recurrence_trend(fit), unit == "s1")),
    class = "dynrqa_bad_input"
  )
  # the columns are enough for the state table
  expect_null(plot(subset(state_measures(fit), unit == "s1")))
})

test_that("the tables of continuous and paired fits draw without error", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  x <- c(1, 3, 2, 5, 4, 6, 2, 3, 1, 4, 5, 2, 6, 3, 4, 1, 2, 5, 3, 6)
  expect_null(plot(order_patterns(list(s1 = x, s2 = rev(x)))))
  expect_null(plot(suppressWarnings(false_neighbors(x, dim_max = 3))))
  fit <- rqa(list(s1 = x, s2 = rev(x)), radius = 1, theiler = 1)
  expect_null(plot(fit, style = "sequence"))
  expect_null(plot(bootstrapped(fit, measures = "DET", iter = 20, seed = 1)))
  pairs <- cross(c("a", "b", "b", "a", "a", "b"),
    y = c("b", "b", "a", "a", "b", "a")
  )
  expect_null(plot(pairs, style = "states"))
  expect_null(plot(anisotropy(pairs), measure = "points"))
})
