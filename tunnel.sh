#!/usr/bin/env bash
set -euo pipefail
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
if [ "${ANON:-0}" = "1" ]; then
  echo "WARNING: anonymous public access is enabled. Do not use sensitive accounts."
  exec devtunnel host -p "${PORT:-8079}" --allow-anonymous
else
  exec devtunnel host -p "${PORT:-8079}"
fi
