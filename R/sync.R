#' Team synchrony networks from lagged recurrence
#'
#' @description
#' A synchrony network describes who follows whom in a team. Lagged
#' recurrence between two sequences indicates how often one member repeats
#' the states of another a few steps later (Wallot & Leonardi 2018).
#' Computed for every ordered pair of members, it represents the team as a
#' directed weighted network.
#'
#' `sync_network()` builds one such network per team. The edge from member
#' `i` to member `j` describes how much more often `j` repeats `i` within
#' 1 to `max_lag` steps than chance. Its weight is the largest excess
#' recurrence over those lags, in percentage points, as defined in
#' [diagonal_profile()]. The result provides the edges with their lags,
#' together with a surrogate test of each edge when `iter` is above 0.
#'
#' The analysis treats position `i` of the sequence of each member as the
#' same step. Without `team`, all sequences form one network.
#'
#' @details
#' An edge describes the timing of shared states between two members. It
#' does not establish that one member influences the other. The self-loop
#' of a member is the same quantity for the member repeating their own
#' earlier states, and it is retained in the network.
#'
#' @section Surrogate test:
#' Each edge is tested against surrogates that leave the recurrence rate
#' unchanged. For an edge between two members, the sequence of the
#' follower is circularly shifted by more than `max_lag` steps. Each
#' member then keeps their own structure, and the alignment between the
#' two is broken. For a self-loop the sequence is shuffled, which removes
#' its sequential structure. p-values are adjusted by the method of
#' Benjamini and Hochberg (1995) within each team. An edge whose sequence
#' is too short to be shifted beyond `max_lag` has no surrogate, and its
#' p-value is `NA`.
#'
#' @inheritParams diagonal_profile
#' @param target_rr For continuous data, an alternative to `radius`: a
#'   recurrence rate in percent. Each ordered pair of members receives the
#'   smallest radius that reaches it in its own plot. The radius is not
#'   reported.
#' @param max_lag Largest lag in steps; a positive integer. Default 5.
#' @param x,object A `dynrqa_sync` result.
#' @param team Optional. Name of the column identifying teams. It is
#'   constant within an actor and requires `actor`. For `plot()`: the team
#'   to draw, given as a label or as its position. Default: the first.
#' @param type Type of the data: `"auto"` (default), `"categorical"` or
#'   `"continuous"`. For `plot()`: `"network"` (default) or `"heatmap"`.
#'   See *Plots*.
#' @param table For `summary()`: `"edges"` (default) for one row per
#'   directed edge, or `"nodes"` for one row per member.
#' @param ... For the network plot: further arguments for
#'   `cograph::splot()`, which take precedence over the style. Otherwise
#'   not used.
#'
#' @section Plots:
#' The network plot draws one team with the `splot()` function of the
#' cograph package, which is required for this view. It uses the style
#' described in [team_network()] and adds a key below the plot. The
#' heatmap draws the weight matrix in base graphics, with the values
#' printed in it.
#'
#' @return An object of class `dynrqa_sync`.
#'
#'   `summary()` returns a data frame of class `dynrqa_table`. The table of
#'   edges has one row per directed edge, self-loops included, with the
#'   columns
#'   \describe{
#'     \item{`team`}{character: the team. Present only with `team`.}
#'     \item{`from`, `to`}{character: the member who leads and the member
#'       who follows.}
#'     \item{`weight`}{numeric: the excess recurrence at the best lag, in
#'       percentage points.}
#'     \item{`lag`}{integer: that lag, from 1 to `max_lag`. When no lag
#'       has overlap, as for a follower with one position, the peak is
#'       undefined: `weight`, `lag` and `recurrence` are `NA` and the edge
#'       has no test.}
#'     \item{`recurrence`, `chance`}{numeric: the recurrence at that lag
#'       and the recurrence rate of the whole plot, in percent.}
#'     \item{`surrogates`}{integer: the number of surrogates used. All
#'       admissible ones are used when there are at most `iter`. This
#'       column and the next two are present only when the test is run.}
#'     \item{`p`, `p_adjusted`}{numeric: the p-value of the edge and its
#'       adjustment within the team.}
#'   }
#'   The table of nodes has one row per member: `team` when given,
#'   `member`, `n` (the number of points of the series) and `RR` (the
#'   recurrence rate of the member's own sequence, in percent). `RR` is
#'   the `chance` of the member's self-loop, so with `target_rr` it uses
#'   the same calibrated radius.
#'
#'   [team_network()] returns the network of one team. `print()` reports
#'   the number of surrogates actually used, which is below `iter` when
#'   fewer are admissible, and returns `x` invisibly. `plot()` draws one team and returns `NULL` invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_missing_suggest`}{The network plot is asked for without
#'     the cograph package.}
#'   \item{`dynrqa_unknown_unit`}{A team does not exist.}
#'   \item{`dynrqa_short_for_surrogates`}{This warning reports how many
#'     edges are too short for the test.}
#' }
#' The other conditions are those of [rqa()].
#'
#' @references
#' Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
#' rate: A practical and powerful approach to multiple testing. *Journal of
#' the Royal Statistical Society: Series B, 57*(1), 289-300.
#' \doi{10.1111/j.2517-6161.1995.tb02031.x}
#'
#' Wallot, S., & Leonardi, G. (2018). Analyzing multivariate dynamics using
#' cross-recurrence quantification analysis (CRQA), diagonal-cross-recurrence
#' profiles (DCRP), and multidimensional recurrence quantification analysis
#' (MdRQA): A tutorial in R. *Frontiers in Psychology, 9*, Article 2232.
#' \doi{10.3389/fpsyg.2018.02232}
#'
#' @seealso [team_network()] for the network of one team.
#'   [diagonal_profile()] for the profile of each pair over negative and
#'   positive lags. [cross_rqa()] for the measures of each pair.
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
          .null_peaks(.lag_rec_surrogate(p[[a]], p[[b]], lags, s, idx) - chance)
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
    # each member's own recurrence rate (auto-RQA RR, every cell kept) is
    # the chance level of the self-loop, computed with the same pair
    # settings (scale and, with `target_rr`, the calibrated radius).
    # expand.grid() varies `to` fastest, so the self rows come in member order.
    own_rr <- team_edges$chance[grid$from == grid$to]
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
      "Surrogate tests (%s; circular shift, shuffle for self-loops), ",
      "BH-adjusted within team\n"
    ), .surrogate_count_text(x$edges$surrogates, x$iter))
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

#' The synchrony network of one team
#'
#' @description
#' `team_network()` returns the synchrony network of one team from a
#' [sync_network()] result. The object is a `cograph_network`, which the
#' `splot()` function and the other functions of the cograph package
#' accept. It contains every edge of the team, self-loops included.
#'
#' @details
#' The object carries the DynRQA style in its `meta` element, following
#' the contract of cograph. `splot()` therefore draws it in that style,
#' and any argument passed to `splot()` takes precedence. In that style:
#' - nodes are donuts whose ring fills to the recurrence rate of the
#'   sequence of the member;
#' - edges are blue above chance and red below;
#' - the line type represents the lag, with solid for 1, dashed for 2,
#'   dotted for 3, and so on;
#' - when the edges were tested, edges with an adjusted p-value of .05 or
#'   more are faded and unlabelled, and the remaining edges show their
#'   value with a star.
#'
#' @param x A `dynrqa_sync` result. For `print()`: a team network.
#' @param team The team, given as a label or as its position. Default: the
#'   first.
#' @param ... Not used.
#'
#' @return An object of the classes `dynrqa_team_network` and
#'   `cograph_network`. It is a list with the elements
#'   \describe{
#'     \item{`weights`}{numeric matrix: the directed weights, leaders in
#'       rows and followers in columns, named by member. An edge whose
#'       peak is undefined, because no lag has overlap, is `NA`.}
#'     \item{`nodes`}{data frame, one row per member: `id`, `label`,
#'       `name`, the layout coordinates `x` and `y` (not set), `n` and the
#'       recurrence rate `RR` of the member's own sequence.}
#'     \item{`edges`}{data frame, one row per directed edge with a
#'       defined peak. The columns `from` and `to` are node numbers. The
#'       other columns are those of the table of edges in
#'       [sync_network()]. Undefined edges are not drawn and remain in
#'       `summary()` of the [sync_network()] result.}
#'     \item{`directed`}{`TRUE`.}
#'     \item{`n_nodes`, `n_edges`}{integer: the numbers of members and of
#'       edges.}
#'     \item{`team`}{character: the team.}
#'     \item{`meta`}{list: the source and, in `splot`, the style.}
#'     \item{`node_groups`}{`NULL`.}
#'   }
#'   `print()` shows a short description of the network and returns `x`
#'   invisibly.
#'
#' @section Conditions:
#' \describe{
#'   \item{`dynrqa_unknown_unit`}{A team does not exist.}
#' }
#'
#' @seealso [sync_network()] for how the edges are computed and tested.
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
# An edge whose peak is undefined (no lag with overlap, weight NA) stays NA
# in `weights`, so the heatmap shows it as missing, and is left out of the
# drawable edge table, so the network neither draws it nor styles it. It
# remains in summary() of the sync result.
.team_cograph_network <- function(te, tn) {
  members <- tn$member
  team <- tn$team[1L]
  w <- matrix(0, length(members), length(members),
    dimnames = list(members, members)
  )
  w[cbind(match(te$from, members), match(te$to, members))] <- te$weight
  te <- te[!is.na(te$weight), , drop = FALSE]
  from <- match(te$from, members)
  to <- match(te$to, members)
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
      n_edges = nrow(edges), team = team,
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
