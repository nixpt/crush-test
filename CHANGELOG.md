# Changelog

## [0.1.4] - 2026-12-27

- test: cover suite hooks, filters, reporters and bench; fix after_each double-run (0.1.3)


## 0.1.3

### Fixed

- `suite_after_each`: an `after_each` hook that throws no longer runs a second
  time from the error handler. The test is marked failed with the hook's error
  and the hook runs once.

### Added

- Tests for suite hooks (including a throwing `after_each`), `suite_exec`
  substring filtering, text / JSON / crush-diagnostics reporter output
  (including the passing-suite `T-OK` record), assertion failure messages,
  `suite_each` / `suite_prop` failure details and property reproducibility, and
  benchmark throughput (`bytes`, `MiB/s`, JSON) and `bench_compare` edge cases
  (faster, missing baseline, unmeasured `too_fast`).

## 0.1.2

### Fixed

- `capsule.toml` `[capabilities] required` now lists what the capsule really uses,
  ambient powers included: `io.print` and `sys.exit` (`suite_run`) and
  `time.now_ms` (`crush_bench`, previously only `optional`). Headers and README no
  longer claim zero capabilities. No code change.

## 0.1.1

### Fixed

- `assert_eq` / `assert_ne` compared `json.stringify` output, which writes NaN
  and the infinities as `0`, depends on map key order, and tells `1` from `1.0`.
  They now use a structural `deep_equal` (exported): arrays and maps are
  compared recursively, map key order is ignored, numbers compare by value
  (`1` equals `1.0`), NaN is never equal to anything (`assert_eq(NaN, NaN)`
  fails) and `inf` / `-inf` are distinct. Failure messages render values with
  `show_value`, which keeps NaN and the infinities.
- `assert_approx` passed when either side was NaN. It now fails, and it rejects
  a negative or NaN `eps`.
- TAP v13 reporter: newlines in a test name or skip reason broke the stream and
  lost the `# SKIP` directive. They are now replaced with spaces, and `#` and
  `\` in descriptions are escaped (`\#`, `\\`).
- `crush_bench`: timing used `time.now_ms` per sample, so anything under 1 ms
  per op read as 0.001 ms and `bench_compare` never caught regressions in fast
  cases. Each sample now times a batch of calls that grows until it takes at
  least 10 ms, and reports elapsed / batch. A case that still reads 0 ms is
  reported as too fast to measure (`too_fast`, no ops/s) and is never counted
  as a regression. Timings keep nanosecond precision.
- `crush_bench`: `samples = 0` crashed and `iters = 0` divided by zero;
  `bench_case` / `bench_throughput` now throw a clear error for them (and for a
  negative `warmup`).

### Changed

- `crush_bench` marks its public functions `pub` (crush 0.13 N-VIS01).
- `run-tests.sh` uses `crush-run` (or `crush`) from `PATH`, overridable with
  `CRUSH_RUN`, and also runs the `--time` tests and a TAP::Parser check.
- README: GitHub links for sibling projects, a git+tag dependency example, how
  to import `crush_bench`, and a note that property tests do not shrink.

## 0.1.0

- First public release.
