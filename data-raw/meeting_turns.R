# Builds data/meeting_turns.rda from the manual annotations of the AMI Meeting
# Corpus (release 1.7, Creative Commons Attribution 4.0 International).
#
# The archive is not part of this repository. Download it from
#   https://groups.inf.ed.ac.uk/ami/AMICorpusAnnotations/ami_public_manual_1.6.2.zip
# and run with its path in the environment variable DYNRQA_AMI_SOURCE:
#   DYNRQA_AMI_SOURCE=/path/to/ami_public_manual_1.6.2.zip Rscript data-raw/meeting_turns.R
#
# What is taken: the speech segments of the four meetings of team ES2002
# (segments/ES2002[a-d].[A-D].segments.xml), with the start and the end the
# transcribers gave them, and the role of each speaker
# (corpusResources/meetings.xml). No time is changed and no segment is left
# out. The participant codes of the corpus are not carried over.

archive <- Sys.getenv("DYNRQA_AMI_SOURCE")
stopifnot(
  "Set DYNRQA_AMI_SOURCE to the path of the AMI annotation archive" = nzchar(archive),
  "The AMI annotation archive was not found" = file.exists(archive)
)

meetings <- paste0("ES2002", c("a", "b", "c", "d"))

read_member <- function(member) {
  connection <- unz(archive, member)
  on.exit(close(connection))
  readLines(connection, warn = FALSE)
}

# The value of one attribute in each line of XML.
attribute <- function(lines, name) {
  sub(paste0('.*\\b', name, '="([^"]*)".*'), "\\1", lines)
}

# The role of the speaker on each recording channel of each meeting.
speaker_lines <- grep("<speaker ", read_member("corpusResources/meetings.xml"),
  value = TRUE
)
roles <- data.frame(
  meeting = sub("_.*$", "", attribute(speaker_lines, "nite:id")),
  agent = attribute(speaker_lines, "nxt_agent"),
  speaker = attribute(speaker_lines, "role")
)
roles <- subset(roles, meeting %in% meetings)
stopifnot(
  "Each meeting needs four speakers" = nrow(roles) == 16L,
  "Unknown role" = all(roles$speaker %in% c("PM", "ME", "UI", "ID"))
)

# One file of segments for each meeting and speaker.
read_segments <- function(meeting, agent) {
  lines <- read_member(sprintf("segments/%s.%s.segments.xml", meeting, agent))
  lines <- grep("<segment ", lines, value = TRUE)
  data.frame(
    meeting = meeting,
    agent = agent,
    start = as.numeric(attribute(lines, "transcriber_start")),
    end = as.numeric(attribute(lines, "transcriber_end"))
  )
}
segments <- do.call(rbind, Map(read_segments, roles$meeting, roles$agent))

turns <- merge(segments, roles, by = c("meeting", "agent"))
turns <- turns[order(turns$meeting, turns$start, turns$speaker), ]
turns <- turns[c("meeting", "speaker", "start", "end")]
rownames(turns) <- NULL

# Contract: four meetings, four speakers in each, and every segment has a
# start and an end after it.
stopifnot(
  identical(names(turns), c("meeting", "speaker", "start", "end")),
  identical(sort(unique(turns$meeting)), meetings),
  all(table(unique(turns[c("meeting", "speaker")])$meeting) == 4L),
  !anyNA(turns),
  all(turns$end > turns$start),
  nrow(turns) == nrow(segments)
)

meeting_turns <- turns
save(meeting_turns,
  file = file.path("data", "meeting_turns.rda"), compress = "xz"
)
