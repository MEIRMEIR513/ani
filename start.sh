#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [ -f .env ]; then set -a; source .env; set +a; fi
export PORT="${PORT:-8079}" CDP_PORT="${CDP_PORT:-9224}" HOST="${HOST:-127.0.0.1}"
if [ "${TOKEN:-}" = "" ] || [ "${TOKEN:-}" = "REPLACE_WITH_A_LONG_RANDOM_SECRET" ]; then
  export TOKEN="$(openssl rand -hex 32)"
  echo "Generated one-time TOKEN for this process. Keep this terminal private."
fi
export REQUIRE_TOKEN="${REQUIRE_TOKEN:-1}"
if [ -d "$HOME/mamba/envs/chromelibs/lib" ]; then
  export LD_LIBRARY_PATH="$HOME/mamba/envs/chromelibs/lib:${LD_LIBRARY_PATH:-}"
  export PATH="$HOME/mamba/envs/chromelibs/bin:$HOME/bin:$PATH"
fi
npm install --no-audit --no-fund
if [ -z "${CHROME_PATH:-}" ]; then
  if ! ls "$HOME"/browser/chrome/*/chrome-linux64/chrome >/dev/null 2>&1; then
    npx --yes @puppeteer/browsers install chrome@stable --path "$HOME/browser"
  fi
  export CHROME_PATH="$(ls "$HOME"/browser/chrome/*/chrome-linux64/chrome | head -n1)"
fi
missing="$(ldd "$CHROME_PATH" 2>/dev/null | grep 'not found' || true)"
if [ -n "$missing" ]; then echo "$missing"; echo "Run ./scripts/setup-libs.sh first."; exit 1; fi
echo "Starting observable Remote Browser on port $PORT"
exec node server.js
