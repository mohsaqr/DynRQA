# Builds data/regulation_diary.rda from the study file, which is not part of
# this repository and holds personal data. Only anonymous columns are written.
#
# Run with the path of the source file in the environment variable
# DYNRQA_DIARY_SOURCE:
#   DYNRQA_DIARY_SOURCE=/path/to/Shareable.RDS Rscript data-raw/regulation_diary.R
#
# What leaves the source file: the occasion number and six scale scores of
# ten people. What never leaves it: e-mail addresses, both
# identifier columns, dates, places, hours, device measures and every person
# who did not consent.

source_file <- Sys.getenv("DYNRQA_DIARY_SOURCE")
stopifnot(
  "Set DYNRQA_DIARY_SOURCE to the path of the study file" = nzchar(source_file),
  "The study file was not found" = file.exists(source_file)
)
study <- readRDS(source_file)

# Six of the study's scales; `Motivated` is published as `Motivation`.
scales <- c("Motivated", "Enjoyment", "Anxiety", "Efficacy", "Effort", "Regulation")
published <- c("Motivation", "Enjoyment", "Anxiety", "Efficacy", "Effort", "Regulation")
stopifnot(
  "The study file lacks an expected column" =
    all(c("ID", "Consent", "Sequence", "email_address", scales) %in% names(study))
)

# The ten people with the most occasions among those who consented. Ties at
# the tenth place are an error, so the choice never depends on row order.
consented <- subset(study, Consent == "Yes")
occasions <- sort(table(consented$ID), decreasing = TRUE)
stopifnot(
  "Fewer than ten consenting people" = length(occasions) >= 10L,
  "A tie at the tenth place: the ten longest are not defined" =
    length(occasions) == 10L || occasions[10L] > occasions[11L]
)
longest <- subset(consented, ID %in% names(occasions)[seq_len(10L)])

# Pseudonyms: given names from many language communities. A name that occurs
# in any e-mail address of the study is passed over, so a pseudonym cannot be
# a participant's real name. The first ten that remain are used.
candidates <- c(
  "Amara", "Kenji", "Leila", "Mateo", "Aroha", "Sven", "Priya", "Tariq",
  "Mei", "Kofi", "Nayeli", "Dmitri", "Yuna", "Thabo", "Ingrid", "Rangi",
  "Anjali", "Emeka", "Sakura", "Zainab", "Bao", "Chidi", "Lucia", "Aylin"
)
addresses <- tolower(unique(study$email_address))
free <- !vapply(
  tolower(candidates), \(p) any(grepl(p, addresses, fixed = TRUE)), logical(1)
)
stopifnot("Fewer than ten candidate names are free" = sum(free) >= 10L)
pseudonyms <- candidates[free][seq_len(10L)]

# The pseudonyms are dealt at random, so their order says nothing about the
# order of the identifiers in the source.
set.seed(20261122)
dealt <- stats::setNames(sample(pseudonyms), unique(longest$ID))

diary <- data.frame(
  name = unname(dealt[longest$ID]),
  occasion = as.integer(longest$Sequence),
  stats::setNames(longest[scales], published),
  stringsAsFactors = FALSE
)
diary <- diary[order(diary$name, diary$occasion), ]
rownames(diary) <- NULL

# Contract: ten people, consecutive occasions from 1, scores from 0 to 100,
# and nothing that identifies anyone.
per_person <- split(diary$occasion, diary$name)
stopifnot(
  identical(names(diary), c("name", "occasion", published)),
  length(per_person) == 10L,
  all(vapply(per_person, \(o) identical(o, seq_along(o)), logical(1))),
  all(vapply(diary[published], is.numeric, logical(1))),
  all(unlist(diary[published]) >= 0 & unlist(diary[published]) <= 100,
    na.rm = TRUE
  ),
  !any(grepl("@", unlist(lapply(diary, as.character)), fixed = TRUE))
)

regulation_diary <- diary
save(regulation_diary,
  file = file.path("data", "regulation_diary.rda"), compress = "xz"
)
