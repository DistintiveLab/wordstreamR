# AGENTS.md

Guidance for agents working in the `wordstreamr` R package.

## What this package is

`wordstreamr` is an R package that renders "WordStream" visualizations as an
`htmlwidget`, plus a text-processing pipeline that turns PDFs into the nested
list structure the widget consumes. Bilingual documentation (Portuguese and
English) is the norm: roxygen titles/descriptions and `test_that()`
descriptions are written in Portuguese.

## Commands

```sh
Rscript -e 'devtools::load_all()'      # load the package from source
Rscript -e 'devtools::test()'          # run the testthat suite
Rscript -e 'devtools::document()'      # regenerate NAMESPACE and man/
Rscript -e 'covr::package_coverage()'  # coverage (fails if any test fails)

R CMD build .                          # produces wordstreamr_<version>.tar.gz
R CMD check --as-cran --no-manual wordstreamr_<version>.tar.gz
```

CI (`.github/workflows/check.yaml`) runs `R CMD check` across seven platform /
R-version combinations. `codecov.yaml` uploads `covr` results.

## Code layout

- `R/process_pdfs_for_wordstream.R` - PDF text/date extraction, stopword
  filtering, stemming, term counting, optional LLM categorisation.
- `R/prepare_wordstream_data.R` - tidy data frame to the nested list required
  by the widget (`list(date=..., words=list(GROUP=list(list(text=, frequency=))))`).
- `R/wordstream.R` - `wordstream()` (htmlwidget), `wordstreamOutput()` and
  `renderWordstream()` (Shiny bindings).
- `inst/htmlwidgets/wordstreamr.js` - `HTMLWidgets.widget` binding. Maps
  `x.settings` (`minFontSize`, `maxFontSize`, `topWords`) to the JS library's
  `config` and calls the global `window.wordstream()`.
- `inst/htmlwidgets/wordstreamr.yaml` - declares the `wordstream` JS dependency.
- `inst/htmlwidgets/lib/wordstream-library/` - **git submodule**
  (`huyen-nguyen/wordstream-library`). Empty in a fresh clone until
  `git submodule update --init` is run. The widget cannot render without it.

Data flow: `process_pdfs_for_wordstream()` -> `prepare_wordstream_data()` ->
`wordstream()` (optionally via `renderWordstream()` in Shiny).

## Testing conventions

- One file per topic: `tests/testthat/test-<topic>.R`; each file re-declares
  `library(testthat)`.
- Real PDFs are created with base `grDevices::pdf()` + `graphics::plot.new()` +
  `graphics::text()`; `Sys.setFileTime()` forces a deterministic modification
  time to exercise the date fallback.
- `withr::local_tempdir()` isolates filesystem work.
- Optional dependencies (`tm`, `ollamar`, `chatLLM`) are not installed in CI.
  Tests stub them with `mockery::stub()`.

## Gotchas

- **`mockery::stub()` must be called directly in the `test_that()` body.** It
  derives the target name with `deparse(substitute(where))`, so wrapping it in a
  helper function silently breaks the stub. Stubs also persist for the rest of
  the R session, so every test block re-stubs from scratch. Test files run in
  alphabetical order.
- Stub `requireNamespace` to control dependency guards, e.g.
  `stub(process_pdfs_for_wordstream, "requireNamespace", function(package, ...) TRUE)`.
  Calls using `::` are stubbed by their literal name: `"tm::stopwords"`,
  `"ollamar::generate"`, `"ollamar::test_connection"`, `"chatLLM::call_llm"`.
- **`covr::package_coverage()` aborts when the suite is red.** Always get
  `devtools::test()` green first.
- **The submodule must be populated** before `R CMD build` / `R CMD check`.
  `inst/htmlwidgets/lib/wordstream-library/media/` alone is ~59 MB, so
  `.Rbuildignore` excludes `media/`, `data/`, `html/`, `index.html` and
  `README.md` from the tarball; only `js/` and `styles/` ship.
- `htmlwidgets:::widget_dependencies("wordstreamr", "wordstreamr")` returns
  `NULL` for the widget dependency unless the package is loaded with
  `devtools::load_all()` (it resolves via `system.file`).
- The Shiny output/widget name **must** be `wordstreamr`. It previously said
  `wordstream`, which prevented the JS dependencies from attaching.
- Use `all_of()` with `select()`/`nest()`; `.data$` inside tidy-select is
  deprecated and emits warnings under R CMD check.
- Known latent bug: the blacklist regex in
  `R/process_pdfs_for_wordstream.R` is over-escaped (`"\\\\b("`), so the
  stopword filter currently matches nothing. Fixing it changes the counts the
  existing tests assert, so adjust expectations together.
- `.Rbuildignore` also excludes `cran-comments.md`, `AGENTS.md` and `.crush`.

## Package metadata

- `DESCRIPTION` declares `Version: 0.1.2`, GPL (>= 3), UTF-8, roxygen markdown,
  testthat edition 3. Imports are hard dependencies; `tm`, `ollamar`, `chatLLM`,
  `mockery` and `withr` are `Suggests` used only behind `requireNamespace()`.
- Keep `NEWS.md` and `cran-comments.md` up to date for CRAN submissions.
- Do not commit generated artifacts: `wordstreamr_*.tar.gz`, `wordstreamr.Rcheck/`.
