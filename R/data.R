#' Group Regulation Actions in Collaborative Learning (Long Format)
#'
#' An event log of regulation actions coded from the discussions of 2,000
#' students working in 200 teams of ten. Each row is one coded action. The
#' same dataset ships with the Nestimate and tna packages.
#'
#' @format A data frame with 27,533 rows and 6 columns:
#' \describe{
#'   \item{Actor}{Student identifier (integer, 1-2000).}
#'   \item{Achiever}{Achievement level of the student (`"High"` or `"Low"`).}
#'   \item{Group}{Team identifier (1-200); constant within a student.}
#'   \item{Course}{Course identifier (`"A"`, `"B"` or `"C"`).}
#'   \item{Time}{Time stamp of the action (POSIXct).}
#'   \item{Action}{Regulation action: `adapt`, `cohesion`, `consensus`,
#'     `coregulate`, `discuss`, `emotion`, `monitor`, `plan` or `synthesis`.}
#' }
#' @source Copied unchanged from the Nestimate package (MIT licence);
#'   see `data-raw/group_regulation_long.R`.
#' @examples
#' rqa(subset(group_regulation_long, Group <= 5),
#'   actor = "Actor",
#'   action = "Action", time = "Time"
#' )
"group_regulation_long"
