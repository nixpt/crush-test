#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-/workspace/bin/release/crush-run}"

echo "=== 1. Zero-capability audit on src/crush_test.crush ==="
CAPS_OUT="$("$CRUSH_RUN" caps "$ROOT/src/crush_test.crush")"
echo "$CAPS_OUT"
if echo "$CAPS_OUT" | grep -qE "needs these grants to run:"; then
    echo "FAIL: crush_test.crush must require zero host capabilities"
    exit 1
fi
echo "OK: crush_test.crush requires zero capabilities"

echo ""
echo "=== 2. Running tests/*.crush ==="
for t in "$ROOT"/tests/test_*.crush; do
    echo "--- $(basename "$t") ---"
    "$CRUSH_RUN" run -L "$ROOT/src" --max-steps 50000000 "$t" < /dev/null
done

echo ""
echo "=== 3. Running benches/*.crush (--time) ==="
for b in "$ROOT"/benches/bench_*.crush; do
    echo "--- $(basename "$b") ---"
    "$CRUSH_RUN" run -L "$ROOT/src" --time --max-steps 50000000 "$b" < /dev/null
done

echo ""
echo "ALL CRUSH-TEST CHECKS PASSED."
