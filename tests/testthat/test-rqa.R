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
  m <- measures(cross(c("a", "b"), y = c("a", "a")))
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
  rr_xy <- measures(cross(x, y = y))[["RR"]]
  rr_yx <- measures(cross(y, y = x))[["RR"]]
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
  fit <- md(m)
  # joint states ax, ay, bx, ax -> ax recurs at 1 and 4: 4 + 1 + 1 = 6 of 16
  expect_equal(measures(fit)[["RR"]], 100 * 6 / 16)
})

test_that("line_lengths() reports every run, marking the counted ones", {
  ll <- line_lengths(rqa(c("a", "b", "a", "b", "a")), type = "diagonal")
  expect_equal(ll$length, c(1L, 3L, 5L))
  expect_equal(ll$count, c(2L, 2L, 1L))
  expect_equal(ll$counted, c(FALSE, TRUE, TRUE))
})

test_that("a tidy table prints its first n rows and keeps every row", {
  tab <- recurrence_times(rqa(list(
    a = c("x", "y", "x", "y", "z", "x"), b = c("x", "x", "y", "z", "z", "y"),
    c = c("z", "y", "x", "z", "y", "x"), d = c("y", "y", "x", "x", "z", "z")
  )))
  expect_identical(nrow(tab), 12L)
  # up to 20 rows are all printed: the column names and 12 rows
  whole <- utils::capture.output(returned <- print(tab))
  expect_identical(returned, tab)
  expect_length(whole, 13L)
  # a longer table shows its first 10 rows and says how many are left
  short <- utils::capture.output(print(rbind(tab, tab)))
  expect_length(short, 12L)
  expect_identical(
    short[12L], "# ... 14 more rows: print(x, n = Inf) shows them all."
  )
  expect_length(utils::capture.output(print(tab, n = Inf)), 13L)
  expect_length(utils::capture.output(print(tab, n = 12)), 13L)
  expect_length(utils::capture.output(print(tab, n = 3)), 5L)
  expect_error(print(tab, n = 0), class = "dynrqa_bad_input")
  expect_error(print(tab, n = NA_real_), class = "dynrqa_bad_input")
})

test_that("RATIO, DIV and VENTR of a a a b b match the hand-computed plot", {
  # recurrent points: 3^2 (a) + 2^2 (b) = 13 of 25, RR = 52.
  # diagonal lines of at least 2: the main one (5) and one of length 2 on
  # each side, 9 points: DET = 100 * 9 / 13.
  # vertical lines: three of length 3 and two of length 2.
  m <- summary(rqa(c("a", "a", "a", "b", "b")), digits = 10)
  expect_equal(m$RATIO, (100 * 9 / 13) / 52)
  expect_equal(m$DIV, 1 / 5)
  expect_equal(m$VENTR, -(0.4 * log(0.4) + 0.6 * log(0.6)))
})

test_that("VENTR and DIV are NA when there is no line to summarise", {
  m <- summary(rqa(c("a", "b", "c"), theiler = 1), digits = 10)
  expect_true(is.na(m$RATIO) && is.na(m$DIV) && is.na(m$VENTR))
})

test_that("white_lines counts the white runs of a b a a c by hand", {
  # a recurs at 1, 3, 4. The columns of a each have one white cell between
  # recurrences (row 2) and one touching the edge (row 5). The columns of b
  # and c have only white runs that touch an edge.
  dropped <- white_lines(rqa(c("a", "b", "a", "a", "c")), digits = 10)
  expect_identical(dropped$NWLINE, 3L)
  expect_equal(dropped$W, 1)
  expect_equal(dropped$WENTR, 0)
  # kept: a columns add row 5 (3 lines of 1); b has runs 1 and 3; c has 4
  kept <- white_lines(rqa(c("a", "b", "a", "a", "c")), border = "keep", digits = 10)
  expect_identical(kept$NWLINE, 9L)
  expect_equal(kept$W, (6 * 1 + 1 + 3 + 4) / 9)
  expect_identical(kept$maxW, 4L)
  # lengths: seven of 1, one of 3, one of 4
  p <- c(7, 1, 1) / 9
  expect_equal(kept$WENTR, -sum(p * log(p)))
})

test_that("white_lines is NA where a plot has no white line", {
  none <- white_lines(rqa(c("a", "a", "a")))
  expect_identical(none$NWLINE, 0L)
  expect_true(is.na(none$W) && is.na(none$maxW) && is.na(none$WENTR))
})

test_that("a Theiler window as wide as the plot leaves an empty plot", {
  # n = 3 and theiler = 3: every cell has |i - j| < 3, so nothing is left
  empty <- summary(rqa(c("a", "b", "a"), theiler = 3), digits = 10)
  expect_equal(empty$RR, 0)
  expect_identical(empty$NRLINE, 0L)
  expect_true(is.na(empty$DET) && is.na(empty$L) && is.na(empty$LAM))
  # one short unit does not stop the others
  both <- summary(
    rqa(list(long = rep(c("a", "b"), 10), short = c("a", "b", "a")), theiler = 3)
  )
  expect_identical(both$unit, c("long", "short"))
  expect_true(both$RR[1] > 0 && both$RR[2] == 0)
})

test_that("a pair exactly at the radius recurs whatever the unit", {
  # 0, 0.2, 0.9, 1.1: four cells at distance 0 and four at 0.2 (the pairs
  # 0-0.2 and 0.9-1.1, both ways), so radius 0.2 gives 8 of 16 cells.
  # 1.1 - 0.9 is stored as slightly more than 0.2.
  x <- c(0, 0.2, 0.9, 1.1)
  expect_equal(summary(rqa(x, radius = 0.2), digits = 10)$RR, 50)
  expect_equal(summary(rqa(10 * x, radius = 2), digits = 10)$RR, 50)
  # 30% of 16 cells needs 5: the radius is 0.2 and both tied pairs recur
  target <- summary(rqa(x, target_rr = 30), digits = 10)
  expect_equal(target$radius, 0.2)
  expect_equal(target$RR, 50)
  expect_equal(summary(radius(x, target = 30), digits = 10)$RR, 50)
  # a pair clearly beyond the radius does not recur
  expect_equal(summary(rqa(x, radius = 0.19), digits = 10)$RR, 25)
})
