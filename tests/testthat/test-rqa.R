# Hand-computed recurrence plots on tiny sequences test the formulas.

measures <- function(fit) {
  m <- summary(fit, digits = 10)
  keep <- c(
    "RR", "DET", "NRLINE", "maxL", "L", "ENTR", "rENTR", "LAM", "TT", "maxV"
  )
  unlist(m[keep])
}

test_that("auto-RQA of a b a b a matches the hand-computed plot", {
  # recurrent points: 3^2 (a) + 2^2 (b) = 13 of 25; diagonals of length
  # 5 (identity), 3, 3 (lag +-2) and 1, 1 (lag +-4); no vertical line >= 2
  m <- measures(rqa(c("a", "b", "a", "b", "a")))
  p <- c(2, 1) / 3
  expect_equal(m[["RR"]], 100 * 13 / 25)
  expect_equal(m[["DET"]], 100 * 11 / 13)
  expect_equal(m[["NRLINE"]], 3)
  expect_equal(m[["maxL"]], 5)
  expect_equal(m[["L"]], 11 / 3)
  expect_equal(m[["ENTR"]], -sum(p * log(p)))
  expect_equal(m[["rENTR"]], -sum(p * log(p)) / log(2))
  expect_equal(m[["LAM"]], 0)
  expect_true(is.na(m[["TT"]]) && is.na(m[["maxV"]]))
})

test_that("a Theiler window of 1 removes exactly the line of identity", {
  m <- measures(rqa(c("a", "b", "a", "b", "a"), theiler = 1))
  expect_equal(m[["RR"]], 100 * 8 / 25)
  expect_equal(m[["DET"]], 100 * 6 / 8)
  expect_equal(m[["NRLINE"]], 2)
  expect_equal(m[["maxL"]], 3)
  expect_equal(m[["ENTR"]], 0)
  expect_true(is.na(m[["rENTR"]]))
})

test_that("vertical lines are runs of repeated states", {
  # a a b b b: columns of a hold a run of 2, columns of b a run of 3
  m <- measures(rqa(c("a", "a", "b", "b", "b")))
  expect_equal(m[["LAM"]], 100)
  expect_equal(m[["TT"]], (2 * 2 + 3 * 3) / 5)
  expect_equal(m[["maxV"]], 3)
})

test_that("cross-RQA vertical lines run along y (rows), as in crqa", {
  # x = a b, y = a a: the column of x = a holds y-run a a (length 2)
  m <- measures(cross_rqa(c("a", "b"), y = c("a", "a")))
  expect_equal(m[["RR"]], 50)
  expect_equal(m[["LAM"]], 100)
  expect_equal(m[["TT"]], 2)
})

test_that("continuous recurrence uses distance <= radius", {
  # pairs within 0.5: (1,2), (3,4) both ways plus the 4 identity points
  m <- measures(rqa(c(0, 0.4, 1, 1.3), radius = 0.5))
  expect_equal(m[["RR"]], 50)
  expect_equal(m[["DET"]], 50)
  expect_equal(m[["NRLINE"]], 1)
  # the boundary is inclusive
  expect_equal(measures(rqa(c(0, 0.5), radius = 0.5))[["RR"]], 100)
})

test_that("categorical embedding compares runs of states", {
  # a b a b with embed 2: points ab, ba, ab -> 5 of 9 recur
  fit <- rqa(c("a", "b", "a", "b"), embed = 2)
  expect_equal(summary(fit)$n, 3L)
  expect_equal(measures(fit)[["RR"]], 100 * 5 / 9)
})

test_that("DET points equal l * sum(G_l^2) - (l - 1) * sum(G_(l+1)^2)", {
  # identity linking line counts to k-gram counts; holds for every l
  x <- c("a", "b", "b", "a", "b", "b", "b", "a", "a", "b", "a", "b", "b")
  kgram_sq <- function(k) {
    g <- table(vapply(
      seq_len(length(x) - k + 1L),
      function(i) paste(x[i:(i + k - 1L)], collapse = ""), ""
    ))
    sum(as.numeric(g)^2)
  }
  rec <- sum(table(x)^2)
  lapply(2:4, function(l) {
    m <- measures(rqa(x, min_diag = l))
    pts <- l * kgram_sq(l) - (l - 1) * kgram_sq(l + 1)
    expect_equal(m[["DET"]], 100 * pts / rec)
    expect_equal(m[["NRLINE"]], kgram_sq(l) - kgram_sq(l + 1))
  })
})

test_that("relabelling states does not change any measure", {
  x <- c("a", "b", "c", "a", "b", "b", "c", "a", "c", "c", "a")
  relabelled <- c(a = "z", b = "y", c = "x")[x]
  expect_equal(measures(rqa(x)), measures(rqa(unname(relabelled))))
})

test_that("cross RR is symmetric and equals sum p_x p_y", {
  x <- c("a", "b", "c", "a", "b", "b", "c", "a")
  y <- c("b", "b", "a", "c", "c", "a", "b", "a", "a")
  rr_xy <- measures(cross_rqa(x, y = y))[["RR"]]
  rr_yx <- measures(cross_rqa(y, y = x))[["RR"]]
  px <- table(factor(x, c("a", "b", "c"))) / length(x)
  py <- table(factor(y, c("a", "b", "c"))) / length(y)
  expect_equal(rr_xy, rr_yx)
  expect_equal(rr_xy, 100 * sum(px * py))
})

test_that("z-scored RQA is invariant to affine transformations", {
  x <- c(0.1, 0.5, 0.2, 0.9, 0.4, 0.45, 0.8, 0.3)
  a <- measures(rqa(x, radius = 0.4, normalize = "zscore", embed = 2))
  b <- measures(rqa(3 * x + 7, radius = 0.4, normalize = "zscore", embed = 2))
  expect_equal(a, b)
})

test_that("rescale = 'max' makes the radius relative to the largest distance", {
  x <- c(0.1, 0.5, 0.2, 0.9, 0.4, 0.45, 0.8, 0.3)
  expect_equal(
    measures(rqa(x, radius = 0.2, rescale = "max")),
    measures(rqa(10 * x, radius = 0.2, rescale = "max"))
  )
})

test_that("an internal NA recurs with nothing and ends lines", {
  m <- measures(rqa(c("a", "a", NA, "a", "a")))
  # a occurs 4 times -> 16 of 25 cells; NA cells never recur
  expect_equal(m[["RR"]], 100 * 16 / 25)
  expect_equal(summary(rqa(c("a", "a", NA, "a", "a")))$n, 5L)
})

test_that("multidimensional RQA recurs only when every variable recurs", {
  m <- cbind(p = c("a", "a", "b", "a"), q = c("x", "y", "x", "x"))
  fit <- md_rqa(m)
  # joint states ax, ay, bx, ax -> ax recurs at 1 and 4: 4 + 1 + 1 = 6 of 16
  expect_equal(measures(fit)[["RR"]], 100 * 6 / 16)
})

test_that("line_lengths() reports every run, marking the counted ones", {
  ll <- line_lengths(rqa(c("a", "b", "a", "b", "a")), type = "diagonal")
  expect_equal(ll$length, c(1L, 3L, 5L))
  expect_equal(ll$count, c(2L, 2L, 1L))
  expect_equal(ll$counted, c(FALSE, TRUE, TRUE))
})
