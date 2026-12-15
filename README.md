# crush-test

**Pure-Crush testing, property-testing, and benchmarking library capsule.**

Designed to complement [`squeeze`](https://github.com/nixpt/squeeze) (Crush's `cargo`), [`facet`](https://github.com/nixpt/facet) (CLI args), and [`polish`](https://github.com/nixpt/polish) (formatter/linter), and emit canonical 7-field **`crush-diagnostics`** NDJSON records consumable by `crush-debugger`, editors, and CI.

## Modules

- **`src/crush_test.crush` (assertions and reporters are pure; `suite_run` needs `io.print` and `sys.exit`):**
  - Assertions: `assert_eq`, `assert_ne`, `assert_true`, `assert_false`, `assert_gt`, `assert_lt`, `assert_approx`, `assert_contains`, `assert_starts_with`, `assert_throws`.
  - `assert_eq` / `assert_ne` use `deep_equal`, a structural comparison: it recurses into arrays and maps, ignores map key order, and compares numbers by value (`1` equals `1.0`). NaN is never equal to anything, so `assert_eq(NaN, NaN)` fails, as in most test frameworks; `inf` and `-inf` are each equal only to themselves. Failure messages show both values (NaN and infinities included).
  - `assert_approx(actual, expected, eps, label)` fails when either side is NaN, and rejects a negative or NaN `eps`.
  - Isolated suites: `suite_new`, `suite_test`, `suite_skip`, `suite_before_each`, `suite_after_each`, `suite_covers` (coverage metadata for `crush-index`), `suite_each` (table-driven), `suite_prop` (deterministic seeded property tests via `math.seed`).
  - Property tests do not shrink: a failure reports the first failing input together with the seed and iteration, so `suite_prop` with the same seed reproduces it. Note that `math.random_int(lo, hi)` excludes `hi`.
  - Reporters: `text`, **TAP v13** (`tap`), `json`, and **`crush-diagnostics` NDJSON** (`diag`: exact `code, level, file, line, col, message, hint` order, with `crush debug <file>` hints).
- **`src/crush_bench.crush` (opt-in `--time` only):**
  - Warmup + multi-sample wall-clock benchmarking (`bench_new`, `bench_case`, `bench_throughput`, `bench_run`, `bench_exec`, `bench_format`).
  - `time.now_ms` has 1 ms resolution, so each sample times a batch of calls: the batch starts at `iters` and doubles until a batch takes at least 10 ms, and the per-op time is elapsed / batch. A case whose batch still reads 0 ms is reported as too fast to measure (`too_fast: true`, no ops/s). `warmup` must be >= 0 and `iters` and `samples` >= 1.
  - Computes `min`, `p50` (median), `mean`, `p95`, `max`, `ops/s`, and `MiB/s`.
  - Baseline regression gate (`bench_compare(baseline, current, max_pct)`).

## Usage

Add as a `squeeze` / `crush-pkg` dependency in `capsule.toml`:

```toml
[[dependencies]]
name = "crush_test"
git = "https://github.com/nixpt/crush-test"
tag = "v0.1.2"
```

Then import it by name; the benchmark module is a submodule of the package:

```crush
import crush_test { suite_new, suite_test, suite_run, assert_eq }
import crush_test.crush_bench { bench_new, bench_case, bench_run }
```

Without `crush-pkg`, pass this repo's `src` with `-L` and import the files by
their own names (`import crush_test { ... }`, `import crush_bench { ... }`):

```sh
crush run -L path/to/crush-test/src --max-steps 50000000 tests/test_foo.crush
crush run -L path/to/crush-test/src --time my_bench.crush   # crush_bench needs --time
```

Run this repo's own checks (uses `crush-run` from `PATH`, else `crush`; override with `CRUSH_RUN=`):

```sh
./run-tests.sh
```

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache License 2.0](LICENSE-APACHE) at
your option.
