# crush-test

**Pure-Crush testing, property-testing, and benchmarking library capsule.**

Designed to complement [`squeeze`](../squeeze) (Crush's `cargo`), [`facet`](../facet) (CLI args), and [`polish`](../polish) (formatter/linter), and emit canonical 7-field **`crush-diagnostics`** NDJSON records consumable by `crush-debugger`, editors, and CI.

## Modules

- **`src/crush_test.crush` (zero capabilities required):**
  - Assertions: `assert_eq`, `assert_ne`, `assert_true`, `assert_false`, `assert_gt`, `assert_lt`, `assert_approx`, `assert_contains`, `assert_starts_with`, `assert_throws`.
  - Isolated suites: `suite_new`, `suite_test`, `suite_skip`, `suite_before_each`, `suite_after_each`, `suite_covers` (coverage metadata for `crush-index`), `suite_each` (table-driven), `suite_prop` (deterministic seeded property tests via `math.seed`).
  - Reporters: `text`, **TAP v13** (`tap`), `json`, and **`crush-diagnostics` NDJSON** (`diag`: exact `code, level, file, line, col, message, hint` order, with `crush debug <file>` hints).
- **`src/crush_bench.crush` (opt-in `--time` only):**
  - Warmup + multi-sample wall-clock benchmarking (`bench_new`, `bench_case`, `bench_throughput`, `bench_run`).
  - Computes `min`, `p50` (median), `mean`, `p95`, `max`, `ops/s`, and `MiB/s`.
  - Baseline regression gate (`bench_compare(baseline, current, max_pct)`).

## Usage

Add as a `squeeze` / `crush-pkg` dependency in `capsule.toml`:

```toml
[[dependencies]]
name = "crush-test"
path = "../crush-test"
```

Or run directly with `-L src`:

```sh
./run-tests.sh
```

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache License 2.0](LICENSE-APACHE) at
your option.
