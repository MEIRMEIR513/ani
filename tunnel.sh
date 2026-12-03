#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p "$HOME/bin"
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
if ! command -v devtunnel >/dev/null 2>&1; then
  curl -sL https://aka.ms/DevTunnelCliInstall | bash || true
  if ! command -v devtunnel >/dev/null 2>&1; then
    curl -sL https://aka.ms/TunnelsCliDownload/linux-x64 -o "$HOME/bin/devtunnel"
    chmod +x "$HOME/bin/devtunnel"
  fi
fi
devtunnel user show >/dev/null 2>&1 || devtunnel user login -d
TUNNEL_ID="${TUNNEL_ID:-}"
if [ -z "$TUNNEL_ID" ]; then
  echo "Creating a persistent Dev Tunnel for port 8079..."
  TUNNEL_ID="$(devtunnel create --allow-anonymous 2>/dev/null | awk '/Tunnel ID:/ {print $3; exit}' || true)"
fi
if [ -z "$TUNNEL_ID" ]; then
  echo "Could not determine tunnel ID. Create one with: devtunnel create"
  echo "Then run: TUNNEL_ID=<id> ANON=1 ./tunnel.sh"
  exit 1
fi
if [ "${ANON:-0}" = "1" ]; then
  devtunnel access create "$TUNNEL_ID" --anonymous -p 8079 || true
else
  echo "Using authenticated tunnel access. For temporary public testing only, set ANON=1."
fi
echo "Hosting tunnel $TUNNEL_ID on local port 8079"
exec devtunnel host "$TUNNEL_ID" -p 8079
