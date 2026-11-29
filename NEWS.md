# wordstreamr (development version)

# wordstreamr 0.1.2

* Prepare the package for its first CRAN submission.
* Add package URLs and a bug reports link to `DESCRIPTION`.
* Fix the Shiny output binding so it registers the `wordstreamr` widget instead
  of the non-existent `wordstream` widget, which prevented the JavaScript
  dependencies from being attached in Shiny apps.
* Modernise tidy-select calls to remove `.data` deprecation warnings.
* Simplify the licence declaration to `GPL (>= 3)`.
* Expand the test suite to cover the Shiny bindings, dependency guards, language
  handling, and LLM error paths.

# wordstreamr 0.1.1

* Add LLM-based categorisation of extracted terms.
* Add `prepare_wordstream_data()` and `wordstream()`.

# wordstreamr 0.1.0

* Initial release.
