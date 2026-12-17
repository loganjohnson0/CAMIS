# q2 render performance

Branch: `q2-render-performance` (from `q2-render-fixes`). Started 2026-12-15, q2 2.0.52. All changes are uncommitted working-tree edits.

## Goal

Reduce render time and memory use for the two slow documents, `R/rbmi_continuous_joint.qmd` and `R/tipping_point.qmd`.

## Status at a glance (reviewed 2026-12-15)

| Document | Change made | Time | Memory | Verdict |
|---|---|---|---|---|
| rbmi_continuous_joint | First attempt: CR/JR/CIR fits moved to 3 mirai workers, overlapping the MAR fit | chunk sum 275 s -> 70 s (93 s wall) | worse: 4 concurrent Stan processes at about 590 MB each, against 1 | Superseded. The three fits were redundant (finding 2). |
| rbmi_continuous_joint | **Current:** one seeded fit, CR/JR/CIR through `impute(update_strategy = )`, no mirai | chunk sum 275 s -> 90 s (112-119 s wall) | one R process, as in the baseline | Keep. 20 s slower than the mirai version, with a quarter of the processes and reproducible output. |
| tipping_point | furrr -> mirai for the delta grids | no real change: v2 78-84 s vs 88 s, v1 10 s vs 13 s | not measured before; about 370 MB per worker x 19 now | Neutral. The backend was never the bottleneck. |
| tipping_point | **Current:** `visits = "7"` in the grid function | v2 grid 78-84 s -> 43-44 s, v1 10 s -> 6-7 s | no change | Keep. |
| tipping_point | MAR imputation object cached in `_rds_cache/` | warm cache saves the 51 s fit | no change | Helps local re-renders only; the cache is gitignored, so CI never has it. |

Current totals, each file rendered alone: rbmi_continuous_joint 90 s chunk sum (baseline 275 s); tipping_point 120 s cold cache and 75 s warm (baseline 174 s). The branch is still **not safe to commit** (see "Before committing"). The gains came from doing less work, not from a different parallel backend.

## Re-evaluation (2026-12-15, fresh look)

Measurements are in the last log entry. No project file other than this one was changed.

**Main finding: the slow "MCMC fit" is mostly a C++ compile.** rbmi 1.6.1 compiles its Stan model at run time and keeps it in `getOption("rbmi.cache_dir")`. The default is a temp folder that belongs to one R process (the environment variable `RBMI_CACHE_DIR` overrides it), so every render compiles the model again. In a fresh R process the compile took 44 s and the sampling 6.4 s. With a cache directory left by an earlier process the model loaded in 0.9 s and the posterior draws were the same.

| Rendered alone | Current | With a populated model cache (measured) | Plus steps 2-3 (estimate) |
|---|---|---|---|
| rbmi_continuous_joint, chunk sum / wall | 90 s / 112-119 s | 51 s / 79 s | about 38 s chunk sum |
| tipping_point, cold `_rds_cache`, chunk sum / wall | 120 s / 142 s | 80 s / 103 s | about 65 s chunk sum |

Full project render in the current state: 350 s wall. The two documents were the last to finish, so they set the end of the render.

Next steps, re-ranked by measured size:

1. **Keep the compiled Stan model between R processes.** One line, for example `options(rbmi.cache_dir = tools::R_user_dir("rbmi", "cache"))` in `.Rprofile`, or `RBMI_CACHE_DIR` in the environment. Saves about 40 s per document rendered alone, and more in a full render, where the two compile chunks stretched to 92 s and 117 s under load (the effect on full-render wall time is not yet measured). No change to the pages or their results. Caveats: the rbmi help page (`?"rbmi-settings"`) warns that several R processes sharing one cache folder could in theory interfere while writing, so compile the model once before a full render (any small `draws()` call does it) and let the documents only read. A CI runner starts with an empty folder, so CI gains only if the workflow restores that folder.
2. **rbmi_continuous_joint: `visits = "7"` and `.validate = FALSE` in the hidden `evaluate_mnar()`.** The three chunks are 8.8-10.0 s each; the `analyse()` call inside drops from 6.5 s to 2.6 s. About 12 s in total, in hidden code only, and the page shows visit-7 rows only. `trt_7` was checked identical; the `lsm_*_7` rows were not compared.
3. **tipping_point: `.validate = FALSE` in `perform_tipp_analysis()`** (3.20 s -> 2.59 s per grid task, 19% of the 44 s grid) **and `visits = "7"` in the two remaining all-visit `analyse()` chunks** (6.5 s and 6.7 s -> about 3.3 s each). Both edit code the reader sees.
4. **Then reconsider `_rds_cache/`.** With step 1 the fit chunk is under 10 s, so the hand-written `imputeObj` cache saves at most that on a warm local render. Removing it drops about 35 lines of hidden code and the `here` and `rlang` dependencies.
5. What remains after that is the v2 grid: 144 grid points x 500 imputations at about 2.6 s of CPU per point, most of it rbmi's own data handling (profile in the log). Going lower means fewer grid points or imputations, or bypassing `rbmi::analyse()`; both change what the page teaches.

Not worth pursuing: sharing a `drawObj` between the documents (old step 4; the fit is about 7 s once step 1 is done), parallel MCMC chains (sampling is only 6 s), capping workers for speed (it only bounds memory), mori or mizu.

Corrections to other sections of this file:

- "The MCMC fit is now 55% of the document" (log): the compile is about 49% of it and the sampling about 7%.
- `.validate = FALSE` saves about 0.6 s per `analyse()` call, not 2 s (finding 4).
- `delta_5_comparison` takes 0.13 s. Only two all-visit `analyse()` chunks remain in tipping_point (`MAR_analysis_model_with_delta_adjustment`, `analysis_model_with_scaled_delta_adjustment`).
- `--cache` and `--cache-refresh` are accepted by `q2 render` but have no effect in q2 (embedded docs, `guides/authoring/knitr.md`).
- Finding 5: the CPU is an Intel Core Ultra 7 265 (20 cores, 20 threads, a mix of performance and efficiency cores), so 19 workers are not 19 equal cores.
- Timing hook: rows are keyed by file name without the folder, so in a project render `R/tipping_point.qmd` and `SAS/tipping_point.qmd` share a name (also `ci_for_2indep_prop`). It also prints a harmless `appending column names to file` warning once per document.
- Open: the baseline's CR, JR and CIR chunks took 62-87 s each, but a repeat `draws()` in the same fresh process took 6.4 s here with no recompile. rstan did print "recompiling to avoid crashing R session" when refitting in the Positron console, so recompiles inside one session happen under conditions that were not traced.

## Project setup relevant to speed

- `_quarto.yml` sets `execute: freeze: auto`, so unchanged documents are not re-executed. `_freeze/R/<doc>` holds frozen results.
- `utils/quarto_check_pkg_dependencies.R` runs as a pre-render script. For each `.qmd` it compares the packages found by `renv::dependencies()` (hash taken from `renv.lock`) with `data/quarto_pkg_dependencies.csv`, and deletes that document's `_freeze` folder when they differ. Every document with `python` in its path is treated as depending on every line of `requirements.txt`.
- CI (`.github/workflows/`) runs on `ubuntu-24.04`, installs `requirements.txt` with pip, restores R packages from `renv.lock`, then runs `quarto render`. Timings below are from a 20-core Windows machine; a standard GitHub runner has far fewer cores, so `availableCores(omit = 1)` gives about 3 workers there, not 19.
- `q2 render` options of interest: `--cache`, `--cache-refresh`, `--use-freezer`, `--no-clean`, `--dry-run` (parse-only, fast), `-v`.

## Measuring: per-chunk timing hook

- `utils/chunk_timing.R` appends `file,label,seconds` per executed chunk to a CSV.
- `.Rprofile` sources it only when env var `CAMIS_CHUNK_TIMING` is set to a CSV path. Normal renders are unaffected.
- Usage: `CAMIS_CHUNK_TIMING=timing.csv q2 render R/tipping_point.qmd`
- To force execution, move the document's `_freeze/R/<doc>` folder aside first (it is regenerated).
- Caveat: rendering several files in one call runs them concurrently, so they share CPU and write to the same CSV. Time files separately for clean numbers.
- Limits: the hook records elapsed time only (no memory), and time spent waiting on a background mirai is attributed to whichever chunk collects it. The timing CSVs from the runs below were not kept, so those numbers cannot be re-derived from files in the repo.

## Baseline (before any change; both files rendered together, about 298 s wall)

Baseline code: `tipping_point.qmd` used `furrr::future_pmap()` with `future::plan(multisession)`; `rbmi_continuous_joint.qmd` ran four `method_bayes()` MCMC fits (MAR, CR, JR, CIR; `n_samples = 500`, `warmup = 500`, `thin = 10`) plus one approximate-Bayes fit, sequentially.

| File | Chunk | Seconds |
|---|---|---|
| tipping_point | MAR_v2_tipping_point_analysis | 88 |
| rbmi_continuous_joint | MNAR CR - evaluate | 87 |
| rbmi_continuous_joint | MNAR CIR - evaluate | 64 |
| rbmi_continuous_joint | MNAR JR - evaluate | 62 |
| tipping_point | MAR_imputation_model | 53 |
| rbmi_continuous_joint | MAR - draw step | 50 |
| tipping_point | MAR_v1_tipping_point_analysis | 13 |

- Summed chunk time: rbmi_continuous_joint 275 s (29 chunks), tipping_point 174 s (43 chunks).
- The top six chunks are about 400 s; all other chunks are under 7 s each. A few chunks dominate.

## What changed (git working tree)

- `.Rprofile`, `utils/chunk_timing.R` (new): opt-in timing hook.
- `.gitignore`: ignores `_rds_cache/`.
- `R/rbmi_continuous_joint.qmd`: new hidden chunk `MNAR - launch parallel fits` defines `run_mnar()` (draws + impute + analyse + pool for one strategy), starts `mirai::daemons(3)` and a `mirai_map()` over CR/JR/CIR just before the MAR draw step. `MNAR CR - evaluate` collects (`mnar_jobs[]`) and calls `daemons(0)`; the JR and CIR evaluate chunks only pick out results. About 170 lines of repeated hidden code were removed. `imputeObj` is set from the CIR fit because Appendix 1 uses it.
- `R/tipping_point.qmd`: `library(future)`/`library(furrr)` replaced by `library(mirai)`. `daemons(availableCores(omit = 1))`, then `everywhere()` loads dplyr/rbmi and sends `imputeObj`, `vars_analyse` and `perform_tipp_analysis` to each worker once; each grid row is one `mirai_map()` task; `daemons(0)` after the v2 grid. The MAR fit is wrapped in an on-disk cache keyed by `rlang::hash()` of data, ICE data, vars, method and rbmi version, with `set.seed(12345)` moved inside the fit branch.
- Side effects, none intended: `renv.lock`, `requirements.txt`, `data/quarto_pkg_dependencies.csv`, two PNGs under `R/tipping_point_files/`, and 19 deleted `_freeze` entries. See "Before committing".

## Findings from the review (measured 2026-12-15, R 4.6.1, rbmi 1.6.1, mirai 2.7.4)

1. **The MCMC fits are not reproducible, and this is the cause of the unexplained result differences.** `control_bayes()` has `seed = sample.int(.Machine$integer.max, 1)` as its default, and that is evaluated when `method` is built, which in both documents happens before `set.seed(12345)`. Two MAR fits run with the same `set.seed()` gave different posterior samples. This explains the earlier notes that CR moved from -2.389 to -2.397 and the tipping delta from 2.284 to 2.348; it is Monte Carlo noise, not the environment and not parallelism. The comment in the new hidden chunk ("same seed ... so results are unchanged") is therefore not accurate. Fix: `control_bayes(warmup = 500, thin = 10, seed = 12345)`.
2. **The CR, JR and CIR fits repeat the MAR fit.** With an explicit Stan seed, the MAR and CR `draws()` posterior samples were bit-identical, and `impute(drawObj_MAR, references = ..., update_strategy = <dat_ice with strategy "CR">)` produced imputations bit-identical to a separate CR fit. The strategy only matters at `impute()` here because all post-discontinuation outcomes are missing. So the document needs one MCMC fit, not four. `impute()` took 2.5 s and `analyse()` about 6-8 s per strategy.
3. **Both documents fit the same model.** Same data, ICE data, `vars` and `method`. One cached `drawObj` (12 MB serialized) could serve both, so a full local render would run one MCMC fit in total instead of five.
4. **A tipping-point task is 6.5 s, and half of it is avoidable.** One `analyse()` call over 500 imputations took 6.5 s; `delta_template()` took 0.06 s (so hoisting it out of the function, suggested earlier, gains nothing). `ancova` fits all four visits but only `trt_7` is used. Passing `visits = "7"` to `analyse()` cut the call to 3.3 s with identical `trt_7` estimate, CI and p-value. `.validate = FALSE` saved a further 2 s or so in one measurement (not profiled carefully).
5. **The grids do not scale to 19 workers.** 156 tasks x 6.5 s is about 1,000 CPU-seconds, or 53 s on 19 ideal workers; the grids took 88-94 s. Worker start-up, package loading and slower per-core speed under full load are the likely reasons, but this was not broken down.
6. **Memory went up, not down.** A worker holding a finished Stan fit used about 590 MB (process working set). A tipping-point worker with dplyr, rbmi and `imputeObj` loaded used roughly 370 MB (rough single measurement), so 19 workers is around 7 GB. `imputeObj` is 14 MB serialized and 85 MB by `object.size()`; it is a list of 500 imputations, each a list of 172 small per-subject lists, plus an R6 `longdata` object. It is not a set of data frames as stated earlier.

## How mirai, mori and mizu fit these two documents

Sources: https://mirai.r-lib.org/llms.txt, https://mori.r-lib.org/llms.txt, https://shikokuchuo.net/mizu/ (mizu 0.1.1, lifecycle experimental). Only mirai is installed; mori and mizu statements below come from their documentation and are untested here.

| Package | Role | Where it fits here |
|---|---|---|
| mirai | Async tasks on background R processes over sockets; also reaches remote machines. About 100 microseconds per task round trip. | Already in use. Good for a few long tasks (a fit running behind other chunks). Dispatch overhead for 156 tasks is about 16 ms, which is irrelevant next to 3-6 s tasks. |
| mori | `share()` writes atomic vectors, lists and data frames into OS shared memory once; any serialization path (mirai, mizu, parallel) then carries a small reference and workers map the same pages read-only. Environments and closures are not shared. | Would remove the per-worker copy of the imputations (up to 85 MB x 19 = 1.6 GB). It cannot share the R6 `longdata` part, and the gain is small next to each worker's 300 MB of R and packages. Worth it only if the data is first reshaped into a few large vectors or one data frame. |
| mizu | Same-machine task pools and `mizu_map()` over shared memory, with work stealing, chunking (`.n_chunks`), `.template` for atomic results written straight to shared memory, per-element RNG streams (`.seed`), at most 64 workers. The default launcher passes on `.libPaths()`. Accepts mori-shared objects as references. | Its advantage is sub-microsecond dispatch, which matters for many tiny tasks. The current design has few large tasks, so swapping `mirai_map()` for `mizu_map()` would not change the timing. It becomes the right tool only if the work is cut finer (below). |

How they could work together, in increasing order of effort:

- **Current granularity (grid point = task):** mirai alone is sufficient. mori and mizu add dependencies for no measurable gain.
- **Fine granularity (grid point x imputation = 78,000 tasks of a few ms):** this is where the three combine. `mori::share()` a stacked data frame of the 500 imputed datasets once; `mizu_map()` over the grid with a numeric `.template`, or nested maps over imputations, so work stealing balances uneven cores; mirai stays for anything long-running or remote. `mirai_map()` has no chunking, so 78,000 tasks would cost about 8 s in dispatch alone, which mizu avoids. This requires bypassing `rbmi::analyse()` (via `extract_imputed_dfs()` and `as_analysis()`), which works against the purpose of a tutorial about rbmi.
- **No parallelism at all:** the ANCOVA design matrix (BASVAL, GENDER, THERAPY) is fully observed, so it is the same for every imputation and every delta. One QR decomposition and a matrix of responses would give the whole 144-point grid in well under a second. Again this replaces the rbmi workflow the page is teaching, so it is noted as the theoretical floor, not a recommendation.

Practical risks of adopting mori or mizu now: neither is in `renv.lock`; mizu is experimental at 0.1.1; both are same-machine only (fine for CI). Adding either to a `.qmd` invalidates only that document's `_freeze` entry. The earlier note that installing a package clears many caches was wrong: the python caches were cleared by the `requirements.txt` change.

## Recommended next steps (in order of value)

Superseded by the re-ranked list under "Re-evaluation" above; kept for history.

1. **Fix reproducibility**: pass `seed = 12345` to `control_bayes()` in both documents. Without this no before/after comparison of results is meaningful. Done in both documents (see log).
2. **Done (see log).** **rbmi_continuous_joint: one fit, three `impute(update_strategy = )` calls.** Removes the mirai chunk, the worker processes and the `run_mnar()` duplication. Expected: 1 process instead of 4 (about 0.6 GB instead of about 2.4 GB), CPU time down by about three fits. Wall time would be the MAR fit plus about 10 s per strategy, so roughly 80-90 s of chunk time against 70 s now; running the three cheap impute/analyse steps through `mirai_map()` would bring it back to about 70 s if that matters. It also matches the visible tutorial text, which already shows only the `dat_ice` and `impute()` changes.
3. **Done (see log); grids halved as expected.** **tipping_point: `visits = "7"` in `perform_tipp_analysis()`.** Expected to roughly halve both grids (88-94 s -> about 45-50 s here; proportionally more seconds saved on a 3-worker CI runner, where the grids would otherwise take several minutes). Not yet measured in a full render.
4. **Share one cached `drawObj` between the two documents**, keyed as now but stored before `impute()`. Benefits local iteration only.
5. **Cap workers** (for example `min(availableCores(omit = 1), 8)`) to bound memory at about 3 GB, and re-time; finding 5 suggests little is lost.
6. Only if still too slow: the mori + mizu fine-grained design above, or fewer imputations / a coarser grid (changes content).

Smaller mirai points, if mirai stays: `x[.stop]` cancels remaining tasks on first error; return only what is needed since results are serialized back; `daemons(seed = )` is unnecessary while the grid tasks are deterministic.

## Before committing

- **mirai is not in `renv.lock`** (nor is nanonext). CI restores from the lockfile, so both documents would fail there. `data/quarto_pkg_dependencies.csv` records mirai's hash as `4.6.1`, the R-version fallback used for packages missing from the lockfile.
- `renv.lock` now says R 4.6.1 (was 4.5.3) and Python 3.12.6 (was 3.12.7). These came from the local machine and are unrelated to this work; CI uses the lockfile's R version.
- `requirements.txt` gained `pywin32`, `pywinpty`, `setuptools` and `wheel`. The first two are Windows-only and would break `pip install -r requirements.txt` on the Ubuntu runner. This change is also what deleted the 16 `_freeze/python/*` entries and `_freeze/Comp/r-sas-python_survey-stats-summary`.
- `_freeze/R/rbmi_continuous_joint` and `_freeze/R/tipping_point` are deleted and were not regenerated, so CI would have to execute both documents. Render them and commit the new freeze output once the code is final.
- Suggested clean-up: `git checkout -- requirements.txt renv.lock _freeze/python _freeze/Comp`, then record mirai properly with `renv::record()` or `renv::snapshot()` restricted to the new package, and re-run the pre-render check.
- `tipping_point.qmd` now also depends on `here` and `rlang` (both already in the lockfile). Its text before `perform_tipp_analysis()` still mentions `cl`, which no longer exists.

## Verification

- Timing: compare timing CSVs before and after, each file rendered alone. Keep the CSVs.
- Results: only meaningful after step 1. With a fixed Stan seed, a refactor that does not change the model should reproduce estimates exactly, as the MAR/CR check in finding 2 did.
- Memory: not captured by the hook. Sample worker working-set size during a render, or add `gc()` peak reporting to the hook.

## Log

- 2026-12-15: branch created, timing hook added, baseline recorded.
- 2026-12-15: rbmi_continuous_joint: CR/JR/CIR fits parallelized with mirai 2.7.4. File rendered alone: summed chunk time 275 s -> 70 s; the three MNAR evaluate chunks went from 213 s to under 1 s of waiting because they finish during the MAR draw step (56 s). Whole-command wall time 93 s including pre-render and q2 overhead. Visit-7 estimates differed slightly from the frozen output (CR -2.397 vs -2.389).
- 2026-12-15: tipping_point: furrr/future replaced with mirai (19 workers) and the MAR imputation fit cached. File rendered alone: cold cache 181 s wall / 158 s chunk sum; warm cache 142 s wall / 120 s chunk sum. v2 grid 78-84 s (88 s with furrr), v1 about 10 s (13 s). Exact tipping delta 2.348 against 2.284 in the frozen output.
- 2026-12-15: review of the above against the git diff, with direct measurements (findings 1-6). Established that the result differences come from an unseeded Stan seed, that the MNAR fits duplicate the MAR fit, that `visits = "7"` halves a grid task, and that the lockfile, requirements and freeze changes must be cleaned up before commit. Corrected earlier statements about mori, the imputation object's structure, `delta_template()` cost, and the cause of the deleted python caches. No `.qmd` changes were made in this review.
- 2026-12-15: rbmi_continuous_joint: removed the mirai chunk and the three parallel fits. The MAR draw step now sets `control_bayes(seed = 12345)`. A hidden helper `evaluate_mnar()` in the `MNAR CR - evaluate` chunk reuses the MAR `drawObj` and calls `impute(update_strategy = )` with `set.seed(12345)`, then `analyse()` and `pool()`; the JR and CIR chunks call it too, and `imputeObj` is still the CIR one for Appendix 1. The document no longer uses mirai, so the status table row for this document and the mirai lockfile issue now apply to `tipping_point.qmd` only.
  - Check: the document's code was extracted with `knitr::purl()` and run in a clean R process. Visit-7 estimates: CR -2.374, JR -2.119, CIR -2.456. The JR row matched a separate full JR fit (strategy set in `dat_ice`, own `draws()` call) exactly, to the last digit.
  - Timing: not yet measured with `q2 render`. The extracted code ran in 92 s, but alongside another MCMC fit, so that figure is inflated. Expected chunk sum is the MAR fit (50-56 s) plus about 10 s per strategy, in one R process.
  - Still to do for this document: render it to regenerate `_freeze/R/rbmi_continuous_joint` and let the pre-render check drop mirai from its rows in `data/quarto_pkg_dependencies.csv`.
- 2026-12-15: timed the current state with `q2 render` and the timing hook, each file alone, one after another.
  - rbmi_continuous_joint (rendered twice): chunk sum 90.3 s and 89.5 s over 29 chunks; wall 119 s and 112 s.

    | Chunk | Seconds |
    |---|---|
    | MAR - draw step | 49.2 |
    | MNAR CIR - evaluate | 11.1 |
    | MNAR JR - evaluate | 9.2 |
    | MNAR CR - evaluate | 8.7 |
    | MAR - analyse | 5.5 |
    | MAR - impute step | 2.6 |

    Against the baseline this is 275 s -> 90 s. Against the three-worker mirai version it is 20 s slower (70 s -> 90 s) in exchange for one process instead of four. The MCMC fit is now 55% of the document.
  - Reproducibility: the two renders gave identical visit-7 results to every printed digit (MAR -2.816, CR -2.398, JR -2.143, CIR -2.480), so the seed fix works for rendered output. Open point: these differ by about 0.02 from the standalone run of the same code logged above (CR -2.374, JR -2.119, CIR -2.456). That run was also repeatable within its own setting, so something differs between a `q2`/knitr run and a plain `source()` of the extracted code. Not traced. It does not affect the published page, which always comes from a render.
  - tipping_point: added `seed = 12345` to `control_bayes()` and `visits = "7"` to the `analyse()` call in `perform_tipp_analysis()`. The seed changes the cache key, so the first render refitted.

    | Chunk | Cold cache | Warm cache | Before (mirai, all visits) |
    |---|---|---|---|
    | MAR_imputation_model | 51.2 | under 1 | 51 / under 1 |
    | MAR_v2_tipping_point_analysis | 43.4 | 44.1 | 78-84 |
    | MAR_v1_tipping_point_analysis | 6.8 | 6.0 | about 10 |
    | Chunk sum (43 chunks) | 120.1 | 75.4 | 158 / 120 |
    | Wall | 142 | 98 | 181 / 142 |

    Exact tipping delta from the render: 2.344 (2.348 before the seed, 2.284 in the old frozen output). Three other chunks that call `analyse()` on all visits now stand out at 6-7 s each (`MAR_analysis_model_with_delta_adjustment`, `analysis_model_with_scaled_delta_adjustment`, `delta_5_comparison`); they display visit-7 rows only, so `visits = "7"` would probably apply there too (not checked).
  - Housekeeping: the pre-render check removed mirai from the rbmi rows of `data/quarto_pkg_dependencies.csv`. `q2 render` of a single file again did not write `_freeze/R/<doc>` for either document, so both are still missing from the freezer. `_rds_cache/` now holds a stale file from the unseeded fit next to the new one; it is gitignored and can be deleted. The timing CSVs were written to a temporary folder and are not in the repo.
- 2026-12-15: fresh review of the plan with new measurements (summary under "Re-evaluation"). No `.qmd`, `.Rprofile` or configuration change. `_rds_cache/` was moved aside for the renders and restored. Timing CSVs and logs are in a temporary folder, not in the repo.
  - Stan compile against sampling, in a fresh R process started with `callr`, same data and `method` as both documents:

    | Cache directory | Model ready | `draws()` after that |
    |---|---|---|
    | Empty | 44.3 s | 6.4 s |
    | Populated by an earlier process | 0.9 s | 6.4 s |

    The first posterior draw was identical in the two processes. A second `draws()` in the same process took 6.4 s with no recompile.
  - Each document rendered alone with `RBMI_CACHE_DIR` set to the populated directory, timing hook on, `_rds_cache/` absent:

    | | Before | With model cache |
    |---|---|---|
    | rbmi_continuous_joint, `MAR - draw step` | 49.2 | 8.0 |
    | rbmi_continuous_joint, chunk sum / wall | 90 / 112-119 | 50.8 / 79 |
    | tipping_point, `MAR_imputation_model` | 51.2 | 9.7 |
    | tipping_point, chunk sum / wall | 120.1 / 142 | 80.3 / 103 |

    Other chunks did not move: v2 grid 44.5 s, v1 grid 6.8 s, MNAR evaluate 8.8-10.0 s each, `MAR - analyse` 5.7 s. Wall minus chunk sum is 23-28 s per single-file render (pre-render dependency scan of 241 files, project set-up, R start-up); `--no-render-scripts` skips the scan (not timed).
  - One `analyse()` call on the cached `imputeObj`, single thread: all visits 6.53 s; `visits = "7"` 3.20 s; `visits = "7", .validate = FALSE` 2.59 s; same `trt_7` row in all three. Profile of the last one: `extract_imputed_df` 58% (the delta merge is 27%), `ancova` 39% (`lm` 8%).
  - Parallel chains: `control_bayes(chains = 4, cores = 4)` is accepted, but sampling is only 6 s, and two runs with the same seed gave slightly different visit-7 estimates (-2.8350, -2.8343). Dropped.
  - **Full project render, current state** (`q2 render -v`, no `RBMI_CACHE_DIR`, `_rds_cache/` absent, timing hook on): **350 s wall**, exit status 0, 241 of 241 files, no error or warning lines in the log.
    - 182 documents went through knitr (1,123 timed chunks, 876 s summed). q2 ran 16 R processes at a time; CPU load was 80-94% in two spot checks.
    - The log never mentions the freezer, about 124 of the 126 documents with `_freeze` entries (matched by file name) were executed anyway, and nothing was written to `_freeze`. In this set-up a full render executes every document.
    - tipping_point was the last document to finish and rbmi_continuous_joint nearly the last (rows 1,123 and 1,111 of 1,123 in the timing file), so the render ends when they do. The log prints all 241 output lines at the end, so per-document finish times are not available.

      | Chunk | Alone | In the full render |
      |---|---|---|
      | rbmi_continuous_joint, `MAR - draw step` | 49.2 | 116.8 |
      | rbmi_continuous_joint, three MNAR evaluate chunks | 8.7-11.1 | 14.2-17.9 |
      | rbmi_continuous_joint, chunk sum | 90 | 183.5 |
      | tipping_point, `MAR_imputation_model` | 51.2 | 92.0 |
      | tipping_point, `MAR_v2_tipping_point_analysis` | 43-44 | 51.0 |
      | tipping_point, chunk sum | 120 | 175.1 |

    - Next slowest documents: ci_for_2indep_prop and tmp_ci_test at about 109 s each (two chunks of 45-59 s in each), nonpara_wilcoxon_ranksum 36 s, r-sas-python_survey-stats-summary 26 s, glmm 26 s.
- 2026-12-15: ci_for_2indep_prop and tmp_ci_test, the next slowest documents in the full render above. No change to the two rbmi documents.
  - `R/tmp_ci_test.qmd` was a scratch copy of `R/ci_for_2indep_prop.qmd` (same title, `ratesci` chunks set to `eval: false`), added in commit `f2afaaff`. Nothing linked to it and it had no `_freeze` entry, so it ran on every render. It is now deleted in the working tree (not yet committed), which removes its share of a full render (about 109 s of chunk time under load).
  - Cause of the run time in `R/ci_for_2indep_prop.qmd`: five exact confidence interval calls in two chunks, `Exact::exact.test()` three times and `exact2x2::uncondExact2x2()` twice. Each limit is found by running a full exact test at many candidate risk differences. `exact2x2` (score method) steps inward from -1 and from +1 on a grid of `nCIgrid` values (default 500) until the p-value passes alpha, then bisects inside that grid interval (`unirootGrid`, which assumes a monotone function). `Exact:::confInt` evaluates a 101-point grid for each limit, at least twice here; that grid is hardcoded.
  - Change: `control = exact2x2::ucControl(nCIgrid = 200)` in both `exact2x2` calls, and a new paragraph in the page that explains the setting and gives the run time.
  - Timing of the two `exact2x2` calls in fresh R processes (`callr`, one process per setting, run side by side), in seconds:

    | Call | Default (500) | `nCIgrid = 200` |
    |---|---|---|
    | Chan-Zhang (`tsmethod = "central"`) | 17.8 | 8.1 |
    | Agresti-Min (`tsmethod = "square"`) | 17.0 | 7.9 |
    | Both (the chunk) | 34.8 | 16.0 |

  - `q2 render R/ci_for_2indep_prop.qmd` with the timing hook, after the change: exit status 0, 84 s wall, chunk sum 58.4 s over 18 chunks.

    | Chunk | Seconds |
    |---|---|
    | `unnamed-chunk-6` (`Exact`, three intervals) | 38.0 |
    | `unnamed-chunk-7` (`exact2x2`, two intervals) | 16.0 |
    | `unnamed-chunk-1` (set-up) | 3.0 |
    | 15 others | under 0.4 each |

    The document was not rendered alone before the change. From the fresh-process figure the earlier chunk sum would be about 77 s (58.4 - 16.0 + 34.8), so the saving is about 19 s.
  - Output check: the text of the rendered page was compared with a copy of the page from the 11:44 render (default grid). All five exact intervals print the same. The four `exact2x2` limits also appear unchanged in the committed `_freeze/R/ci_for_2indep_prop` JSON. The only other difference was the `boot` row of `DescTools::BinomRatioCI()`, (0.882, 3.36) -> (0.833, 2.93): that bootstrap has no seed and changes on every render.
  - **nCIgrid finding: the interval depends on the grid, and a finer grid is not automatically the safer one.** Chan-Zhang lower limit by setting (SAS gives -0.0400):

    | `nCIgrid` | Lower limit | Grid interval that is bisected |
    |---|---|---|
    | 500 (default) | -0.0399784 | [-0.0421, -0.0381] |
    | 200 | -0.0399784 | [-0.0452, -0.0352] |
    | 100 | -0.0391047 | [-0.0505, -0.0303] |
    | 50 | -0.0399784 | [-0.0612, -0.0204] |
    | 20 and 10 | -0.0399783 and -0.0399782 | not computed |

    The one-sided p-value was scanned in steps of 0.0001 (`nullparm` set to each difference, `alternative = "greater"`; alpha is 0.025). It rises above alpha at -0.03998, falls back below it between -0.0394 and -0.0393, and rises above it again near -0.0391. Each interval listed contains both crossings, the default's included, so which one is returned depends on where the bisection midpoints fall. No setting is safe by design. With fixed data and package version (exact2x2 1.7.0) the result is deterministic. Check after a package update: the lower limit should still print as -0.0399784. The Agresti-Min interval and the Chan-Zhang upper limit printed the same for 500, 200, 100 and 50.
  - Tried and dropped: `nPgrid = 50` and `power2 = 12` in `ucControl()` (a few seconds each, changes in the fifth decimal). For `Exact`, `npNumbers = 50` and `ref.pvalue = FALSE` saved 5-7 s of the chunk and moved the fifth decimal; with both set, the Santner-Snell lower limit changed at four decimals (-0.0621 -> -0.0620).
  - Limits of these numbers: timings taken in the Positron console were 1.4 to 1.75 times slower than a render or a fresh process (53 s and 61 s for the two chunks, against 38 s and 35 s), so console and hook timings should not be mixed. The settings other than 500 and 200 were run on a 10-worker cluster, so their intervals are reliable but their times are not. The timing CSV and render log are in a temporary folder, not in the repo.
  - Open: the `Exact` chunk (38 s) is now most of the document. The only way found to cut it is `eval: false` with the results quoted in the text, as the page already does for `tern` and `ExactCIdiff`. The `Exact` paragraph still says "about 50 seconds in total". The run time in the new `exact2x2` paragraph was corrected after the render, so the copy in `_site` has the earlier wording until the next render. The pre-render script rewrote `data/quarto_pkg_dependencies.csv` during the render (the `tmp_ci_test` rows are gone); `_freeze` was not touched.
