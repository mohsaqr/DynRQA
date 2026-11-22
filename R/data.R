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

#' Daily Step Counts of One Person
#'
#' The daily step count of one person on 861 consecutive days, from
#' 2020-11-18 to 2023-03-28. A single continuous time series with no missing
#' days, for examples of continuous recurrence quantification.
#'
#' @format A data frame with 861 rows and 4 columns:
#' \describe{
#'   \item{date}{Calendar day, as text in the form `YYYY-MM-DD`.}
#'   \item{Steps}{Number of steps on that day (numeric, 120 to 25,096).}
#'   \item{Seq}{Day number (integer, 1 to 861).}
#'   \item{ID}{Identifier of the person (`"Saqr"` on every row).}
#' }
#' @source Personal activity-tracker data of the package author, also
#'   distributed with the tsnetworks package. `data-raw/saqrsteps.R` builds
#'   the dataset from `saqrsteps.RDS` of that package, which is not part of
#'   this repository.
#' @examples
#' rqa(saqrsteps,
#'   value = "Steps", order = "Seq",
#'   normalize = "zscore", target_rr = 5
#' )
"saqrsteps"
