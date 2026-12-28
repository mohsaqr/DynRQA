# Audit regressions for synchrony networks and diagonal profiles.

# Two identical continuous members 1..10. Distances are |i - j|; a radius r
# keeps 10 + 2 * sum(10 - 1:r) of the 100 cells: r = 2 gives 44 %, r = 3
# gives 58 %, so target_rr = 50 calibrates to r = 3 and RR = 58 %.
twin <- data.frame(
  actor = rep(c("a", "b"), each = 10), t = rep(1:10, 2),
  v = rep(as.numeric(1:10), 2)
)

test_that("node RR uses the calibrated radius of the self-loop", {
  net <- sync_network(twin,
    actor = "actor", value = "v", order = "t",
    target_rr = 50, max_lag = 2, iter = 0
  )
  nodes <- summary(net, table = "nodes", digits = 10)
  expect_equal(nodes$RR, c(58, 58))
  self <- subset(summary(net, digits = 10), from == to)
  expect_equal(nodes$RR, self$chance)
  own <- summary(rqa(twin,
    actor = "actor", value = "v", order = "t",
    target_rr = 50
  ), digits = 10)
  expect_equal(nodes$RR, own$RR)
  style <- team_network(net)$meta$splot$defaults
  expect_equal(style$donut_fill, c(0.58, 0.58))
})

test_that("a peak with no overlap at any lag is undefined, lag included", {
  one <- data.frame(actor = c("a", "b"), t = 1, v = c("x", "x"))
  net <- sync_network(one,
    actor = "actor", action = "v", order = "t",
    max_lag = 2, iter = 0
  )
  s <- summary(net, digits = 10)
  expect_true(all(is.na(s$weight)))
  expect_true(all(is.na(s$lag)))
  expect_true(all(is.na(s$recurrence)))
  expect_equal(s$chance, rep(100, 4))
  tn <- team_network(net)
  expect_equal(nrow(tn$edges), 0L)
  expect_equal(tn$n_edges, 0L)
  expect_identical(
    utils::capture.output(print(tn)), "from to weight lag recurrence chance"
  )
  expect_true(all(is.na(tn$weights)))
  expect_equal(tn$team, "all")
  expect_length(tn$meta$splot$defaults$edge_color, 0L)
})

test_that("an undefined edge has no test and the others keep theirs", {
  one <- data.frame(actor = c("a", "b"), t = 1, v = c("x", "x"))
  # Edition 3: expect_warning() returns the condition, not the value.
  expect_warning(
    net <- sync_network(one,
      actor = "actor", action = "v", order = "t",
      max_lag = 2, iter = 10, seed = 1
    ),
    class = "dynrqa_short_for_surrogates"
  )
  s <- summary(net)
  expect_equal(nrow(s), 4L)
  expect_true(all(is.na(s$p)))
  expect_equal(s$surrogates, rep(0L, 4))
})

test_that("only undefined edges leave the drawable network", {
  # a = x y x y x y, b = x. b -> a at lag 2 pairs b[1] = x with a[3] = x:
  # recurrence 100 %, chance 3 / 6 = 50 %, excess 50. a -> b has no lag
  # with overlap (b has one position), nor has b -> b.
  d <- data.frame(
    actor = c(rep("a", 6), "b"), t = c(1:6, 1),
    v = c("x", "y", "x", "y", "x", "y", "x")
  )
  net <- sync_network(d,
    actor = "actor", action = "v", order = "t",
    max_lag = 2, iter = 0
  )
  s <- summary(net, digits = 10)
  ba <- subset(s, from == "b" & to == "a")
  expect_equal(ba$weight, 50)
  expect_equal(ba$lag, 2L)
  ab <- subset(s, from == "a" & to == "b")
  expect_true(is.na(ab$lag))
  tn <- team_network(net)
  expect_equal(tn$n_edges, 2L)
  shown <- utils::capture.output(print(tn))
  expect_length(shown, 3L)
  expect_match(shown[1L], "^ *from +to +weight +lag +recurrence +chance$")
  expect_true(any(grepl("^ *b +a +50[.]00 +2 ", shown)))
  expect_true(all(is.finite(tn$edges$weight)))
  expect_length(tn$meta$splot$defaults$edge_style, 2L)
  expect_true(is.na(tn$weights["a", "b"]))
  expect_equal(unname(tn$weights["b", "a"]), 50)
})

test_that(".peak ignores lags without overlap and is NA when none has", {
  expect_equal(
    DynRQA:::.peak(-1:1, c(NA, NA, NA)),
    c(lag = NA_real_, excess = NA_real_)
  )
  expect_equal(DynRQA:::.peak(-1:1, c(NA, 2, 2)), c(lag = 0, excess = 2))
  expect_equal(DynRQA:::.peak(-1:1, c(3, NA, 3)), c(lag = -1, excess = 3))
})

test_that("the null reduction and p-value skip undefined draws", {
  expect_equal(
    DynRQA:::.null_peaks(matrix(c(NA, 1, NA, 3), 2)),
    c(NA, 3)
  )
  expect_equal(
    DynRQA:::.surrogate_p(NA_real_, c(1, 2)),
    c(p = NA_real_, surrogates = 0)
  )
  # finite draws 2 and 0; one is >= 1: (1 + 1) / (2 + 1)
  expect_equal(
    DynRQA:::.surrogate_p(1, c(NA, 2, 0)),
    c(p = 2 / 3, surrogates = 2)
  )
})

test_that("the table reports the surrogates actually used", {
  x <- rep(c("a", "b", "c"), 4)
  y <- c("c", x[-12])
  # n = 12, max_lag = 2: shifts 3..9 -> 7 surrogates
  prof <- diagonal_profile(x, y = y, max_lag = 2, iter = 1000, seed = 1)
  expect_equal(summary(prof)$surrogates, 7)
  # n = 10, max_lag = 2: 5 shifts between members; 10! > 1000 shuffles
  net <- sync_network(twin,
    actor = "actor", value = "v", order = "t",
    target_rr = 50, max_lag = 2, iter = 1000, seed = 1
  )
  expect_equal(range(summary(net)$surrogates), c(5, 1000))
})
