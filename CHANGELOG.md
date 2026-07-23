# Changelog

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This file starts from the first hygiene pass on the denzuko fork; nothing
before that point was tracked.

## [Unreleased]

### Added
- CI (`.github/workflows/test.yml`) building all six generators and running
  the existing `tests/` corpus, which previously had no automated runner.
- `qlfile` / `qlfile.lock` pinning the project's one external dependency
  (`cl-clon`) for reproducible builds via `qlot install`.

### Fixed
- `src/front/cm.c`: replaced the hardcoded if-else backend-selection chain
  with a two-tier `cm-<name>` lookup (`$CM_EXEC_PATH`, falling back to
  `$PATH`), the same mechanism git uses to resolve `git-<verb>`. New
  backends no longer require changes to this file. Also fixes a latent bug
  where the `ocl` abbreviation resolved to the nonexistent binary
  `cm-opgencl` instead of `cm-opencl`.
- `src/c-mera/c-mera.lisp`: re-enabled error handling around both readers
  (previously commented out, with a note that the old CCL-specific handler
  "breaks console"). A malformed top-level form now reports which form
  index and file failed instead of producing a bare unhandled-condition
  backtrace.
- `src/c-mera/c-mera.lisp`: fixed a docstring typo ("Rread" -> "Read").
- `src/c-mera/traverser.lisp`: `debug-traverser` no longer builds its
  indent string via `EVAL` on a spliced `CONCATENATE` form; uses
  `MAKE-STRING` directly.
- `util/build/dump-*.lisp.in`: build scripts now load `.qlot/setup.lisp`
  when present, so `qlot exec make` resolves dependencies from the
  project-local pinned set instead of requiring a global source-registry
  configuration.
