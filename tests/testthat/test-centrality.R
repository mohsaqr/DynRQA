test_that("betweenness and closeness of a path of three nodes", {
  # 0, 1, 2 with radius 1: links 0-1 and 1-2, a path with 1 in the middle.
  nodes <- recurrence_nodes(
    recurrence_network(rqa(c(0, 1, 2), radius = 1)),
    digits = 10
  )
  expect_equal(nodes$betweenness, c(0, 1, 0))
  # ends reach two nodes at distances 1 and 2; the middle reaches two at 1
  expect_equal(nodes$closeness, c(2 / 3, 1, 2 / 3))
})

test_that("a shortest path that can go two ways is split equally", {
  # 0, 1, 1, 2 with radius 1: both middle nodes join the two ends, and each
  # carries half of the single end-to-end path.
  nodes <- recurrence_nodes(
    recurrence_network(rqa(c(0, 1, 1, 2), radius = 1)),
    digits = 10
  )
  expect_equal(nodes$betweenness, c(0, 0.5, 0.5, 0))
})

test_that("an isolated node has no closeness", {
  nodes <- recurrence_nodes(
    recurrence_network(rqa(c(0, 1, 50), radius = 1)),
    digits = 10
  )
  expect_true(is.na(nodes$closeness[3]))
  expect_equal(nodes$closeness[1:2], c(1, 1))
})
