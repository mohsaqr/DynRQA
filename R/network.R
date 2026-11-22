#' Recurrence networks
#'
#' @description
#' A recurrence network represents a recurrence plot as an undirected
#' network. The time points are the nodes, and two time points are linked
#' when they recur. The measures of the network characterize the geometry
#' of the reconstructed state space, such as how densely and how evenly
#' its regions are visited (Marwan et al. 2009; Donner et al. 2010).
#'
#' `recurrence_network()` computes the network measures of each unit of a
#' continuous result. The result provides the measures of the whole
#' network through `summary()`, and the measures of every time point are
#' returned by [recurrence_nodes()].
#'
#' @details
#' In a recurrence network a point is not linked to itself, so that the
#' adjacency matrix is the recurrence matrix minus the identity. The
#' network measures are defined without self-loops, and this analysis
#' therefore excludes the line of identity, which the other analyses of
#' the package keep. A Theiler window used in the analysis also removes
#' the corresponding links.
#'
#' The analysis applies to continuous data. With categorical data, exact
#' matching links every pair of equal states. The network then consists of
#' disjoint cliques, one per state, and its measures restate the
#' frequencies of the states.
#'
#' @param x A continuous result of [rqa()], [md_rqa()] or [joint_rqa()].
#'   For the methods: a `dynrqa_network` result.
#' @param object A `dynrqa_network` result.
#' @param unit For `plot()`: the unit to draw, given as a label from the
#'   `unit` column or as its row number. Default: the first.
#' @param measure For `plot()`: the node measure drawn along time,
#'   `"local_clustering"` (default), `"degree"`, `"betweenness"` or
#'   `"closeness"`.
#' @param digits Number of decimals shown. Default 2.
#' @param ... Not used.
#'
#' @return An object of class `dynrqa_network`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`, one row per
#'   unit, with the unit columns of the result and
#'   \describe{
#'     \item{`nodes`}{integer: the number of time points.}
#'     \item{`links`}{integer: the number of links.}
#'     \item{`density`}{numeric: the share of possible links present, which
#'       is the recurrence rate without the line of identity, as a
#'       fraction.}
#'     \item{`transitivity`}{numeric: three times the number of triangles
#'       over the number of connected triples. It is `NA` without a
#'       connected triple.}
#'     \item{`clustering`}{numeric: the mean local clustering coefficient,
#'       nodes with fewer than two neighbours counting as 0 (Watts &
#'       Strogatz 1998).}
#'     \item{`path_length`}{numeric: the mean shortest-path length over the
#'       connected pairs of nodes. It is `NA` without a link.}
#'     \item{`assortativity`}{numeric: the correlation of the degrees at
#'       the two ends of the links (Newman 2002). It is `NA` without a
#'       link or when the degrees do not vary.}
#'     \item{`components`}{integer: the number of connected components.}
#'   }
#'
#'   `print()` returns `x` invisibly. `plot()` draws one node measure of
#'   one unit along time and returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_bad_input`}{`x` is categorical, or is not a result of
#'     one of the three analyses named above.}
#'   \item{`dynrqa_nothing_to_plot`}{No node of the unit has a defined
#'     value of the measure asked for.}
#' }
#'
#' @references
#' Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
#' Recurrence networks: A novel paradigm for nonlinear time series
#' analysis. *New Journal of Physics, 12*(3), 033025.
#' \doi{10.1088/1367-2630/12/3/033025}
#'
#' Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
#' Complex network approach for recurrence analysis of time series.
#' *Physics Letters A, 373*(46), 4246-4254.
#' \doi{10.1016/j.physleta.2009.09.042}
#'
#' Newman, M. E. J. (2002). Assortative mixing in networks. *Physical Review
#' Letters, 89*(20), 208701. \doi{10.1103/PhysRevLett.89.208701}
#'
#' Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
#' "small-world" networks. *Nature, 393*(6684), 440-442.
#' \doi{10.1038/30918}
#'
#' @seealso [recurrence_nodes()] for the measures of every time point.
#'   [rqa()] and [choose_radius()] for the plot the network is read from.
#'
#' @examples
#' sun <- rqa(sunspot.year,
#'   target_rr = 5, embed = 2, delay = 3,
#'   normalize = "zscore"
#' )
#' net <- recurrence_network(sun)
#' net
#' plot(net)
#' @export
recurrence_network <- function(x) {
  .check(
    inherits(x, "dynrqa") && x$kind %in% c("auto", "md", "joint"),
    "`x` must be a result of rqa(), md_rqa() or joint_rqa().",
    class = "dynrqa_bad_input"
  )
  .check(x$settings$type == "continuous",
    paste(
      "Categorical recurrence networks are disjoint cliques of equal states;",
      "use a continuous result."
    ),
    class = "dynrqa_bad_input"
  )
  per_unit <- lapply(seq_along(x$pairs), \(u) {
    pp <- x$pairs[[u]]
    s <- x$settings
    s$scale <- s$scales[u]
    s$radius <- s$radii[u]
    adj <- .rp_matrix(pp$px, pp$py, s)
    diag(adj) <- FALSE
    .network_measures(adj)
  })
  global <- cbind(x$units,
    do.call(rbind, lapply(per_unit, `[[`, "global")),
    row.names = NULL
  )
  local <- do.call(rbind, Map(\(m, u) {
    cbind(x$units[u, , drop = FALSE], m$local, row.names = NULL)
  }, per_unit, seq_along(per_unit)))
  rownames(local) <- NULL
  structure(
    list(
      global = global, local = local, kind = x$kind,
      settings = x$settings, call = match.call()
    ),
    class = "dynrqa_network"
  )
}

# Measures of an undirected network given as a symmetric logical adjacency
# matrix without self-loops.
.network_measures <- function(adj) {
  n <- nrow(adj)
  a <- adj * 1
  degree <- rowSums(a)
  triangles <- rowSums(a * (a %*% a)) / 2
  pairs <- degree * (degree - 1) / 2
  local_clustering <- ifelse(degree >= 2, triangles / pairs, NA_real_)
  links <- sum(a) / 2
  central <- .centralities(a)
  list(
    global = data.frame(
      nodes = n, links = as.integer(links),
      density = if (n > 1L) 2 * links / (n * (n - 1)) else NA_real_,
      transitivity = if (sum(pairs) > 0) {
        sum(triangles) / sum(pairs)
      } else {
        NA_real_
      },
      clustering = mean(ifelse(is.na(local_clustering), 0, local_clustering)),
      path_length = central$path_length,
      assortativity = .assortativity(adj, degree),
      components = central$components
    ),
    local = data.frame(
      node = seq_len(n), degree = as.integer(degree),
      local_clustering = local_clustering,
      betweenness = central$betweenness, closeness = central$closeness
    )
  )
}

# Betweenness and closeness of every node of an undirected, unweighted
# network (numeric 0/1 adjacency matrix `a`), by Brandes' (2001) algorithm.
# From each source the shortest paths are counted level by level, then the
# dependencies are added up from the farthest level back. Both passes need
# the level before, so they are sequential loops with a data-dependent
# length: the justified exception to the no-loop rule.
# - betweenness: the number of shortest paths through a node, a path that
#   can go several ways being split equally (Freeman 1977); each pair of end
#   points counts once.
# - closeness: the number of nodes a node can reach divided by the sum of
#   its distances to them (the inverse mean distance within its component);
#   NA for an isolated node.
.centralities <- function(a) {
  n <- nrow(a)
  per_source <- vapply(seq_len(n), \(src) {
    sigma <- numeric(n)
    sigma[src] <- 1
    level_of <- rep(NA_integer_, n)
    level_of[src] <- 0L
    levels <- list(src)
    # Path counts grow exponentially along a long chain of layers, so each
    # level is divided by its largest count. Only ratios between adjacent
    # levels are used below, and `scale` puts the divisor back.
    scale <- 1
    repeat {
      frontier <- levels[[length(levels)]]
      ways <- as.vector(a[, frontier, drop = FALSE] %*% sigma[frontier])
      # reached = linked to the frontier, whatever the size of its count
      linked <- rowSums(a[, frontier, drop = FALSE]) > 0
      nxt <- which(linked & is.na(level_of))
      if (length(nxt) == 0L) break
      biggest <- max(ways[nxt])
      # a count that is negligible beside the largest of its level can
      # round to zero; the smallest positive number keeps the node on paths
      sigma[nxt] <- pmax(ways[nxt] / biggest, .Machine$double.xmin)
      scale <- c(scale, biggest)
      level_of[nxt] <- length(levels)
      levels[[length(levels) + 1L]] <- nxt
    }
    delta <- numeric(n)
    for (k in rev(seq_along(levels))[-length(levels)]) {
      cur <- levels[[k]]
      prev <- levels[[k - 1L]]
      share <- (1 + delta[cur]) / (sigma[cur] * scale[k])
      delta[prev] <- delta[prev] +
        sigma[prev] * as.vector(a[prev, cur, drop = FALSE] %*% share)
    }
    delta[src] <- 0
    reached <- sum(!is.na(level_of)) - 1L
    # after the node's dependencies: the sum of its distances, how many
    # nodes it reaches, and the first node of its component
    c(delta, sum(level_of, na.rm = TRUE), reached, which(!is.na(level_of))[1L])
  }, numeric(n + 3L))
  total <- per_source[n + 1L, ]
  reached <- per_source[n + 2L, ]
  list(
    betweenness = rowSums(per_source[seq_len(n), , drop = FALSE]) / 2,
    closeness = ifelse(reached > 0, reached / total, NA_real_),
    # mean shortest path over connected pairs; NA without a link
    path_length = if (sum(reached) > 0) sum(total) / sum(reached) else NA_real_,
    components = length(unique(per_source[n + 3L, ]))
  )
}

# Degree assortativity (Newman 2002): the Pearson correlation of the
# degrees at the two ends of every link, counted in both directions.
.assortativity <- function(adj, degree) {
  ends <- which(adj, arr.ind = TRUE)
  if (nrow(ends) == 0L) {
    return(NA_real_)
  }
  j <- degree[ends[, 1L]]
  k <- degree[ends[, 2L]]
  spread <- stats::var(j)
  if (!isTRUE(spread > 0)) {
    return(NA_real_)
  }
  stats::cor(j, k)
}

#' @rdname recurrence_network
#' @export
print.dynrqa_network <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    paste0(
      "Recurrence networks of %s, %d unit%s ",
      "(links: recurrences without self-loops)\n"
    ),
    .kind_label(x$kind), nrow(x$global),
    if (nrow(x$global) == 1L) "" else "s"
  ))
  .print_preview(.tidy_table(x$global, digits), digits, "summary()")
  invisible(x)
}

#' @rdname recurrence_network
#' @export
summary.dynrqa_network <- function(object, digits = 2L, ...) {
  .tidy_table(object$global, digits)
}

#' @rdname recurrence_network
#' @export
plot.dynrqa_network <- function(x, unit = NULL,
                                measure = c(
                                  "local_clustering", "degree", "betweenness",
                                  "closeness"
                                ),
                                ...) {
  measure <- match.arg(measure)
  idx <- .match_unit(x$global$unit, unit)
  label <- x$global$unit[idx]
  nodes <- x$local[x$local$unit == label, , drop = FALSE]
  .check(any(is.finite(nodes[[measure]])),
    sprintf(
      "No node of %s has a defined %s to draw.", sQuote(label, FALSE),
      gsub("_", " ", measure)
    ),
    class = "dynrqa_nothing_to_plot"
  )
  .plot_trajectories(
    stats::setNames(list(nodes[c("node", measure)]), label),
    measure = gsub("_", " ", measure), xlab = "time point (node)",
    main = sprintf(
      "Recurrence network of %s: %s", label,
      gsub("_", " ", measure)
    )
  )
  invisible(NULL)
}

#' Node measures of recurrence networks
#'
#' @description
#' In a recurrence network every time point is a node, so that the
#' measures of a node can be followed along time. Their course indicates
#' where the dynamics of the series change (Marwan et al. 2009; Donner et
#' al. 2010).
#'
#' `recurrence_nodes()` returns the degree, the local clustering
#' coefficient, the betweenness and the closeness of every time point
#' behind a [recurrence_network()] result.
#'
#' @details
#' Betweenness is the number of shortest paths between other nodes that
#' pass through the node (Freeman 1977). A path that can take several
#' routes is divided equally among them, and each pair of end points is
#' counted once. This is the unnormalized betweenness of the igraph
#' package. It is computed with the algorithm of Brandes (2001).
#'
#' Closeness is the number of nodes that the node can reach, divided by
#' the sum of its distances to them. It is therefore computed within the
#' component of the node, as the normalized closeness of igraph is.
#'
#' @param x A `dynrqa_network` result.
#' @param unit Optional. Unit labels or row numbers. Default `NULL`, every
#'   unit.
#' @param digits Number of decimals in the returned table. Default 2.
#'
#' @return A data frame of class `dynrqa_table`, one row per unit and time
#'   point, with the unit columns of the result and
#'   \describe{
#'     \item{`node`}{integer: the time point.}
#'     \item{`degree`}{integer: the number of time points it recurs with.}
#'     \item{`local_clustering`}{numeric: the share of pairs of its
#'       neighbours that are linked. It is `NA` for a node with fewer than
#'       two neighbours.}
#'     \item{`betweenness`}{numeric: see *Details*.}
#'     \item{`closeness`}{numeric: see *Details*. It is `NA` for a node
#'       without a link.}
#'   }
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_unknown_unit`}{A unit does not exist.}
#' }
#'
#' @references
#' Brandes, U. (2001). A faster algorithm for betweenness centrality.
#' *Journal of Mathematical Sociology, 25*(2), 163-177.
#' \doi{10.1080/0022250X.2001.9990249}
#'
#' Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
#' Recurrence networks: A novel paradigm for nonlinear time series
#' analysis. *New Journal of Physics, 12*(3), 033025.
#' \doi{10.1088/1367-2630/12/3/033025}
#'
#' Freeman, L. C. (1977). A set of measures of centrality based on
#' betweenness. *Sociometry, 40*(1), 35-41. \doi{10.2307/3033543}
#'
#' Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
#' Complex network approach for recurrence analysis of time series.
#' *Physics Letters A, 373*(46), 4246-4254.
#' \doi{10.1016/j.physleta.2009.09.042}
#'
#' @seealso [recurrence_network()] for the measures of the whole network.
#'
#' @examples
#' sun <- rqa(sunspot.year,
#'   target_rr = 5, embed = 2, delay = 3,
#'   normalize = "zscore"
#' )
#' net <- recurrence_network(sun)
#' recurrence_nodes(net)
#' @export
recurrence_nodes <- function(x, unit = NULL, digits = 2L) {
  .check(
    inherits(x, "dynrqa_network"),
    "`x` must be a result of recurrence_network()."
  )
  nodes <- x$local
  if (!is.null(unit)) {
    idx <- vapply(unit, \(u) .match_unit(x$global$unit, u), integer(1))
    nodes <- nodes[nodes$unit %in% x$global$unit[idx], , drop = FALSE]
  }
  .tidy_table(nodes, digits)
}
