x <- rep(c("a", "b", "c"), 4)
y <- c("c", x[-12]) # y repeats x one step later

test_that("the diagonal profile finds a one-step echo", {
  prof <- diagonal_profile(x, y = y, max_lag = 2, iter = 0)
  lr <- lag_recurrence(prof, digits = 10)
  expect_equal(lr$recurrence[lr$lag == 1], 100)
  expect_equal(unique(lr$chance), 100 / 3)
  s <- summary(prof)
  expect_equal(s$peak_lag, 1L)
  expect_equal(s$leader, "x")
})

test_that("surrogates are enumerated exactly when few are admissible", {
  # n = 12, max_lag = 2: shifts 3..9 are admissible -> 7 surrogates
  s <- summary(diagonal_profile(x, y = y, max_lag = 2, iter = 1000, seed = 1))
  expect_equal(s$surrogates, 7L)
  expect_gte(s$p, 1 / 8)
})

test_that("small shuffle sets are fully enumerated", {
  perms <- DynRQA:::.all_permutations(4)
  expect_equal(nrow(perms), 24L)
  expect_equal(nrow(unique(perms)), 24L)
  expect_equal(perms[1, ], 1:4)
})

test_that("sync_network keeps self-loops and recovers the leader", {
  d <- data.frame(
    actor = rep(c("A", "B"), each = 12), act = c(x, y),
    stringsAsFactors = FALSE
  )
  net <- sync_network(d,
    actor = "actor", action = "act", max_lag = 1, iter = 0
  )
  s <- summary(net, digits = 10)
  expect_equal(nrow(s), 4L)
  expect_true(all(c("A", "B") %in% s$from[s$from == s$to]))
  ab <- subset(s, from == "A" & to == "B")
  expect_equal(ab$weight, 100 - 100 / 3)
  expect_equal(ab$lag, 1L)
})

test_that("a seed makes surrogates reproducible and restores the RNG", {
  d <- data.frame(
    actor = rep(c("A", "B"), each = 12), act = c(x, rev(x)),
    stringsAsFactors = FALSE
  )
  set.seed(99)
  before <- .Random.seed
  a <- summary(sync_network(d,
    actor = "actor", action = "act", max_lag = 2,
    iter = 50, seed = 7
  ))
  expect_identical(.Random.seed, before)
  b <- summary(sync_network(d,
    actor = "actor", action = "act", max_lag = 2,
    iter = 50, seed = 7
  ))
  expect_identical(a, b)
})

test_that("node RR is each member's own auto-RQA recurrence rate", {
  d <- data.frame(actor = rep(c("A", "B"), each = 12), act = c(x, y),
                  stringsAsFactors = FALSE)
  net <- sync_network(d, actor = "actor", action = "act", max_lag = 1,
                      iter = 0)
  nodes <- summary(net, table = "nodes", digits = 10)
  own <- summary(rqa(d, actor = "actor", action = "act"), digits = 10)
  expect_equal(nodes$RR, own$RR)
  style <- team_network(net)$meta$splot$defaults
  expect_equal(style$donut_fill, own$RR / 100)
  expect_equal(length(style$edge_color), 4L)
})
