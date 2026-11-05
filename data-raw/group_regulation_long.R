# group_regulation_long: copied unchanged from Nestimate (MIT, same author),
# which ships it as data/group_regulation_long.rda. Run from the package root.
e <- new.env()
src <- file.path("..", "Nestimate", "data", "group_regulation_long.rda")
load(src, envir = e)
group_regulation_long <- e$group_regulation_long
stopifnot(
  "unexpected rows" = nrow(group_regulation_long) == 27533L,
  "unexpected columns" = identical(
    names(group_regulation_long),
    c("Actor", "Achiever", "Group", "Course", "Time", "Action")
  )
)
save(group_regulation_long,
  file = file.path("data", "group_regulation_long.rda"),
  compress = "xz"
)
