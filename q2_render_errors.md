# q2 render diagnostics: errors and fixes

Updated 2026-12-14 from `q2 render --json-errors` (q2 2.0.52). 115 unique diagnostics remain: 54 errors, 60 warnings, 1 info (down from 57 errors; 306 raw JSON lines before de-duplication). Render still exits with status 1.

Diagnostics reported against intermediate `.knitr.rmarkdown` files are mapped back to the source `.qmd` by name; some have no resolvable file (`(unknown)`).

## Fixed so far

| Category | Originally | Now | What was done |
|---|---|---|---|
| Unparseable date | 31 | 0 | 38 meeting files in `minutes/meetings/` changed to `YYYY-MM-DD` |
| Old-style knitr chunk options | 5 | 0 | `Comp/r-sas_chi-sq.qmd`, `r-sas_ttest_2Sample.qmd`, `r-sas_cmh.qmd`: moved to `#|` lines |
| Triple star emphasis | 7 | 0 | `***x***` -> `*__x__*` in all 7 files, including `minutes/meetings/2025-01-13.qmd` |
| Unclosed Strong Star Emphasis | 2 | 0 | Cleared (likely a knock-on of the triple-star fix) |
| Spaces in link targets | 7 | 0 | `images/survival_aft/*` renamed (lowercase, underscores) and 15 paths updated in `SAS/survival_aft.qmd` and `Comp/r-sas_survival_aft.qmd`; `peto peto.png` reference no longer reported |
| Curly braces (`{pkg}` package names) | 125 | 1 | `{pkg}` -> `` `pkg` `` in 31+ files across several passes; the `### Example code for {tern}` heading (line 313) is cleared, 1 remains at `R/ci_for_2indep_prop.qmd` line 311 |
| Owned Language Has No Runnable Kernel (Q-18-5) | 2 | 0 | No longer reported for `Comp/r-sas_glimmix.qmd` and `Comp/r-sas_glmm.qmd` in the latest run |
| Indented code blocks | 4 | 1 | Dropped after the earlier fixes |
| Bibliography parse failure (duplicate key) | 3 | 0 | Cleared |

## Summary of remaining

| Kind | Category | Code | Count | Files |
|---|---|---|---|---|
| error | Grid tables are not supported | Q-2-39 | 35 | 19 |
| error | Parse error |  | 10 | 8 |
| error | Unclosed Double Quote | Q-2-11 | 7 | 7 |
| error | Curly braces are reserved for attribute syntax | Q-2-41 | 1 | 1 |
| error | Indented code blocks are not supported | Q-2-59 | 1 | 1 |
| warning | HTML element converted to raw HTML | Q-2-9 | 53 | 5 |
| warning | Body link references missing document | Q-13-4 | 2 | 2 |
| warning | Referenced resource not found | Q-5-6 | 2 | 1 |
| warning | Listing configures categories but items have none | Q-12-12 | 1 | 1 |
| warning | Navbar references missing document | Q-13-2 | 1 | 1 |
| warning | Callout title given twice | Q-2-43 | 1 | 1 |
| info | Search index missing pages (info) |  | 1 | 1 |

## ERROR: Grid tables are not supported (35)

**Fix:** Convert to pipe tables or list tables.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas-wilcoxonsr_HL.qmd` | 15 | `+-----------------------------------------------------+----------------+---------------...` |
| `Comp/r-sas weighted logrank.qmd` | 38 | `+--------------------------------+--------------------+----------------------+---------...` |
| `Comp/r-sas weighted logrank.qmd` | 64 | `+-----------------------------------------------+----------------+---------------------...` |
| `Comp/r-sas_anova.qmd` | 17 | `+----------+----------------+------------------+---------------+-----------------------...` |
| `Comp/r-sas_anova.qmd` | 78 | `+------------------------+-------------+-------------+-------------+` |
| `Comp/r-sas_binomial_test.qmd` | 16 | `+-----------------------------------------------------+----------------------+---------...` |
| `Comp/r-sas_binomial_test.qmd` | 36 | `+---------------------------------------+------------------------+---------------------...` |
| `Comp/r-sas_binomial_test.qmd` | 80 | `+----------------------------------------+------------------------+--------------------...` |
| `Comp/r-sas_ci_for_2indep_prop.qmd` | 17 | `+---------------------------------------------------------------+----------------------...` |
| `Comp/r-sas_ci_for_2indep_prop.qmd` | 115 | `+------------------------------------------------+-------------------------------------...` |
| `Comp/r-sas_ci_for_2indep_prop.qmd` | 153 | `+------------------------------------------------+---------------------------+---------...` |
| `Comp/r-sas_correlation.qmd` | 7 | `+-------------------------+-----------------------------------+------------------------...` |
| `Comp/r-sas_correlation.qmd` | 39 | `+-------------------------+-----------------------+--------------+---------------------...` |
| `Comp/r-sas_friedman.qmd` | 61 | `+---------------+----------------------------------------------------------------------...` |
| `Comp/r-sas_jonckheere.qmd` | 7 | `+----------------------------------------------------------------------------+---------...` |
| `Comp/r-sas_psmatch.qmd` | 17 | `+-------------------------------------------------------+------------------------------...` |
| `Comp/r-sas_psmatch.qmd` | 101 | `+----------------------------+---------------------------------------------------------...` |
| `Comp/r-sas_psweight.qmd` | 15 | `+-------------------+------------------------------------------------------------------...` |
| `Comp/r-sas_psweight.qmd` | 55 | `+----------------------------+---------------------------------------------------------...` |
| `Comp/r-sas_recurrent_events.qmd` | 15 | `+---------------------------------------------+----------------------------------------...` |
| `Comp/r-sas_recurrent_events.qmd` | 65 | `+--------------------------------------------+--------------------------------+--------...` |
| `Comp/r-sas_survival.qmd` | 9 | `+-------------------------------------------------------------------------------+------...` |
| `Comp/r-sas_survival_aft.qmd` | 36 | `+-----------------------------+-----------------+-----------------------------------+` |
| `minutes/meetings/2023-03-13.qmd` | 83 | `+----------------------------------------------------------------------------------+---...` |
| `non_website_content/Conferences 2023 archive.qmd` | 9 | `+----------------------------------------------------------------------------------+---...` |
| `R/ci_for_paired_prop.qmd` | 25 | `+-----------------------+---------------+---------------+-------------+` |
| `R/ci_for_paired_prop.qmd` | 38 | `+-----------------------+---------------+---------------+-----------+` |
| `R/ci_for_paired_prop.qmd` | 63 | `+-----------------------+---------------+---------------+----------+` |
| `R/Weighted-log-rank.qmd` | 498 | `+------------------------+--------------------------------------------------+----------...` |
| `SAS/ci_for_paired_prop.qmd` | 27 | `+-----------------------+---------------+---------------+---------------+` |
| `SAS/ci_for_paired_prop.qmd` | 40 | `+-----------------------+---------------+---------------+---------------+` |
| `SAS/ci_for_paired_prop.qmd` | 65 | `+-----------------------+---------------+---------------+---------------+` |
| `templates/multi_language_template.qmd` | 17 | `+-----------------------------------------------+-------------------------+------------...` |
| `templates/multi_language_template.qmd` | 25 | `+-----------------------------------+-----------------------------------+--------------...` |
| `templates/multi_language_template.qmd` | 162 | `+------------------------------------+----------+------------+----------+----------+` |

## ERROR: Parse error (10)

**Fix:** Inspect each line individually (often a knock-on of a table or quote problem, or content mapped from an intermediate `.knitr.rmarkdown`).

| File | Line | Source |
|---|---|---|
| `(unknown)` | 325 |  |
| `Comp/r-sas_ci_for_poissonrate.qmd` | 31 | `1\) Laud, P. J. [Equal-tailed confidence intervals for comparison of rates](https://doi...` |
| `Comp/r-sas_ci_for_prop_stratified.qmd` | 19 | `- [{](petelaud/ratesci:%20Confidence%20intervals%20and%20tests%20for%20comparison%20of%...` |
| `Comp/r-sas_tobit.qmd` | 18 | `\|` |
| `publication/conference.qmd` | 31 | `\| PSI Conference \| 15-17th June \| Belfast, Ireland \| Martin Brown \| [Poster](../no...` |
| `R/ci_for_2indep_prop.qmd` | 323 | `)$diff_ci` |
| `R/ci_for_2indep_prop.qmd` | 339 | `)$ExactCI` |
| `R/survival_csh.qmd` | 109 | `- In `survival::coxph()` the default method for handling ties is `ties = 'efron'`. To m...` |
| `R/survival_csh.qmd` | 125 | `:::` |
| `SAS/logistic-regr.qmd` | 228 | `With the EFFECT option, dose_id has 3 levels, and so needs 2 design variables (β1 and β...` |

## ERROR: Unclosed Double Quote (7)

**Fix:** Find the stray `"` in the flagged line and close/escape it (`\"`).

| File | Line | Source |
|---|---|---|
| `minutes/meetings/2023-06-19.qmd` | 59 | `1\) Write a short message for Molly winning Poster prize. Just something in third perso...` |
| `minutes/meetings/2024-09-09.qmd` | 78 | `Please review and feel free to suggest changes to the content. Contact Lyn @drlyntaylor...` |
| `R/glmm.qmd` | 192 | `Additionally, FDA \[5\] advises "sponsors to consider using of robust SE method such as...` |
| `SAS/cmh.qmd` | 181 | `Created using : SAS release:9.04.01M7P08062020"` |
| `SAS/count_data_regression.qmd` | 122 | `Created using : SAS release:9.04.01M7P08062020"` |
| `SAS/logistic-regr.qmd` | 523 | `Created using : SAS release:9.04.01M7P08062020"` |
| `SAS/summary_skew_kurt.qmd` | 45 | `By default, SAS `PROC MEANS` uses VARDEF option "DF". The other options are "N", "WEIGH...` |

## ERROR: Curly braces are reserved for attribute syntax (1)

**Fix:** For package names use a code span `` `stats` ``. Otherwise escape as `\{x\}`. Braces inside code need a proper fenced chunk. Bare TeX like `\textbf{x}` needs a `{=latex}` block.

| File | Line | Source |
|---|---|---|
| `R/ci_for_2indep_prop.qmd` | 311 | `The option `method = "simple"` (based on the unstandardised difference) gives a narrowe...` |

## ERROR: Indented code blocks are not supported (1)

**Fix:** Use fenced code blocks instead of 4-space indentation; un-indent text that was not meant as code.

| File | Line | Source |
|---|---|---|
| `R/rbmi_continuous_joint.qmd` | 48 | `* MAR (Missing At Random)` |

## WARNING: HTML element converted to raw HTML (53)

**Fix:** Warning only. Replace with Markdown, or wrap deliberately in a `{=html}` raw block if the HTML is intended.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas_logistic-regr.qmd` | 123 | `\| Attribute \| SAS <br> `PROC LOGISTIC` \| R <br>`stats::glm` \| Description \| Note \|` |
| `Comp/r-sas_logistic-regr.qmd` | 192 | `\| Attribute \| SAS <br> `PROC LOGISTIC` w/ Firth option \| R <br>`logistf::logistf` \|...` |
| `Comp/r-sas_logistic-regr.qmd` | 194 | `\| Likelihood optimization algorithm \| Default \| `control =`<br>`logistf.control` <br...` |
| `Comp/r-sas_logistic-regr.qmd` | 200 | `\| Confidence interval (CI) estimation method \| `CLPARM = PL` <br> `CLODDS = PL` \| De...` |
| `Comp/r-sas_negbin.qmd` | 73 | `\| Attribute \| SAS <br> `PROC GENMOD` \| R <br>`MASS::glm.nb` \| Note \|` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 18 | `\| Skewness, Type 1 \| [Yes](../R/summary_skew_kurt.html#e1071) \| [Yes](../SAS/summary...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 19 | `\| Skewness, Type 2 \| [Yes](../R/summary_skew_kurt.html#e1071) \| [Yes](../SAS/summary...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 20 | `\| Skewness, Type 3 \| [Yes](../R/summary_skew_kurt.html#e1071) \| [No](../SAS/summary_...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 31 | `\| Kurtosis, Type 1 \| [Yes](../R/summary_skew_kurt.html#e1071) \| [Yes](../SAS/summary...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 32 | `\| Kurtosis, Type 2 \| [Yes](../R/summary_skew_kurt.html#e1071) \| [Yes](../SAS/summary...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 33 | `\| Kurtosis, Type 3 \| [Yes](../R/summary_skew_kurt.html#e1071) \| [No](../SAS/summary_...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 34 | `\| Kurtosis, Pearson's \| [Yes](../R/summary_skew_kurt.html#moments) \| [No](../SAS/sum...` |
| `contribution/package_review.qmd` | 63 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 67 | `</p>` |
| `contribution/package_review.qmd` | 71 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 75 | `</p>` |
| `contribution/package_review.qmd` | 79 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 83 | `</p>` |
| `contribution/package_review.qmd` | 87 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 91 | `</p>` |
| `contribution/package_review.qmd` | 95 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 99 | `</p>` |
| `contribution/package_review.qmd` | 103 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 107 | `</p>` |
| `contribution/package_review.qmd` | 111 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 115 | `</p>` |
| `contribution/package_review.qmd` | 119 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 123 | `</p>` |
| `contribution/package_review.qmd` | 127 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 131 | `</p>` |
| `contribution/package_review.qmd` | 143 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 147 | `</p>` |
| `contribution/package_review.qmd` | 151 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 155 | `</p>` |
| `contribution/package_review.qmd` | 159 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 163 | `</p>` |
| `contribution/package_review.qmd` | 167 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 171 | `</p>` |
| `contribution/package_review.qmd` | 175 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 179 | `</p>` |
| `contribution/package_review.qmd` | 183 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 187 | `</p>` |
| `contribution/package_review.qmd` | 191 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 195 | `</p>` |
| `contribution/package_review.qmd` | 199 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 203 | `</p>` |
| `contribution/package_review.qmd` | 207 | `<p style="color:blue;">` |
| `contribution/package_review.qmd` | 211 | `</p>` |
| `R/Clustering_Knowhow.qmd` | 19 | `![](../images/Clustering/clustering_ex.PNG) <br>` |
| `R/Clustering_Knowhow.qmd` | 36 | `One of the popular centroid based clustering technique is K means Clustering. <br>` |
| `R/Clustering_Knowhow.qmd` | 62 | `We will repeat the 4th and 5th steps until no further switching of data points between ...` |
| `R/Clustering_Knowhow.qmd` | 115 | `<br>` |
| `R/Clustering_Knowhow.qmd` | 118 | `To create cluster with categorical or ordinal variable we can use k-Medoid clustering. ...` |

## WARNING: Body link references missing document (2)

**Fix:** Fix the link path/extension, or ensure the target .qmd is in the render set.

| File | Line | Source |
|---|---|---|
| `contribution/contribution.qmd` | 29 | `- [Comparing Languages Template](../templates/multi_language_template.qmd)` |
| `contribution/get_started.qmd` | 159 | `Now you can add and edit various files within the CAMIS project. If you are looking for...` |

## WARNING: Referenced resource not found (2)

**Fix:** Fix the image/resource path or add the missing file.

| File | Line | Source |
|---|---|---|
| `SAS/jonchkheere_terpstra.qmd` | 71 | `![Test Result 1](../../CAMIS/images/jonchkheere_terpstra/result1.png "Test Result 1")` |
| `SAS/jonchkheere_terpstra.qmd` | 124 | `![Test Result 2](../../CAMIS/images/jonchkheere_terpstra/result2.png "Test Result 2")` |

## WARNING: Listing configures categories but items have none (1)

**Fix:** Add `categories:` to the posts, or set `categories: false` in the listing.

| File | Line | Source |
|---|---|---|
| `minutes/index.qmd` | 11 | `categories: unnumbered` |

## WARNING: Navbar references missing document (1)

**Fix:** Fix hrefs in `_quarto.yml` to point to existing files or include them in the render set. The target must also parse cleanly to be indexed.

| File | Line | Source |
|---|---|---|
| `_quarto.yml` | 22 | `href: /publication/conference.qmd` |

## WARNING: Callout title given twice (1)

**Fix:** Remove either the `title=` attribute or the heading inside the callout.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas-python_survey-stats-summary.qmd` | 28 | `::: {.callout-note collapse="true" appearance="minimal" title="Show Code"}` |

## INFO: Search index missing pages (info) (1)

**Fix:** Informational; should resolve after other fixes.

| File | Line | Source |
|---|---|---|
| `(unknown)` | NA |  |

## Reference: q2 embedded docs (LLM text)

Fetched with `q2 docs llms` (index), `q2 docs llms <href>` (one page), `q2 docs llms --list`, `q2 docs llms --full` (whole corpus). `q2 agents-info` is an alias.

- `guides/authoring/migrating-markdown.md`: Pandoc -> q2 differences. Rule: a backslash makes any syntax character literal; a code span is often better for code-like text.
- `guides/authoring/dates.md`: accepted date forms and `date-format`.
- `errors/markdown/Q-2-NN.md`: one page per error code (39 grid tables, 41 braces, 36 knitr options, 32 triple star, 59 indented code, 33 link spaces).
