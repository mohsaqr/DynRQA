#' Team Synchrony Networks From Lagged Recurrence
#'
#' `sync_network()` builds one directed network per team. The edge from
#' member `i` to member `j` measures how much more often `j` repeats `i`
#' within `1..max_lag` steps than chance: its weight is the largest excess
#' recurrence over those lags (percentage points; see [diagonal_profile()]),
#' and `lag` is the lag where it occurs. The self-loop `i -> i` is the same
#' quantity for a member repeating their own earlier states; it is kept, as
#' every diagonal is.
#'
#' With `iter > 0` each edge is tested against surrogates that keep the
#' recurrence rate unchanged: for `i -> j`, `j`'s sequence is circularly
#' shifted by more than `max_lag` steps (each member keeps their own
#' structure, the alignment between them is broken); for a self-loop, the
#' sequence is shuffled (no sequential structure). p-values are adjusted
#' with Benjamini-Hochberg within each team.
#'
#' Position `i` of each member's sequence is treated as the same step.
#' Without `team`, all sequences form one network.
#'
#' @inheritParams diagonal_profile
#' @param max_lag Largest lag in steps (default 5).
#' @param x,object A `dynrqa_sync` result.
#' @param team For `sync_network()`: column name of the team identifier. For
#'   `plot()`: the team to draw (a team label or its position). Default: the
#'   first.
#' @param type Data type for `sync_network()` (see [rqa()]). For `plot()`:
#'   `"network"` (drawn with `cograph::splot()`, which needs the cograph
#'   package; extra arguments in `...` go to `splot()` and override the house
#'   style) or `"heatmap"` (base graphics, values printed in the cells).
#'   The network view uses the DynRQA house style described in
#'   [team_network()]; a key under the plot explains it.
#'
#' @param table For `summary()`: `"edges"` (one row per directed edge) or
#'   `"nodes"` (one row per member: `team`, `member`, `n` and `RR`, the
#'   member's own recurrence rate in percent).
#'
#' @return An object of class `dynrqa_sync`.
#'   - `summary()` returns a data frame of class `dynrqa_table`. With
#'     `table = "nodes"`: one row per member. By default, one row per
#'     directed edge: `team` (when given), `from`, `to`, `weight` (excess
#'     recurrence at the best lag, percentage points), `lag`, `recurrence`
#'     and `chance` (percent), and, with `iter > 0`, `surrogates` (the
#'     number used; all admissible ones when there are at most `iter`), `p`
#'     and `p_adjusted`.
#'   - [team_network()] returns one team's network as a `cograph_network`
#'     that carries the RQA style.
#'   - `print()` returns `x` invisibly; `plot()` draws one team and returns
#'     `NULL` invisibly.
#'
#' @references
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA) - a tutorial in R. *Frontiers in Psychology, 9*, 2232.
#'
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B, 57*(1), 289-300.
#'
#' @seealso [diagonal_profile()], [cross_rqa()]
#'
#' @examples
#' teams <- subset(group_regulation_long, Group <= 2)
#' sync <- sync_network(teams,
#'   actor = "Actor", action = "Action",
#'   time = "Time", team = "Group", max_lag = 3,
#'   iter = 200, seed = 1
#' )
#' sync
#' plot(sync, team = "1", type = "heatmap")
#' if (requireNamespace("cograph", quietly = TRUE)) {
#'   plot(sync, team = "1")
#' }
#' @export
sync_network <- function(data, actor = NULL, action = NULL, value = NULL,
                         time = NULL,
                         session = NULL, order = NULL, team = NULL,
                         time_threshold = 900,
                         type = c("auto", "categorical", "continuous"),
                         radius = NULL, target_rr = NULL,
                         embed = 1L, delay = 1L,
                         normalize = c("none", "unit", "zscore"),
                         rescale = c("none", "mean", "max"),
                         metric = c("euclidean", "maximum", "manhattan"),
                         max_lag = 5L, iter = 1000L, seed = NULL) {
  type <- match.arg(type)
  normalize <- match.arg(normalize)
  rescale <- match.arg(rescale)
  metric <- match.arg(metric)
  action <- .action_arg(action, value)
  .check(.is_count(max_lag), "`max_lag` must be a single integer >= 1.")
  max_lag <- as.integer(max_lag)
  iter <- .check_iter(iter)
  input <- .resolve_sequences(data,
    actor = actor, action = action,
    time = time, session = session, order = order,
    team = team, time_threshold = time_threshold
  )
  settings <- .rqa_settings(
    .resolve_type(input$seqs, type), radius, embed,
    delay, normalize, rescale, metric, 2L, 2L, 0L, target_rr
  )
  units <- input$units
  team_key <- if ("team" %in% names(units)) {
    units$team
  } else {
    rep("all", nrow(units))
  }
  team_f <- factor(team_key, levels = unique(team_key))
  by_team <- split(seq_len(nrow(units)), team_f)
  lags <- seq_len(max_lag)

  per_team <- .with_seed(seed, Map(\(ix, tm) {
    p <- .prepare_set(
      input$seqs[ix], units$unit[ix], settings$type,
      settings$embed, settings$delay, settings$normalize
    )
    grid <- expand.grid(to = seq_along(ix), from = seq_along(ix))
    rows <- lapply(seq_len(nrow(grid)), \(r) {
      a <- grid$from[r]
      b <- grid$to[r]
      s <- .pair_settings(p[[a]], p[[b]], settings)
      rec <- .lag_rec(p[[a]], p[[b]], lags, s)
      chance <- .overall_rec(p[[a]], p[[b]], s)
      peak <- .peak(lags, rec - chance)
      test <- if (iter > 0L) {
        idx <- .surrogate_index(
          p[[b]]$n, iter, max_lag,
          if (a == b) "shuffle" else "shift"
        )
        null <- if (is.null(idx)) {
          NULL
        } else {
          apply(.lag_rec_surrogate(p[[a]], p[[b]], lags, s, idx) - chance,
            1L, max,
            na.rm = TRUE
          )
        }
        .surrogate_p(peak[["excess"]], null)
      } else {
        c(p = NA_real_, surrogates = 0)
      }
      data.frame(
        from = units$unit[ix[a]], to = units$unit[ix[b]],
        weight = peak[["excess"]], lag = as.integer(peak[["lag"]]),
        recurrence = rec[match(peak[["lag"]], lags)], chance = chance,
        surrogates = as.integer(test[["surrogates"]]), p = test[["p"]],
        stringsAsFactors = FALSE
      )
    })
    team_edges <- do.call(rbind, rows)
    if (iter > 0L) team_edges$p_adjusted <- stats::p.adjust(team_edges$p, "BH")
    # each member's own recurrence rate (auto-RQA RR, every cell kept)
    own_rr <- vapply(seq_along(ix), \(i) {
      s <- settings
      s$scale <- .distance_scale(
        p[[i]], p[[i]], settings$rescale, settings$metric
      )
      .overall_rec(p[[i]], p[[i]], s)
    }, numeric(1))
    list(
      edges = cbind(
        data.frame(team = tm, stringsAsFactors = FALSE), team_edges
      ),
      nodes = data.frame(
        team = tm, member = units$unit[ix],
        n = vapply(p, `[[`, integer(1), "n"), RR = own_rr,
        stringsAsFactors = FALSE
      )
    )
  }, by_team, names(by_team)))
  edges <- do.call(rbind, lapply(per_team, `[[`, "edges"))
  nodes <- do.call(rbind, lapply(per_team, `[[`, "nodes"))

  if (iter > 0L && anyNA(edges$p)) {
    .warn(
      sprintf(
        paste0(
          "%d edge(s) involve sequences too short for a circular ",
          "shift beyond max_lag = %d: their p is NA."
        ),
        sum(is.na(edges$p)), max_lag
      ),
      "dynrqa_short_for_surrogates"
    )
  }
  if (iter == 0L) {
    edges$p <- NULL
    edges$surrogates <- NULL
  }
  team_levels <- factor(edges$team, levels = names(by_team))
  networks <- Map(
    .team_cograph_network, split(edges, team_levels),
    split(nodes, factor(nodes$team, levels = names(by_team)))
  )
  if (is.null(team)) {
    edges$team <- NULL
    nodes$team <- NULL
  }
  rownames(edges) <- NULL
  rownames(nodes) <- NULL
  structure(
    list(
      edges = edges, nodes = nodes, networks = networks,
      teams = names(by_team),
      settings = settings, max_lag = max_lag, iter = iter, call = match.call()
    ),
    class = "dynrqa_sync"
  )
}

#' @rdname sync_network
#' @export
print.dynrqa_sync <- function(x, digits = 2L, ...) {
  digits <- .check_digits(digits)
  cat(sprintf(
    paste0(
      "Synchrony networks, %s: %d team%s, %d directed edges ",
      "(self-loops kept), lags 1 to %d\n"
    ),
    x$settings$type, length(x$teams), if (length(x$teams) == 1L) "" else "s",
    nrow(x$edges), x$max_lag
  ))
  cat(if (x$iter > 0L) {
    sprintf(paste0(
      "Surrogate tests (%d; circular shift, shuffle for self-loops), ",
      "BH-adjusted within team\n"
    ), x$iter)
  } else {
    "No surrogate test (iter = 0)\n"
  })
  .print_preview(.tidy_table(x$edges, digits), digits, "summary()")
  invisible(x)
}

#' @rdname sync_network
#' @export
summary.dynrqa_sync <- function(object, table = c("edges", "nodes"),
                                digits = 2L, ...) {
  table <- match.arg(table)
  .tidy_table(object[[table]], digits)
}

#' @rdname sync_network
#' @export
plot.dynrqa_sync <- function(x, team = NULL, type = c("network", "heatmap"),
                             digits = 2L, ...) {
  type <- match.arg(type)
  digits <- .check_digits(digits)
  net <- team_network(x, team = team)
  main <- sprintf(
    "Synchrony network%s (excess recurrence, lags 1-%d)",
    if (length(x$teams) > 1L || net$team != "all") {
      paste0(": team ", net$team)
    } else {
      ""
    },
    x$max_lag
  )
  if (type == "heatmap") {
    .plot_heatmap(net$weights,
      main = main, xlab = "to (follower)", ylab = "from (leader)",
      digits = digits
    )
    return(invisible(NULL))
  }
  .check(requireNamespace("cograph", quietly = TRUE),
    paste(
      "type = \"network\" draws with cograph::splot();",
      "install cograph or use type = \"heatmap\"."
    ),
    class = "dynrqa_missing_suggest"
  )
  cograph::splot(net, title = main, ...)
  .rqa_style_legend(x$max_lag, has_test = "p_adjusted" %in% names(net$edges))
  invisible(NULL)
}

#' The Synchrony Network of One Team
#'
#' Returns the network of one team from a [sync_network()] result as a
#' `cograph_network`, ready for `cograph::splot()` or any other cograph
#' function. The object declares the DynRQA house style through cograph's
#' `meta$splot` contract, so `cograph::splot()` draws it in that style and any
#' argument passed to `splot()` overrides it. The style: donut nodes whose
#' ring fills to the member's own recurrence rate (auto-RQA `RR`), blue edges
#' above chance and red below, line type for the lag (solid 1,
#' dashed 2, dotted 3, ...), and, when the edges were tested, non-significant
#' edges (BH p >= .05) faded and unlabelled while significant ones show their
#' value with a star. Every edge, self-loops included, is kept.
#'
#' @param x For `team_network()`: a `dynrqa_sync` result. For `print()`: a
#'   `dynrqa_team_network`.
#' @param team The team (a team label or its position). Default: the first.
#' @param ... Ignored.
#'
#' @return An object of class `c("dynrqa_team_network", "cograph_network")`:
#'   a list with `weights` (the directed weight matrix, leaders in rows),
#'   `nodes` (with `n` and the member's own `RR`), `edges` (`from`, `to` as
#'   node indices, `weight`, `lag`,
#'   `recurrence`, `chance`, and `surrogates`, `p`, `p_adjusted` when tested),
#'   `directed`, `team` and `meta$splot` (the style). `print()` returns `x`
#'   invisibly.
#'
#' @examples
#' teams <- subset(group_regulation_long, Group <= 2)
#' sync <- sync_network(teams,
#'   actor = "Actor", action = "Action",
#'   time = "Time", team = "Group", max_lag = 3, iter = 200, seed = 1
#' )
#' net <- team_network(sync, team = "2")
#' net
#' if (requireNamespace("cograph", quietly = TRUE)) {
#'   cograph::splot(net)
#'   cograph::splot(net, layout = "spring")
#' }
#' @export
team_network <- function(x, team = NULL) {
  .check(
    inherits(x, "dynrqa_sync"),
    "`x` must be a result of sync_network()."
  )
  x$networks[[.match_unit(x$teams, team)]]
}

#' @rdname team_network
#' @export
print.dynrqa_team_network <- function(x, ...) {
  tested <- "p_adjusted" %in% names(x$edges)
  cat(sprintf(
    "Synchrony network of team %s: %d members, %d directed edges%s\n",
    x$team, x$n_nodes, x$n_edges,
    if (tested) {
      sprintf(
        ", %d significant (BH p < .05)",
        sum(x$edges$p_adjusted < 0.05, na.rm = TRUE)
      )
    } else {
      ""
    }
  ))
  cat(
    "Draw it with cograph::splot();",
    "the RQA style is declared in the object.\n"
  )
  invisible(x)
}

# One team's edges as a cograph_network (plain list, no cograph needed),
# carrying its style through cograph's producer contract
# (meta$splot: user arguments > these defaults > cograph defaults).
.team_cograph_network <- function(te, tn) {
  members <- tn$member
  from <- match(te$from, members)
  to <- match(te$to, members)
  w <- matrix(0, length(members), length(members),
    dimnames = list(members, members)
  )
  w[cbind(from, to)] <- te$weight
  extra <- intersect(c(
    "lag", "recurrence", "chance", "surrogates", "p",
    "p_adjusted"
  ), names(te))
  edges <- cbind(
    data.frame(from = from, to = to, weight = te$weight),
    te[extra]
  )
  rownames(edges) <- NULL
  structure(
    list(
      weights = w,
      nodes = data.frame(
        id = seq_along(members), label = members,
        name = members, x = NA_real_, y = NA_real_,
        n = tn$n, RR = tn$RR, stringsAsFactors = FALSE
      ),
      edges = edges, directed = TRUE, n_nodes = length(members),
      n_edges = nrow(edges), team = te$team[1L],
      meta = list(
        source = "DynRQA", layout = NULL,
        splot = list(
          renderer = "network",
          defaults = .rqa_splot_style(edges, tn$RR)
        )
      ),
      node_groups = NULL
    ),
    class = c("dynrqa_team_network", "cograph_network")
  )
}

# RQA house style: per-edge vectors follow the object's edge order (cograph
# subsets them when it filters edges). Fading lives in edge_color, which
# cograph subsets, rather than in edge_alpha, which it does not.
# - borderless donut nodes: the ring fills to the member's own recurrence
#   rate (RR) over a light grey track;
# - blue above chance, red below (house diverging pair);
# - line type = lag at which the follower repeats the leader
#   (1 solid, 2 dashed, 3 dotted, ...), so lag is never colour-coded;
# - with a surrogate test, non-significant edges (BH p >= .05) are faded and
#   unlabelled; significant ones carry their value and a star.
.rqa_splot_style <- function(edges, own_rr) {
  lty <- ((edges$lag - 1L) %% 6L) + 1L
  base <- ifelse(edges$weight >= 0, "#4A6FE3", "#D33F6A")
  alpha <- rep(0.95, nrow(edges))
  labels <- .fmt_num(edges$weight, 2L)
  if ("p_adjusted" %in% names(edges)) {
    sig <- edges$p_adjusted < 0.05
    sig[is.na(sig)] <- FALSE
    alpha[!sig] <- 0.45
    labels <- ifelse(sig, paste0(labels, "*"), "")
  }
  list(
    layout = "oval", node_shape = "donut", node_fill = "white",
    donut_fill = own_rr / 100, donut_color = "#E69F00",
    donut_bg_color = "grey85", donut_empty = FALSE,
    donut_border_color = "transparent", node_border_color = "transparent",
    label_color = "#222222",
    edge_color = .with_alpha(base, alpha),
    edge_alpha = 1, edge_style = lty, edge_labels = labels,
    edge_label_halo = TRUE, tna_styling = FALSE, psych_styling = FALSE
  )
}

# Colours with a per-colour alpha (grDevices::adjustcolor takes one alpha).
.with_alpha <- function(col, alpha) {
  rgb_m <- grDevices::col2rgb(col)
  grDevices::rgb(rgb_m[1L, ], rgb_m[2L, ], rgb_m[3L, ],
    alpha = round(255 * alpha), maxColorValue = 255
  )
}

# Key under the network: what line type, colour and fading mean.
.rqa_style_legend <- function(max_lag, has_test) {
  lags <- seq_len(max_lag)
  graphics::legend("bottom",
    legend = paste("lag", lags), lty = ((lags - 1L) %% 6L) + 1L,
    col = "#333333", lwd = 1.5, horiz = TRUE, bty = "n", cex = 0.75,
    inset = c(0, -0.02), xpd = TRUE,
    title = paste0(
      "ring = own recurrence rate (RR); blue above chance, red below",
      if (has_test) "; faded = n.s. (BH), * = p < .05" else ""
    )
  )
}
