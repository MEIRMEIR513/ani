#!/usr/bin/env bash
set -euo pipefail
cd "$HOME"
mkdir -p "$HOME/bin"
if [ ! -x "$HOME/bin/micromamba" ]; then
  curl -Ls https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xvj -C "$HOME" bin/micromamba
fi
export MAMBA_ROOT_PREFIX="$HOME/mamba"
if [ ! -d "$MAMBA_ROOT_PREFIX/envs/chromelibs" ]; then
  "$HOME/bin/micromamba" create -y -n chromelibs -c conda-forge nss nspr atk-1.0 at-spi2-atk at-spi2-core libcups libgbm cairo pango xorg-libxcomposite xorg-libxdamage xorg-libxfixes xorg-libxrandr libxkbcommon libdrm alsa-lib pulseaudio ffmpeg
else
  "$HOME/bin/micromamba" install -y -n chromelibs -c conda-forge pulseaudio ffmpeg
fi
echo "Runtime libraries installed. Return to the repository and run ./start.sh"
