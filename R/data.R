#' Group regulation actions in collaborative learning
#'
#' @description
#' `group_regulation_long` contains coded regulation actions of students
#' during collaborative learning. It holds 27,533 timestamped actions by
#' 2,000 students who worked in 200 teams of ten across three courses. The
#' data are an event log in long format, with one row per action.
#'
#' The dataset illustrates categorical recurrence quantification. Each
#' student provides one sequence of actions, students of a team can be
#' analysed as pairs, and a team can be analysed as one multidimensional
#' sequence. The same dataset is distributed with the Nestimate and tna
#' packages.
#'
#' @format A data frame with 27,533 rows and 6 columns:
#' \describe{
#'   \item{`Actor`}{Integer student identifier, 1 to 2,000. Pass it as
#'     `actor`.}
#'   \item{`Achiever`}{Character achievement level of the student, `"High"`
#'     or `"Low"`. Teams 1 to 100 are high achievers and teams 101 to 200
#'     low achievers.}
#'   \item{`Group`}{Numeric team identifier, 1 to 200. Each student belongs
#'     to one team. Pass it as `team`.}
#'   \item{`Course`}{Character course identifier, `"A"`, `"B"` or `"C"`.}
#'   \item{`Time`}{POSIXct time stamp of the action. Pass it as `time`.}
#'   \item{`Action`}{Character regulation action, one of `adapt`,
#'     `cohesion`, `consensus`, `coregulate`, `discuss`, `emotion`,
#'     `monitor`, `plan` and `synthesis`. Pass it as `action`.}
#' }
#' @source Copied unchanged from the Nestimate package (MIT licence). The
#'   copy is made by the script `group_regulation_long.R` in `data-raw`.
#' @seealso [rqa()], [cross()] and [sync_network()], whose examples
#'   use these data.
#' @examples
#' students <- subset(group_regulation_long, Group <= 5)
#' rqa(students, actor = "Actor", action = "Action", time = "Time")
"group_regulation_long"

#' Daily step counts of one person
#'
#' @description
#' `step_data` contains the daily step count of one person on 861
#' consecutive days, from 2020-11-18 to 2023-03-28. The data form a single
#' continuous time series without missing days. `saqrsteps` is the same
#' dataset under its earlier name.
#'
#' The dataset illustrates continuous recurrence quantification, in which
#' a radius, a normalization and an embedding are chosen by the analyst.
#'
#' @format A data frame with 861 rows and 4 columns:
#' \describe{
#'   \item{`date`}{Character calendar day, in the form `YYYY-MM-DD`.}
#'   \item{`Steps`}{Numeric number of steps on that day, 120 to 25,096.
#'     Pass it as `value`.}
#'   \item{`Seq`}{Integer day number, 1 to 861. Pass it as `order`.}
#'   \item{`ID`}{Character identifier of the person, `"Saqr"` on every
#'     row.}
#' }
#' @source Personal activity-tracker data of the package author, also
#'   distributed with the tsnetworks package. `data-raw/saqrsteps.R` builds
#'   the dataset from `saqrsteps.RDS` of that package, which is not part of
#'   this repository.
#' @seealso [rqa()] for the analysis. [delay()] and
#'   [radius()] to choose its settings.
#' @examples
#' rqa(step_data,
#'   value = "Steps", order = "Seq",
#'   normalize = "zscore", target_rr = 5
#' )
"step_data"

#' @rdname step_data
"saqrsteps"

#' Repeated self-reports of ten learners
#'
#' @description
#' `regulation_diary` contains six self-report scales answered repeatedly
#' by ten learners, on 78 or 79 occasions each. The ten learners are those
#' with the most occasions among the participants who consented to the use
#' of their data. The names are pseudonyms, and the dataset includes no
#' identifier, date, place or device measure of the original study.
#'
#' The dataset illustrates continuous recurrence quantification of several
#' individual time series, with one series for each person and scale.
#'
#' @format A data frame with 785 rows and 8 columns:
#' \describe{
#'   \item{`name`}{Character pseudonym of the person, ten values. Pass it
#'     as `actor`.}
#'   \item{`occasion`}{Integer number of the occasion within the person,
#'     consecutive from 1. Pass it as `order`.}
#'   \item{`Motivation`, `Enjoyment`, `Anxiety`, `Efficacy`, `Effort`,
#'     `Regulation`}{Numeric scale scores from 0 to 100. One value of
#'     `Efficacy` and one of `Regulation` are missing.}
#' }
#' @source Data collected by the package author. `data-raw/regulation_diary.R`
#'   builds the dataset from the study file, which is not part of this
#'   repository, and writes only the columns listed here.
#' @seealso [rqa()] for one series per person. [md()] and
#'   [joint()] for several scales at once.
#' @examples
#' rqa(regulation_diary,
#'   actor = "name", value = "Motivation", order = "occasion",
#'   normalize = "zscore", target_rr = 10
#' )
"regulation_diary"
