# step_data (earlier name: saqrsteps): the package author's daily step counts, copied from the
# tsnetworks sources (file saqrsteps.RDS; same author). The tibble classes are
# dropped so the data are a plain data frame. Run from the package root.
src <- file.path("..", "tsn-legacy", "tsn_package-v1.0.0", "saqrsteps.RDS")
saqrsteps <- as.data.frame(readRDS(src), stringsAsFactors = FALSE)
days <- as.Date(saqrsteps$date)
stopifnot(
  "unexpected rows" = nrow(saqrsteps) == 861L,
  "unexpected columns" = identical(
    names(saqrsteps), c("date", "Steps", "Seq", "ID")
  ),
  "missing values" = !anyNA(saqrsteps),
  "days are not consecutive" = all(diff(days) == 1),
  "Seq is not 1..861" = identical(saqrsteps$Seq, seq_len(861L)),
  "more than one person" = identical(unique(saqrsteps$ID), "Saqr")
)
save(saqrsteps, file = file.path("data", "saqrsteps.rda"), compress = "xz")
# The same data under the name the package uses; saqrsteps stays as an alias.
step_data <- saqrsteps
save(step_data, file = file.path("data", "step_data.rda"), compress = "xz")
