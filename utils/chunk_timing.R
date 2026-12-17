# Opt-in per-chunk timing for knitr-based renders.
#
# Enabled by setting the environment variable CAMIS_CHUNK_TIMING to a CSV path,
# e.g.  CAMIS_CHUNK_TIMING=timing.csv q2 render R/tipping_point.qmd
# Sourced from .Rprofile; does nothing when the variable is unset.
# Each executed chunk appends one row: file, label, seconds.

local({
  out <- Sys.getenv("CAMIS_CHUNK_TIMING", "")
  if (!nzchar(out)) {
    return(invisible())
  }

  setHook(packageEvent("knitr", "onLoad"), function(...) {
    start <- NULL
    knitr::opts_chunk$set(camis_timing = TRUE)
    knitr::knit_hooks$set(
      camis_timing = function(before, options) {
        if (before) {
          start <<- proc.time()[["elapsed"]]
        } else {
          secs <- proc.time()[["elapsed"]] - start
          row <- data.frame(
            file = basename(knitr::current_input() %||% NA_character_),
            label = options$label,
            seconds = round(secs, 2)
          )
          utils::write.table(
            row,
            out,
            sep = ",",
            append = TRUE,
            row.names = FALSE,
            col.names = !file.exists(out),
            qmethod = "double"
          )
        }
        NULL
      }
    )
  })
})
