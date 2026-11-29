## R CMD check results

0 errors | 0 warnings | 0 notes

## Test environments

* local: Ubuntu (R 4.5.3), `R CMD check --as-cran`
* GitHub Actions `check.yaml`: macOS (release), Windows (release and
  oldrel-1), Ubuntu (devel, release, oldrel-1, oldrel-2)

## Submission

This is a new submission.

## Notes for the CRAN team

* `tm`, `ollamar`, and `chatLLM` are listed in `Suggests` because they are
  optional: they are only used behind `requireNamespace()` guards and the
  package works without them. The English and Spanish stopword lists come from
  `tm`, and LLM categorisation is available through either `ollamar` or
  `chatLLM`. Users are told how to install the missing package when a feature
  that needs it is requested.
* `shiny` is in `Suggests`; the Shiny bindings are exercised in the tests only
  when `shiny` is installed.
* The tests stub the optional packages with `mockery` and isolate filesystem
  work with `withr`, so they run without the suggested packages being
  installed.
* The bundled JavaScript runtime for the htmlwidget is vendored under
  `inst/htmlwidgets/lib/wordstream-library` (a pinned git submodule included in
  the source tarball), so no network access is needed at install or run time.
  Its demo `media/` and `data/` directories are excluded from the tarball to
  keep it small.
* Test coverage is tracked on Codecov:
  https://app.codecov.io/gh/DistintiveLab/wordstreamr
