#' Recurrence Networks
#'
#' `recurrence_network()` reads the recurrence plot of each unit of a
#' continuous [rqa()], [md_rqa()] or [joint_rqa()] result as an undirected
#' network: time points are nodes, and two time points are linked when they
#' recur (Marwan et al. 2009; Donner et al. 2010). Following that
#' definition, a point is not linked to itself: the adjacency matrix is the
#' recurrence matrix minus the identity. This is the one place where DynRQA
#' leaves out the line of identity, because the network measures are defined
#' without self-loops. A Theiler window used in the analysis also removes
#' its links.
#'
#' The network measures describe the geometry of the reconstructed state
#' space:
#' - `density`: the share of possible links present (the recurrence rate
#'   without the line of identity);
#' - `transitivity`: three times the number of triangles over the number of
#'   connected triples;
#' - `clustering`: the mean local clustering coefficient, nodes with fewer
#'   than two neighbours counting as 0 (Watts & Strogatz 1998);
#' - `path_length`: the mean shortest-path length over connected pairs;
#' - `assortativity`: the degree correlation across links (Newman 2002);
#' - `components`: the number of connected components.
#'
#' Categorical recurrence networks are not offered: exact matching links
#' every pair of equal states, so the network is a set of disjoint cliques,
#' one per state, and its measures restate the state frequencies.
#'
#' @param x For `recurrence_network()`: a continuous `dynrqa` result from
#'   [rqa()], [md_rqa()] or [joint_rqa()]. For the methods: a
#'   `dynrqa_network` result.
#' @param object A `dynrqa_network` result.
#' @param unit For `plot()`: the unit to draw (label or row number).
#'   Default: the first.
#' @param measure For `plot()`: `"local_clustering"` (default) or
#'   `"degree"`, drawn along time.
#' @param digits Decimals shown (default 2).
#' @param ... Ignored.
#'
#' @return An object of class `dynrqa_network`.
#'   - `summary()` returns a data frame of class `dynrqa_table` with one row
#'     per unit: the unit columns, `nodes`, `links`, `density`,
#'     `transitivity`, `clustering`, `path_length`, `assortativity` and
#'     `components`.
#'   - [recurrence_nodes()] returns the degree and local clustering of every
#'     time point.
#'   - `print()` returns `x` invisibly; `plot()` draws one node measure of
#'     one unit along time and returns `NULL` invisibly.
#'
#' @references
#' Marwan, N., Donges, J. F., Zou, Y., Donner, R. V., & Kurths, J. (2009).
#' Complex network approach for recurrence analysis of time series.
#' *Physics Letters A, 373*(46), 4246-4254.
#'
#' Donner, R. V., Zou, Y., Donges, J. F., Marwan, N., & Kurths, J. (2010).
#' Recurrence networks: A novel paradigm for nonlinear time series
#' analysis. *New Journal of Physics, 12*(3), 033025.
#'
#' Watts, D. J., & Strogatz, S. H. (1998). Collective dynamics of
#' "small-world" networks. *Nature, 393*(6684), 440-442.
#'
#' Newman, M. E. J. (2002). Assortative mixing in networks. *Physical Review
#' Letters, 89*(20), 208701.
#'
#' @seealso [recurrence_nodes()], [rqa()], [choose_radius()]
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
  paths <- .path_lengths(adj)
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
      path_length = paths$mean,
      assortativity = .assortativity(adj, degree),
      components = paths$components
    ),
    local = data.frame(
      node = seq_len(n), degree = as.integer(degree),
      local_clustering = local_clustering
    )
  )
}

# Mean shortest-path length over connected pairs and the number of
# connected components, by breadth-first search from every node. BFS
# advances level by level until the frontier is empty: a sequential loop
# with a data-dependent stop (a justified exception to the no-loop rule).
.path_lengths <- function(adj) {
  n <- nrow(adj)
  neighbours <- lapply(seq_len(n), \(i) which(adj[i, ]))
  per_source <- vapply(seq_len(n), \(src) {
    seen <- logical(n)
    seen[src] <- TRUE
    frontier <- src
    level <- 0L
    total <- 0
    reached <- 0
    repeat {
      nxt <- unique(unlist(neighbours[frontier], use.names = FALSE))
      nxt <- nxt[!seen[nxt]]
      if (length(nxt) == 0L) break
      level <- level + 1L
      seen[nxt] <- TRUE
      total <- total + level * length(nxt)
      reached <- reached + length(nxt)
      frontier <- nxt
    }
    c(total, reached, min(which(seen)))
  }, numeric(3))
  connected_pairs <- sum(per_source[2L, ])
  list(
    mean = if (connected_pairs > 0) {
      sum(per_source[1L, ]) / connected_pairs
    } else {
      NA_real_
    },
    components = length(unique(per_source[3L, ]))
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
                                measure = c("local_clustering", "degree"),
                                ...) {
  measure <- match.arg(measure)
  idx <- .match_unit(x$global$unit, unit)
  label <- x$global$unit[idx]
  nodes <- x$local[x$local$unit == label, , drop = FALSE]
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

#' Node Measures of Recurrence Networks
#'
#' Returns the degree and local clustering coefficient of every time point
#' (node) behind a [recurrence_network()] result. Along time, they show
#' where the dynamics change (Marwan et al. 2009).
#'
#' @param x A `dynrqa_network` result.
#' @param unit `NULL` (all units), or unit labels or row numbers.
#' @param digits Decimals (default 2).
#'
#' @return A data frame of class `dynrqa_table`: the unit columns, `node`
#'   (the time point), `degree` and `local_clustering` (`NA` for nodes with
#'   fewer than two neighbours).
#'
#' @examples
#' sun <- rqa(sunspot.year,
#'   target_rr = 5, embed = 2, delay = 3,
#'   normalize = "zscore"
#' )
#' recurrence_nodes(recurrence_network(sun))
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
