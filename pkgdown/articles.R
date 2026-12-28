# The tutorial pages in Tutorial_docs/ are the articles of the site.
# pkgdown reads articles from vignettes/articles/, so the pages are copied
# there before the site is built. Run from the package root:
#   Rscript pkgdown/articles.R
articles <- file.path("vignettes", "articles")
dir.create(articles, recursive = TRUE, showWarnings = FALSE)
pages <- list.files("Tutorial_docs", pattern = "\\.Rmd$", full.names = TRUE)
stopifnot("every tutorial page is copied" = all(file.copy(pages, articles, overwrite = TRUE)))
message(length(pages), " tutorial pages copied to ", articles)
