skip_on_cran()

wave <- c(3, 7, 4, 9, 2, 8, 5, 10, 1, 6, 12, 11, 15, 13, 14, 16, 20)

test_that("the fourier surrogate keeps the amplitudes and the mean", {
  s <- .rotate_phases(wave, c(0.3, 1.1, 2.5, 4.0, 0.7, 5.9, 3.3, 1.9))
  expect_equal(Mod(stats::fft(s)), Mod(stats::fft(wave)))
  expect_equal(mean(s), mean(wave))
  expect_false(isTRUE(all.equal(s, wave)))
})

test_that("a quarter turn of the one free phase shifts a four-point wave", {
  # 1 0 -1 0 is a single cosine; turning its phase by pi / 2 makes it a sine
  expect_equal(.rotate_phases(c(1, 0, -1, 0), pi / 2), c(0, -1, 0, 1))
})

test_that("zero rotation returns the series", {
  expect_equal(.rotate_phases(wave, rep(0, 8)), wave)
  even <- wave[-1]
  expect_equal(.rotate_phases(even, rep(0, 7)), even)
})

test_that("aaft and iaaft keep exactly the values of the series", {
  set.seed(1)
  a <- .aaft_surrogate(wave, stats::rnorm(17), .random_phases(17))
  i <- .iaaft_surrogate(wave, wave[sample.int(17)])
  expect_identical(sort(a), sort(wave))
  expect_identical(sort(as.numeric(i)), sort(wave))
  expect_true(attr(i, "converged"))
})

test_that("surrogate_rqa runs the Fourier methods reproducibly", {
  fit <- rqa(wave, radius = 3)
  one <- summary(surrogate_rqa(fit, method = "iaaft", iter = 19, seed = 4))
  two <- summary(surrogate_rqa(fit, method = "iaaft", iter = 19, seed = 4))
  expect_identical(one, two)
  expect_identical(unique(one$surrogates), 19L)
})

test_that("the three Fourier methods give surrogates that differ", {
  # DET, not RR: without embedding the recurrence rate depends only on the
  # values, which AAFT and IAAFT keep exactly
  fit <- rqa(wave, radius = 3)
  spread <- vapply(c("fourier", "aaft", "iaaft"), \(m) {
    null <- summary(
      surrogate_rqa(fit, method = m, iter = 19, seed = 4), measures = "DET"
    )
    null$surrogate_sd
  }, numeric(1))
  expect_true(all(spread > 0))
})

test_that("the Fourier methods refuse categorical data and missing values", {
  expect_error(
    surrogate_rqa(rqa(c("a", "b", "a", "b", "a")), method = "fourier"),
    class = "dynrqa_bad_surrogate"
  )
  expect_error(
    surrogate_rqa(rqa(c(1, 2, NA, 4, 5, 6), radius = 1), method = "aaft"),
    class = "dynrqa_bad_surrogate"
  )
})
