# q2 render diagnostics: errors and fixes

Updated 2026-12-14 from `q2 render --json-errors` (q2 2.0.52). 222 unique diagnostics remain: 192 errors, 29 warnings, 1 info. Render still exits with status 1.

Diagnostics reported against intermediate `.knitr.rmarkdown` files are mapped back to the source `.qmd` by name; some have no resolvable file (`(unknown)`).

## Fixed so far

| Category | Originally | Now | What was done |
|---|---|---|---|
| Unparseable date | 31 | 0 | 38 meeting files in `minutes/meetings/` changed to `YYYY-MM-DD` |
| Old-style knitr chunk options | 5 | 0 | `Comp/r-sas_chi-sq.qmd`, `r-sas_ttest_2Sample.qmd`, `r-sas_cmh.qmd`: moved to `#|` lines |
| Triple star emphasis | 7 | 1 | `***x***` -> `*__x__*` in 6 files; 1 remains in `minutes/meetings/2025-01-13.qmd` |
| Unclosed Strong Star Emphasis | 2 | 0 | Cleared (likely a knock-on of the triple-star fix) |
| Spaces in link targets | 7 | 1 | `images/survival_aft/*` renamed (lowercase, underscores) and 15 paths updated in `SAS/survival_aft.qmd` and `Comp/r-sas_survival_aft.qmd`; `peto peto.png` remains |
| Parse error (knock-on) | 27 | 21 | Dropped with the survival_aft link fixes |

## Summary of remaining

| Kind | Category | Code | Count | Files |
|---|---|---|---|---|
| error | Curly braces are reserved for attribute syntax | Q-2-41 | 125 | 31 |
| error | Grid tables are not supported | Q-2-39 | 30 | 16 |
| error | Parse error |  | 21 | 12 |
| error | Unclosed Double Quote | Q-2-11 | 7 | 7 |
| error | Indented code blocks are not supported | Q-2-59 | 4 | 4 |
| error | Bibliography parse failure (duplicate key) |  | 3 | 3 |
| error | Spaces in link targets | Q-2-33 | 1 | 1 |
| error | Triple star emphasis disallowed | Q-2-32 | 1 | 1 |
| warning | HTML element converted to raw HTML | Q-2-9 | 13 | 3 |
| warning | Body link references missing document | Q-13-4 | 5 | 3 |
| warning | Bracketed text without attribute block (empty span) | Q-2-49 | 3 | 2 |
| warning | Doubled curly braces are not supported | Q-2-50 | 2 | 2 |
| warning | Navbar references missing document | Q-13-2 | 2 | 1 |
| warning | Referenced resource not found | Q-5-6 | 2 | 1 |
| warning | Callout title given twice | Q-2-43 | 1 | 1 |
| warning | Listing configures categories but items have none | Q-12-12 | 1 | 1 |
| info | Search index missing pages (info) |  | 1 | 1 |

## ERROR: Curly braces are reserved for attribute syntax (125)

**Fix:** Escape as `\{stats\}`, or use a code span `` `{stats}` `` (better for package names). Bare TeX like `\textbf{x}` needs a `{=latex}` block.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 47 | `  Analysis   Supported in R {stats}   Supported in R {coin}   Supported in R {asht}   Supp...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 49 | `  Wilcoxon Rank-Sum -- Normal approximation **with** continuity correction   Yes   No   Ye...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 51 | `  Wilcoxon Rank-Sum -- Exact   Partly   Yes   Partly   Yes   In {stats}, one can only do t...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 54 | `  Hodges-Lehmann estimator -- Exact   Partly   Yes   No   Yes   In {stats}, one can only d...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 56 | `  Mann-Whitney parameter   No   No   Yes   No   In {asht}, confidence intervals can be obt...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 63 | `  Analysis   R {stats}   R {coin}   R {asht}   SAS   Match   Notes  ` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 65 | `  Wilcoxon Rank-Sum -- Normal approximation **with** continuity correction   0.0100   /   ...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 67 | `  Wilcoxon Rank-Sum -- Exact   /   0.0082   /   0.0082   Yes   Not possible with {stats} s...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 75 | `  Analysis   R {stats}   R {coin}   R {asht}   SAS   Match   Notes  ` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 77 | `  Hodges-Lehmann estimator -- Asymptotic   -0.426 (-0.770 to -0.090)   -0.426 (-0.760 to -...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 78 | `  Hodges-Lehmann estimator -- Exact   /   -0.425 (-0.760 to -0.100)   /   -0.425 (-0.760 t...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 143 | `Let us the {coin} package in R to compare the Placebo and Low Dose group:` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 166 | `Let us the {coin} package in R to compare the Placebo and High Dose group:` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 191 | `Please see above for the SAS result. The one-sided p-values clearly do not match ({coin} p...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 201 | `- In {stats} exact values are only possible when there are no ties and the exact parameter...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 203 | `- In {coin} it is not possible to do a normal approximation **with** continuity correction...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 205 | `- For the asymptotic Hodges-Lehmann estimator, {stats} and {coin} use an algorithm to defi...` |
| `Comp/r-sas-wilcoxon-ranksum_hl.qmd` | 207 | `If you have a study where you would like to use R for the exact Wilcoxon Rank Sum test and...` |
| `Comp/r-sas_chi-sq.qmd` | 314 | `The 'N-1' corrected $\chi^2$ test for association in a 2x2 table (for matching a Miettinen...` |
| `Comp/r-sas_ci_for_paired_prop.qmd` | 11 | `Since SAS/STAT procedures do not provide direct confidence intervals for paired proportion...` |
| `Comp/r-sas_ci_for_paired_prop.qmd` | 13 | `Methods for analysis of conditional (subject-specific) Odds Ratio from paired data are als...` |
| `Comp/r-sas_ci_for_poissonrate.qmd` | 13 | `In many cases, using the {ratesci} R package developed by Pete Laud compared to using the ...` |
| `Comp/r-sas_ci_for_prop.qmd` | 19 | `  Normal approximation (Wald Method)   Yes {cardx} / {ratesci}   Yes (default)   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 20 | `  Wilson (Score) method   Yes {cardx} / {ratesci}   Yes   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 21 | `  Skewness-Corrected Asymptotic Score (SCAS) method   Yes {ratesci}   No   NA  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 22 | `  Agresti-Coull   Yes {cardx} / {ratesci}   Yes   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 23 | `  Jeffreys Bayesian 'equal-tailed'   Yes {cardx} / {ratesci}   Yes   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 24 | `  mid-P   Yes {ratesci}   Yes   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 25 | `  Wilson Stratified score   Yes {cardx} / {ratesci}   No   NA  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 27 | `  Clopper-Pearson 'Exact'   Yes {cardx} / {ratesci}   Yes (default)   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 28 | `  Blaker 'exact'   Yes {ratesci}   Yes   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 29 | `  Normal approximation (Wald Method) with continuity adjustment   Yes {cardx} / {ratesci} ...` |
| `Comp/r-sas_ci_for_prop.qmd` | 30 | `  Wilson (Score) method with continuity adjustment   Yes {cardx} / {ratesci}   Yes   Yes  ` |
| `Comp/r-sas_ci_for_prop.qmd` | 31 | `  SCAS method with continuity adjustment   Yes {ratesci}   No   NA  ` |
| `Comp/r-sas_friedman.qmd` | 36 | `## Example Code using {rstatix}` |
| `Comp/r-sas_logistic-regr.qmd` | 90 | `We use the  lung  dataset provided with {survival} R package. Initial data preparation inv...` |
| `Comp/r-sas_mcnemar.qmd` | 15 | `  McNemar's Chi-Squared test   [Yes](../R/mcnemar.qmd)   [Yes](../SAS/mcnemar.qmd)   ✅   B...` |
| `Comp/r-sas_mcnemar.qmd` | 16 | `  Cohen's Kappa CI   [Yes](../R/mcnemar.qmd)   [Yes](../SAS/mcnemar.qmd)   ✅   In R use {v...` |
| `Comp/r-sas_mcnemar.qmd` | 18 | `In R,the {stats} or the {coin} package can be used to calculate McNemar. The {coin} packag...` |
| `Comp/r-sas_mcnemar.qmd` | 63 | `{stats} is using Edward's continuity correction by default, but this can be removed. In co...` |
| `Comp/r-sas_survival.qmd` | 67 | `From the arguments of  coxph  in R, there are three possible choices for handling tied eve...` |
| `contribution/package_review.qmd` | 37 | `1.  {stats} (part of base R)` |
| `contribution/package_review.qmd` | 39 | `2.  {pairwiseCI}` |
| `contribution/package_review.qmd` | 41 | `3.  {coin}` |
| `contribution/package_review.qmd` | 43 | `Great! I might be kind of done, because I tend to favor base R stats functions, but as I s...` |
| `contribution/package_review.qmd` | 55 | `Starting with {pairwiseCI}, the [index](https://cran.r-project.org/web/packages/pairwiseCI...` |
| `method_summary/ci_for_prop_intro.qmd` | 99 | `**The [{cardx} package](https://insightsengineering.github.io/cardx)** is an extension of ...` |
| `method_summary/ci_for_prop_intro.qmd` | 103 | `Methods are included for one-sample proportions and limited options for 2 independent samp...` |
| `method_summary/ci_for_prop_intro.qmd` | 105 | `**The {PropCIs} package** produces a selection of CIs for single proportion, and estimatio...` |
| `method_summary/ci_for_prop_intro.qmd` | 107 | `**The {ratesci} package** contains functions to produce a variety of CIs for a single bino...` |
| `method_summary/ci_for_prop_intro.qmd` | 109 | `**The {Hmisc} package** contains the binconf() function, which produces CIs for a single p...` |
| `method_summary/ci_for_prop_intro.qmd` | 111 | `**The {RBesT} package** contains a function (BinaryExactCI()) to produce the Clopper-Pears...` |
| `method_summary/ci_for_prop_intro.qmd` | 113 | `**The {ExactCIdiff} package** produces 'exact' CIs for RD for two independent or paired pr...` |
| `method_summary/ci_for_prop_intro.qmd` | 115 | `**The {DescTools} package** has functions which produce CIs for single proportions and all...` |
| `method_summary/ci_for_prop_intro.qmd` | 117 | `**The {presize} package** has a function prec_prop() which also calculates CIs for 2 indep...` |
| `minutes/meetings/2024-02-12.qmd` | 57 | `-   Openstatsware Bayesian MMRM  {brms.mmrm} package input :  Christine/Orla` |
| `minutes/meetings/2024-03-11.qmd` | 46 | `-   Selection of packages: As we continue to grow the number of packages stored in the rep...` |
| `minutes/meetings/2025-08-11.qmd` | 35 | `-   Sarah talked us through her Tipping point analysis [R page](https://psiaims.github.io/...` |
| `minutes/meetings/2026-03-09.qmd` | 40 | `-   upgrade also led to different code needed for SAS code / SAS files. Use 3 back ticks &...` |
| `python/logistic_regression.qmd` | 34 | `These data were sourced from the R package {survival} and have been downloaded and stored ...` |
| `R/ancova.qmd` | 102 | `This can be calculated using, the base R {stats} package or the {rstatix} package. Both gi...` |
| `R/ancova.qmd` | 121 | `This can be calculated using the {car} package or the {rstatix} package. Both give the sam...` |
| `R/ancova.qmd` | 140 | `This can be calculated using the base R {stats} package, the {car} package or the {rstatix...` |
| `R/anova.qmd` | 80 | `This can be calculated using, the base R {stats} package or the {rstatix} package. Both gi...` |
| `R/anova.qmd` | 106 | `This can be calculated using the {car} package or the {rstatix} package. Both give the sam...` |
| `R/anova.qmd` | 132 | `This can be calculated using the base R {stats} package, the {car} package or the {rstatix...` |
| `R/ci_for_2indep_prop.qmd` | 57 | `The table below indicates which methods can be produced using each package, for each contr...` |
| `R/ci_for_2indep_prop.qmd` | 77 | `**The {ratesci} package** has the most extensive coverage of the best-performing methods (...` |
| `R/ci_for_2indep_prop.qmd` | 79 | `**The {DescTools} package** has a function  BinomDiffCI()  which produces CIs for RD using...` |
| `R/ci_for_2indep_prop.qmd` | 81 | `**The {PropCIs} package** has functions  diffscoreci()  for the Miettinen-Nurminen (MN) CI...` |
| `R/ci_for_2indep_prop.qmd` | 83 | `**The {contingencytables} package** also provides a good selection of different methods.` |
| `R/ci_for_2indep_prop.qmd` | 85 | `**The {cicalc} package** in general replicates the methods available in SAS, but only for ...` |
| `R/ci_for_2indep_prop.qmd` | 87 | `**The {gsDesign} package** gives Asymptotic Score intervals (with or without 'N-1' correct...` |
| `R/ci_for_2indep_prop.qmd` | 89 | `**The {cardx} package** has very limited options for comparing proportions - the  cardx::a...` |
| `R/ci_for_paired_prop.qmd` | 78 | `The table below indicates which methods can be produced for paired RD and RR using each pa...` |
| `R/ci_for_paired_prop.qmd` | 80 | `For the conditional OR contrast, both {ratesci} and {contingencytables} offer a selection ...` |
| `R/ci_for_paired_prop.qmd` | 101 | `**The {ratesci} package** includes the  scorepairci()  function for computing approximate ...` |
| `R/ci_for_paired_prop.qmd` | 103 | `**The {contingencytables} package** also provides a selection of different methods, includ...` |
| `R/ci_for_paired_prop.qmd` | 105 | `**The {PropCIs} package** offers the  diffpropci.Wald.mp  and  diffpropci.mp  functions fo...` |
| `R/ci_for_paired_prop.qmd` | 107 | `**The {MKinfer} package** provides  binomDiffCI()  with a  paired  argument to cater for p...` |
| `R/ci_for_paired_prop.qmd` | 109 | `**The {ExactCIdiff} package** produces exact CIs for paired RD with the  PairedCI()  funct...` |
| `R/ci_for_paired_prop.qmd` | 141 | `### Example code for {contingencytables}` |
| `R/ci_for_paired_prop.qmd` | 162 | `### Example code for {contingencytables}` |
| `R/ci_for_paired_prop.qmd` | 185 | `### Example code for {contingencytables}` |
| `R/ci_for_poissonrate.qmd` | 21 | `Package to use for EAIR CIs {ratesci}. For more information see [here](https://petelaud.gi...` |
| `R/ci_for_prop.qmd` | 73 | `Most of these packages require just the number of events (numerator number of successes) &...` |
| `R/ci_for_prop.qmd` | 75 | `**The {cardx} package** includes a separate function for each method. Alternatively, you c...` |
| `R/ci_for_prop.qmd` | 77 | `**The {PropCIs} package** contains separate functions to produce CIs for various methods, ...` |
| `R/ci_for_prop.qmd` | 79 | `**The {ratesci} package** includes the  rateci()  function which produces a wide selection...` |
| `R/ci_for_prop.qmd` | 81 | `**The {DescTools} package** has a function  BinomCI()  that produces a variety of methods.` |
| `R/ci_for_prop.qmd` | 83 | `**The {cicalc} package** ... \[TBC\]` |
| `R/ci_for_prop.qmd` | 85 | `**In the {Hmisc} package,**  binconf()  produces CIs using either the Clopper-Pearson, Wil...` |
| `R/ci_for_prop.qmd` | 159 | `A recent improvement to the Wilson Score method introduces a skewness correction in order ...` |
| `R/ci_for_prop.qmd` | 188 | `The table below (from {ratesci}) includes two versions of the mid-P interval, one derived ...` |
| `R/ci_for_prop.qmd` | 214 | `The Blaker 'exact' CI matching SAS output (to at least 7 dps) may be obtained as follows f...` |
| `R/ci_for_prop.qmd` | 227 | `Here is an example of the adjusted Wilson interval from {cardx}:` |
| `R/ci_for_prop.qmd` | 249 | `The output from some of the {cardx} functions (e.g.  proportion_ci_wilson() ) and  proport...` |
| `R/ci_for_prop_stratified.qmd` | 41 | `- [{ratesci}](https://cran.r-project.org/package=ratesci) -  scoreci(..., stratified = TRU...` |
| `R/ci_for_prop_stratified.qmd` | 42 | `- [{cicalc}](https://cran.r-project.org/web/packages/cicalc/index.html) -  ci_prop_diff_mn...` |
| `R/ci_for_prop_stratified.qmd` | 43 | `- [{sasLM}](https://cran.r-project.org/web/packages/cicalc/index.html) -  RDmn(), RRmn() a...` |
| `R/ci_for_prop_stratified.qmd` | 44 | `- [{metalite.ae}](https://cran.r-project.org/web/packages/cicalc/index.html) -  rate_compa...` |
| `R/ci_for_prop_stratified.qmd` | 109 | `## Example code for {ratesci}` |
| `R/ci_for_prop_stratified.qmd` | 151 | `## Example code for {cicalc}` |
| `R/friedman_test.qmd` | 51 | `### Base R {stats}` |
| `R/friedman_test.qmd` | 53 | `To run a Friedman's test in R you can use the {stats} package. This will return the chi-sq...` |
| `R/logistic_regr.qmd` | 177 | `## {emmeans}` |
| `R/logistic_regr.qmd` | 179 | `Here we will use {emmeans} to output the log-odds of weight gain for treatment 1 and treat...` |
| `R/logistic_regr.qmd` | 245 | `## {gmodels}` |
| `R/logistic_regr.qmd` | 247 | `{gmodels} is an alternative package to create contrasts instead of \<emmeans\>, you can us...` |
| `R/mcnemar.qmd` | 17 | `## Example Code using {stats}` |
| `R/mcnemar.qmd` | 31 | `## Example Code using {coin}` |
| `R/mcnemar.qmd` | 65 | `Another package that is sometimes used to calculate McNemar is {epibasix}. *This package i...` |
| `R/mcnemar.qmd` | 69 | ` stats::mcnemar.test  and  coin::mh_test  are both sutiable options for calculating McNema...` |
| `R/nparestimate.qmd` | 15 | `There are several packages covering this functionality. However, we will focus on the wilc...` |
| `R/survival.qmd` | 93 | `There are multiple ways to output the log-rank test. The survdiff() function from {surviva...` |
| `R/survival.qmd` | 95 | `You can also use {survminer} package as shown below or {ggsurvfit} package using add_pvalu...` |
| `R/survival.qmd` | 132 | `NOTE: if using {survival} package version 3.8.0 the below code works correctly (specifical...` |
| `R/tipping_point.qmd` | 456 | `**Note:** here we are adding some parallelisation using {furrr} to speed things up.` |
| `R/wilcoxonsr_hodges_lehman.qmd` | 47 | `### {stats} Examples: Exact/Non exact and with/without continuity correction {.unnumbered}` |
| `R/wilcoxonsr_hodges_lehman.qmd` | 117 | `### {Coin} examples using various methods {.unnumbered}` |
| `R/xgboost.qmd` | 15 | `-   [{tidymodels}](https://www.tidymodels.org/)` |
| `R/xgboost.qmd` | 16 | `-   [{xgboost}](https://cran.r-project.org/web/packages/xgboost/index.html)` |
| `R/xgboost.qmd` | 17 | `-   [{caret}](https://cran.r-project.org/web/packages/caret/index.html)` |
| `R/xgboost.qmd` | 19 | `{tidymodels} and {caret} easy ways to access xgboost easily. This example will use {tidymo...` |
| `R/xgboost.qmd` | 23 | `Data used for this example is  birthwt  which is part of the {MASS} package. This data-set...` |

## ERROR: Grid tables are not supported (30)

**Fix:** Convert to a pipe table, or a `::: {.list-table}` div (each row a top-level list item, each cell a nested item).

| File | Line | Source |
|---|---|---|
| `Comp/r-sas-wilcoxonsr_HL.qmd` | 15 | `╭─▶ +-----------------------------------------------------+----------------+--------------...` |
| `Comp/r-sas weighted logrank.qmd` | 38 | `╭─▶ +--------------------------------+--------------------+----------------------+--------...` |
| `Comp/r-sas weighted logrank.qmd` | 64 | `╭─▶ +-----------------------------------------------+----------------+--------------------...` |
| `Comp/r-sas_anova.qmd` | 17 | `╭─▶ +----------+----------------+------------------+---------------+----------------------...` |
| `Comp/r-sas_anova.qmd` | 78 | `╭─▶ +------------------------+-------------+-------------+-------------+` |
| `Comp/r-sas_binomial_test.qmd` | 16 | `╭─▶ +-----------------------------------------------------+----------------------+--------...` |
| `Comp/r-sas_binomial_test.qmd` | 36 | `╭─▶ +---------------------------------------+------------------------+--------------------...` |
| `Comp/r-sas_binomial_test.qmd` | 80 | `╭─▶ +----------------------------------------+------------------------+-------------------...` |
| `Comp/r-sas_ci_for_2indep_prop.qmd` | 17 | `╭─▶ +---------------------------------------------------------------+---------------------...` |
| `Comp/r-sas_ci_for_2indep_prop.qmd` | 115 | `╭─▶ +------------------------------------------------+------------------------------------...` |
| `Comp/r-sas_ci_for_2indep_prop.qmd` | 153 | `╭─▶ +------------------------------------------------+---------------------------+--------...` |
| `Comp/r-sas_correlation.qmd` | 7 | `╭─▶ +-------------------------+-----------------------------------+-----------------------...` |
| `Comp/r-sas_correlation.qmd` | 39 | `╭─▶ +-------------------------+-----------------------+--------------+--------------------...` |
| `Comp/r-sas_jonckheere.qmd` | 7 | `╭─▶ +----------------------------------------------------------------------------+--------...` |
| `Comp/r-sas_psmatch.qmd` | 17 | `╭─▶ +-------------------------------------------------------+-----------------------------...` |
| `Comp/r-sas_psmatch.qmd` | 101 | `╭─▶ +----------------------------+--------------------------------------------------------...` |
| `Comp/r-sas_psweight.qmd` | 15 | `╭─▶ +-------------------+-----------------------------------------------------------------...` |
| `Comp/r-sas_psweight.qmd` | 55 | `╭─▶ +----------------------------+--------------------------------------------------------...` |
| `Comp/r-sas_recurrent_events.qmd` | 15 | `╭─▶ +---------------------------------------------+---------------------------------------...` |
| `Comp/r-sas_recurrent_events.qmd` | 65 | `╭─▶ +--------------------------------------------+--------------------------------+-------...` |
| `Comp/r-sas_survival_aft.qmd` | 36 | `╭─▶ +-----------------------------+-----------------+-----------------------------------+` |
| `minutes/meetings/2023-03-13.qmd` | 83 | `╭─▶ +----------------------------------------------------------------------------------+--...` |
| `non_website_content/Conferences 2023 archive.qmd` | 9 | `╭─▶ +----------------------------------------------------------------------------------+--...` |
| `R/Weighted-log-rank.qmd` | 498 | `╭─▶ +------------------------+--------------------------------------------------+---------...` |
| `SAS/ci_for_paired_prop.qmd` | 27 | `╭─▶ +-----------------------+---------------+---------------+---------------+` |
| `SAS/ci_for_paired_prop.qmd` | 40 | `╭─▶ +-----------------------+---------------+---------------+---------------+` |
| `SAS/ci_for_paired_prop.qmd` | 65 | `╭─▶ +-----------------------+---------------+---------------+---------------+` |
| `templates/multi_language_template.qmd` | 17 | `╭─▶ +-----------------------------------------------+-------------------------+-----------...` |
| `templates/multi_language_template.qmd` | 25 | `╭─▶ +-----------------------------------+-----------------------------------+-------------...` |
| `templates/multi_language_template.qmd` | 162 | `╭─▶ +------------------------------------+----------+------------+----------+----------+` |

## ERROR: Parse error (21)

**Fix:** Usually a knock-on of another error in the same file (e.g. image path with a space, or grid tables). Fix the primary error first and re-check.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas_ci_for_prop_stratified.qmd` | 19 | `- [{](petelaud/ratesci:%20Confidence%20intervals%20and%20tests%20for%20comparison%20of%20r...` |
| `Comp/r-sas_mcnemar.qmd` | 80 | `:::` |
| `Comp/r-sas_tobit.qmd` | 18 | ` ` |
| `contribution/package_review.qmd` | 47 | `:::` |
| `contribution/package_review.qmd` | 53 | `### {pairwiseCI}` |
| `publication/conference.qmd` | 31 | `  PSI Conference                         15-17th June      Belfast, Ireland            Mar...` |
| `R/ci_for_prop.qmd` | 163 | `as_tibble()` |
| `R/ci_for_prop.qmd` | 192 | `as_tibble(rownames = "Method")` |
| `R/ci_for_prop.qmd` | 220 | `as_tibble()` |
| `R/ci_for_prop.qmd` | 225 | `Continuity adjustments (at a magnitude of $\gamma / N$ where conventionally $\gamma = 0.5$...` |
| `R/ci_for_prop_stratified.qmd` | 48 | `- The approximate Normal method is also available in the {[contingencytables](https://cran...` |
| `R/ci_for_prop_stratified.qmd` | 145 | `ratesci_out1$estimates[, 1:3]` |
| `R/ci_for_prop_stratified.qmd` | 175 | `c(cicalc_out$conf.low, cicalc_out$estimate, cicalc_out$conf.high)` |
| `R/ci_for_prop_stratified.qmd` | 235 | `saslm_out$Common[c(4,3,5)]` |
| `R/logistic_regr.qmd` | 252 | `mutate(dose_id2 = as.factor(lung$dose_id))` |
| `R/nparestimate.qmd` | 33 | `all$treat <- treat` |
| `R/nparestimate.qmd` | 49 | `wt$conf.int` |
| `R/survival_csh.qmd` | 109 | `-   In  survival::coxph()  the default method for handling ties is  ties = 'efron' . To ma...` |
| `R/survival_csh.qmd` | 125 | `:::` |
| `SAS/glmm.qmd` | 182 | `The example below is done using GHQ with n=5 points, but it also works for Laplace approxi...` |
| `SAS/logistic-regr.qmd` | 228 | `With the EFFECT option, dose_id has 3 levels, and so needs 2 design variables (β1 and β2)....` |

## ERROR: Unclosed Double Quote (7)

**Fix:** Find the stray `"` in the flagged line and close/escape it (`\"`).

| File | Line | Source |
|---|---|---|
| `minutes/meetings/2023-06-19.qmd` | 59 | `1\) Write a short message for Molly winning Poster prize. Just something in third person l...` |
| `minutes/meetings/2024-09-09.qmd` | 78 | `Michael Rimler is putting together a repo containing information about "Open Source Techno...` |
| `R/glmm.qmd` | 192 | `Additionally, FDA \[5\] advises "sponsors to consider using of robust SE method such as th...` |
| `SAS/cmh.qmd` | 181 | `Created using : SAS release:9.04.01M7P08062020"` |
| `SAS/count_data_regression.qmd` | 122 | `Created using : SAS release:9.04.01M7P08062020"` |
| `SAS/logistic-regr.qmd` | 523 | `Created using : SAS release:9.04.01M7P08062020"` |
| `SAS/summary_skew_kurt.qmd` | 45 | `By default, SAS  PROC MEANS  uses VARDEF option "DF". The other options are "N", "WEIGHT",...` |

## ERROR: Indented code blocks are not supported (4)

**Fix:** Use fenced code blocks instead of 4-space indentation; un-indent text that was not meant as code.

| File | Line | Source |
|---|---|---|
| `contribution/package_review.qmd` | 63 | `<p style="color:blue;">` |
| `minutes/meetings/2024-03-11.qmd` | 48 | `It can be very useful to test multiple packages if they are able to do slightly different ...` |
| `minutes/meetings/2025-01-13.qmd` | 62 | `-   PHUSE -- SDEs / Conferences..... Volunteers..` |
| `R/rbmi_continuous_joint.qmd` | 48 | `* MAR (Missing At Random)` |

## ERROR: Bibliography parse failure (duplicate key) (3)

**Fix:** Remove or rename the duplicate `tango1998` entry in `SAS/references.bib`.

| File | Line | Source |
|---|---|---|
| `SAS/ci_for_2indep_prop.qmd` | NA |  |
| `SAS/ci_for_poissonrate.qmd` | NA |  |
| `SAS/ci_for_prop_stratified.qmd` | NA |  |

## ERROR: Spaces in link targets (1)

**Fix:** Rename the image to remove spaces (best), or use `%20` / angle brackets: `![](<../images/x/my file.png>)`. The survival_aft images were renamed by the user and the references updated.

| File | Line | Source |
|---|---|---|
| `(unknown)` | 279 | `![](../images/weighted_log_rank/peto peto.png){fig-align='center' width=40%}` |

## ERROR: Triple star emphasis disallowed (1)

**Fix:** Replace `***text***` with `*__text__*`.

| File | Line | Source |
|---|---|---|
| `minutes/meetings/2025-01-13.qmd` | 33 | `***Communication***` |

## WARNING: HTML element converted to raw HTML (13)

**Fix:** Warning only. Replace with Markdown, or wrap deliberately in a `{=html}` raw block if the HTML is intended.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas_negbin.qmd` | 73 | `  Attribute   SAS <br>  PROC GENMOD    R <br> MASS::glm.nb    Note  ` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 18 | `  Skewness, Type 1   [Yes](../R/summary_skew_kurt.html#e1071)        [Yes](../SAS/summary_...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 19 | `  Skewness, Type 2   [Yes](../R/summary_skew_kurt.html#e1071)   [Yes](../SAS/summary_skew_...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 20 | `  Skewness, Type 3   [Yes](../R/summary_skew_kurt.html#e1071)        [No](../SAS/summary_s...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 31 | `  Kurtosis, Type 1   [Yes](../R/summary_skew_kurt.html#e1071)        [Yes](../SAS/summary_...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 32 | `  Kurtosis, Type 2   [Yes](../R/summary_skew_kurt.html#e1071)   [Yes](../SAS/summary_skew_...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 33 | `  Kurtosis, Type 3   [Yes](../R/summary_skew_kurt.html#e1071)        [No](../SAS/summary_s...` |
| `Comp/r-sas_summary_skew_kurt.qmd` | 34 | `  Kurtosis, Pearson's   [Yes](../R/summary_skew_kurt.html#moments)        [No](../SAS/summ...` |
| `R/Clustering_Knowhow.qmd` | 19 | `![](../images/Clustering/clustering_ex.PNG) <br>` |
| `R/Clustering_Knowhow.qmd` | 36 | `One of the popular centroid based clustering technique is K means Clustering. <br>` |
| `R/Clustering_Knowhow.qmd` | 62 | `We will repeat the 4th and 5th steps until no further switching of data points between two...` |
| `R/Clustering_Knowhow.qmd` | 115 | `<br>` |
| `R/Clustering_Knowhow.qmd` | 118 | `To create cluster with categorical or ordinal variable we can use k-Medoid clustering. <br...` |

## WARNING: Body link references missing document (5)

**Fix:** Fix the link path/extension, or ensure the target .qmd is in the render set.

| File | Line | Source |
|---|---|---|
| `contribution/contribution.qmd` | 29 | `-   [Comparing Languages Template](../templates/multi_language_template.qmd)` |
| `contribution/contribution.qmd` | 35 | `If you need any assistance with setting up your workspace, do not hesitate to contact [\@D...` |
| `contribution/get_started.qmd` | 159 | `Now you can add and edit various files within the CAMIS project. If you are looking for te...` |
| `contribution/get_started.qmd` | 159 | `Now you can add and edit various files within the CAMIS project. If you are looking for te...` |
| `SAS/wilcoxonsr_HL.qmd` | 7 | `Similarily to what has been presented in R, we will explore the options of Wilcoxon Signed...` |

## WARNING: Bracketed text without attribute block (empty span) (3)

**Fix:** Escape literal brackets as `\[text\]`, or add `{.class}` if a span was intended.

| File | Line | Source |
|---|---|---|
| `R/nonpara_wilcoxon_ranksum.qmd` | 188 | `The  asht::wmwTest()  function calculates the Wilcoxon-Mann-Whitney test (normal approxima...` |
| `R/nonpara_wilcoxon_ranksum.qmd` | 188 | `The  asht::wmwTest()  function calculates the Wilcoxon-Mann-Whitney test (normal approxima...` |
| `SAS/survival_csh.qmd` | 16 | `As this document aims to provide syntax for estimating and testing cause-specific hazard r...` |

## WARNING: Doubled curly braces are not supported (2)

**Fix:** Escape (`\{\{...\}\}`) or put in backticks.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas_glimmix.qmd` | 424 | `   {{sas}}` |
| `Comp/r-sas_glmm.qmd` | 571 | `   {{sas}}` |

## WARNING: Navbar references missing document (2)

**Fix:** Fix hrefs in `_quarto.yml` to point to existing files or include them in the render set.

| File | Line | Source |
|---|---|---|
| `_quarto.yml` | 22 | `href: publication/conference.qmd` |
| `_quarto.yml` | 43 | `href: contribution/package_review.qmd` |

## WARNING: Referenced resource not found (2)

**Fix:** Fix the image/resource path or add the missing file.

| File | Line | Source |
|---|---|---|
| `SAS/jonchkheere_terpstra.qmd` | 71 | `![Test Result 1](../../CAMIS/images/jonchkheere_terpstra/result1.png "Test Result 1")` |
| `SAS/jonchkheere_terpstra.qmd` | 124 | `![Test Result 2](../../CAMIS/images/jonchkheere_terpstra/result2.png "Test Result 2")` |

## WARNING: Callout title given twice (1)

**Fix:** Remove either the `title=` attribute or the heading inside the callout.

| File | Line | Source |
|---|---|---|
| `Comp/r-sas-python_survey-stats-summary.qmd` | 28 | `╭─▶ ::: {.callout-note collapse="true" appearance="minimal" title="Show Code"}` |

## WARNING: Listing configures categories but items have none (1)

**Fix:** Add `categories:` to the posts, or set `categories: false` in the listing.

| File | Line | Source |
|---|---|---|
| `minutes/index.qmd` | 11 | `categories: unnumbered` |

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
