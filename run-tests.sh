#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# CRUSH_RUN overrides the runner; otherwise crush-run from PATH, else crush.
CRUSH_RUN="${CRUSH_RUN:-}"
if [ -z "$CRUSH_RUN" ]; then
    if command -v crush-run >/dev/null 2>&1; then
        CRUSH_RUN=crush-run
    elif command -v crush >/dev/null 2>&1; then
        CRUSH_RUN=crush
    else
        echo "run-tests: neither crush-run nor crush is on PATH (set CRUSH_RUN=)" >&2
        exit 1
    fi
fi

echo "=== 1. Capability audit on src/crush_test.crush (crush-run caps; ambient print/exit are not reported) ==="
if [ "$(basename "$CRUSH_RUN")" = "crush" ]; then
    echo "SKIP: the audit needs crush-run (\`crush-run caps\`); set CRUSH_RUN=/path/to/crush-run"
else
    CAPS_OUT="$("$CRUSH_RUN" caps "$ROOT/src/crush_test.crush")"
    echo "$CAPS_OUT"
    if echo "$CAPS_OUT" | grep -qE "needs these grants to run:"; then
        echo "FAIL: crush_test.crush must require no declared grants"
        exit 1
    fi
    echo "OK: crush_test.crush requires no declared grants"
fi

echo ""
echo "=== 2. Running tests/test_*.crush ==="
for t in "$ROOT"/tests/test_*.crush; do
    echo "--- $(basename "$t") ---"
    "$CRUSH_RUN" run -L "$ROOT/src" --max-steps 50000000 "$t" < /dev/null
done

echo ""
echo "=== 3. Running tests/timed_*.crush (--time) ==="
for t in "$ROOT"/tests/timed_*.crush; do
    echo "--- $(basename "$t") ---"
    "$CRUSH_RUN" run -L "$ROOT/src" --time --max-steps 50000000 "$t" < /dev/null
done

echo ""
echo "=== 4. TAP v13 output through perl's TAP::Parser ==="
if perl -MTAP::Parser -e1 >/dev/null 2>&1; then
    "$CRUSH_RUN" run -L "$ROOT/src" "$ROOT/tests/fixtures/tap_tricky.crush" < /dev/null | perl "$ROOT/tests/check_tap.pl"
else
    echo "SKIP: perl TAP::Parser not available"
fi

echo ""
echo "=== 5. Running benches/*.crush (--time) ==="
for b in "$ROOT"/benches/bench_*.crush; do
    echo "--- $(basename "$b") ---"
    "$CRUSH_RUN" run -L "$ROOT/src" --time --max-steps 50000000 "$b" < /dev/null
done

echo ""
echo "ALL CRUSH-TEST CHECKS PASSED."
