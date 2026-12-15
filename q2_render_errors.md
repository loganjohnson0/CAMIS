# q2 render diagnostics: errors and fixes

Updated 2026-12-15 from `q2 render --json-errors` (q2 2.0.52). 0 diagnostics remain: 0 errors, 0 warnings, 0 info (previous update: 64 = 6 errors, 57 warnings, 1 info). Render now exits with status 0.

A `q2 render --dry-run --json-errors` check also reports 241 files checked, 0 failed, 0 errors, 0 warnings. The stderr stream from the full render contained only knitr progress text and R warnings (for example `cannot open the connection`, and `dir.create` for an already-existing `r-east_gsd_tte_files/tabwid-1.1.3`), with no JSON diagnostic lines.

## Changes since the previous update

| Category | Previous | Now | Note |
|---|---|---|---|
| Parse error (`(unknown)`) | 5 | 0 | Cleared |
| Spaces in link targets (Q-2-33) | 1 | 0 | Cleared |
| HTML element converted to raw HTML (Q-2-9) | 54 | 0 | Cleared |
| Square brackets without attribute block (Q-2-49) | 2 | 0 | Cleared |
| Listing configures categories but items have none (Q-12-12) | 1 | 0 | Cleared |
| Search index missing pages | 1 | 0 | Cleared |

Previously fixed (see earlier updates): curly braces, grid tables, indented code blocks, body link warnings, unparseable dates, old-style knitr chunk options, triple-star emphasis, unclosed strong emphasis and double quotes, spaces in image file names, bibliography duplicate key, Q-18-5 kernel errors, missing resources and navbar targets.

## Summary of remaining

| Kind | Category | Code | Count | Files |
|---|---|---|---|---|
| (none) | | | 0 | |

## Non-diagnostic noise worth knowing about

These appear on stderr from knitr/R during the render but are not q2 diagnostics and do not affect the exit status:

- R warnings `In file(con, "r") : cannot open the connection` (several documents).
- `In dir.create(target_dir) : 'r-east_gsd_tte_files\tabwid-1.1.3' already exists`: leftover support directory from a previous render.

## Reproducing

```
q2 render --json-errors 2> errs.jsonl     # full render; diagnostics as JSON lines
q2 render --dry-run --json-errors         # fast parse-only check, JSON summary on stdout
```

## Reference: q2 embedded docs (LLM text)

Fetched with `q2 docs llms` (index), `q2 docs llms <href>` (one page), `q2 docs llms --list`, `q2 docs llms --full` (whole corpus). `q2 agents-info` is an alias.

- `guides/authoring/migrating-markdown.md`: Pandoc -> q2 differences. Rule: a backslash makes any syntax character literal; a code span is often better for code-like text.
- `guides/authoring/dates.md`: accepted date forms and `date-format`.
- `errors/markdown/Q-2-NN.md`: one page per error code (39 grid tables, 41 braces, 36 knitr options, 32 triple star, 59 indented code, 33 link spaces, 49 bare brackets).
