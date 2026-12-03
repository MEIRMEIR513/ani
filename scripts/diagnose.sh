#!/usr/bin/env bash
set -euo pipefail
BASE="${BASE_URL:-http://127.0.0.1:8077}"
TOKEN_ARG=""
if [ -n "${TOKEN:-}" ]; then TOKEN_ARG="?token=$TOKEN"; fi
echo "== health =="
curl -fsS "$BASE/health$TOKEN_ARG" | tee /tmp/rb-health.json
echo
echo "== diagnostics =="
curl -fsS "$BASE/diagnostics$TOKEN_ARG" | tee /tmp/rb-diagnostics.json
echo
echo "== frame =="
code="$(curl -sS -o /tmp/rb-diagnostic-frame.bin -w '%{http_code}' "$BASE/frame$TOKEN_ARG")"
echo "HTTP $code; bytes $(wc -c </tmp/rb-diagnostic-frame.bin)"
if [ "$code" = "200" ]; then
  sha256sum /tmp/rb-diagnostic-frame.bin
  file /tmp/rb-diagnostic-frame.bin
fi
