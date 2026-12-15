# q2 render diagnostics: errors and fixes

Updated 2026-12-14 from `q2 render --json-errors` (q2 2.0.52). 64 unique diagnostics remain: 6 errors, 57 warnings, 1 info (previous update: 105 = 43 errors, 61 warnings, 1 info). Render still exits with status 1.

All 6 remaining errors come from intermediate `.knitr.rmarkdown` files that q2 cannot map back to a source `.qmd` (`(unknown)`), so every error below has line numbers only.

## Changes since the previous update

| Category | Previous | Now | Note |
|---|---|---|---|
| Curly braces (Q-2-41) | 23 | 0 | `{pkg}` -> `` `pkg` `` in `Comp/r-sas_ci_for_2indep_prop.qmd` and `Comp/r-sas_survival.qmd` |
| Parse error (mapped to a file) | 7 | 0 | Cleared in `Comp/r-sas_ci_for_poissonrate.qmd`, `Comp/r-sas_ci_for_prop_stratified.qmd` (grid tables converted to pipe tables), `Comp/r-sas_tobit.qmd`, `publication/conference.qmd`, `R/survival_csh.qmd` (2), `SAS/logistic-regr.qmd` |
| Parse error (`(unknown)`) | 5 | 5 | Unchanged: lines 325, 416, 524, 561, 596 |
| Unclosed Double Quote (Q-2-11) | 7 | 0 | All 7 cleared |
| Spaces in link targets (Q-2-33) | 1 | 1 | Unchanged (`(unknown)`, line 947) |
| HTML element converted to raw HTML (Q-2-9) | 53 | 54 | +1: `minutes/meetings/2023-06-19.qmd` line 59 (was an unclosed-quote error) |
| Square brackets without attribute block (Q-2-49) | 3 | 2 | `templates/multi_language_template.qmd` (2) cleared; `R/survival_csh.qmd` line 23 (`[Reference]`) is new |
| Referenced resource not found (Q-5-6) | 2 | 0 | `SAS/jonchkheere_terpstra.qmd` cleared |
| Navbar references missing document (Q-13-2) | 1 | 0 | `publication/conference.qmd` now parses |
| Callout title given twice (Q-2-43) | 1 | 0 | Cleared |
| Listing configures categories but items have none (Q-12-12) | 1 | 1 | Unchanged |
| Search index missing pages | 1 | 1 | Unchanged (3 pages not rendered) |

Previously fixed (see earlier updates): grid tables, indented code blocks, body link warnings, unparseable dates, old-style knitr chunk options, triple-star emphasis, unclosed strong emphasis, spaces in image file names, bibliography duplicate key, Q-18-5 kernel errors.

## Summary of remaining

| Kind | Category | Code | Count | Files |
|---|---|---|---|---|
| error | Parse error |  | 5 | unknown |
| error | Spaces in link targets | Q-2-33 | 1 | unknown |
| warning | HTML element converted to raw HTML | Q-2-9 | 54 | 6 |
| warning | Square brackets without attribute block | Q-2-49 | 2 | 2 |
| warning | Listing configures categories but items have none | Q-12-12 | 1 | 1 |
| info | Search index missing pages |  | 1 | unknown |

## ERROR: Parse error (5)

**Fix:** These are reported against intermediate `.knitr.rmarkdown` files (lines 325, 416, 524, 561, 596) with no source file. Render one file at a time with `--debug` (keeps the intermediate `.md`) to find which document produces them; likely R chunk output that is not valid markdown.

## ERROR: Spaces in link targets (1)

**Fix:** Rename the file or URL-encode the space (`%20`). Unresolved file (`(unknown)`, line 947), likely an intermediate `.knitr.rmarkdown`.

## WARNING: HTML element converted to raw HTML (54)

**Fix:** Warning only. Replace with Markdown, or wrap deliberately in a `{=html}` raw block if the HTML is intended.

| File | Count | Lines |
|---|---|---|
| `contribution/package_review.qmd` | 36 | `<p style="color:blue;">` blocks, 63-211 |
| `Comp/r-sas_summary_skew_kurt.qmd` | 7 | 18-20, 31-34 |
| `R/Clustering_Knowhow.qmd` | 5 | 19, 36, 62, 115, 118 (`<br>`) |
| `Comp/r-sas_logistic-regr.qmd` | 4 | 123, 192, 194, 200 (`<br>` in tables) |
| `Comp/r-sas_negbin.qmd` | 1 | 73 |
| `minutes/meetings/2023-06-19.qmd` | 1 | 59 (new) |

## WARNING: Square brackets without attribute block (2)

**Fix:** Escape literal brackets as `\[...\]`, or add `{.class}` if a span was intended.

| File | Line | Text |
|---|---|---|
| `SAS/ci_for_paired_prop.qmd` | 177 | `[@nam2002; \@tang2003]` |
| `R/survival_csh.qmd` | 23 | `[Reference]` (new) |

## WARNING: Listing configures categories but items have none (1)

**Fix:** Add `categories:` to the posts, or set `categories: false` in the listing. Location: `minutes/index.qmd` line 11.

## INFO: Search index missing pages (1)

Informational (3 pages not rendered); may resolve once the remaining parse errors are fixed.

## Reference: q2 embedded docs (LLM text)

Fetched with `q2 docs llms` (index), `q2 docs llms <href>` (one page), `q2 docs llms --list`, `q2 docs llms --full` (whole corpus). `q2 agents-info` is an alias.

- `guides/authoring/migrating-markdown.md`: Pandoc -> q2 differences. Rule: a backslash makes any syntax character literal; a code span is often better for code-like text.
- `guides/authoring/dates.md`: accepted date forms and `date-format`.
- `errors/markdown/Q-2-NN.md`: one page per error code (39 grid tables, 41 braces, 36 knitr options, 32 triple star, 59 indented code, 33 link spaces, 49 bare brackets).
