#!/usr/bin/env bash
set -euo pipefail

# One-command launcher for GitHub Codespaces (4-core / 8-core) with live logs.
cd "$(dirname "$0")"

if ! command -v ffmpeg >/dev/null 2>&1; then
  sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg
fi

if ! python3 -c "import yt_dlp, fastapi, sherpa_onnx" >/dev/null 2>&1; then
  pip install -q -U "yt-dlp[default]"
  pip install -q -r requirements.txt
fi

python3 -m studio.fetch_model

# Save OpenRouter key permanently (asks only once; skipped if OPENROUTER_API_KEY secret is set)
if [ -z "${OPENROUTER_API_KEY:-}" ] && [ ! -s "$HOME/.peakcut_openrouter.key" ]; then
  python3 - << 'PY'
import os
from getpass import getpass
from pathlib import Path
key = getpass("Paste your OpenRouter API key (saved once to ~/.peakcut_openrouter.key): ").strip()
if not key:
    raise SystemExit("OpenRouter API key is required.")
kf = Path.home() / ".peakcut_openrouter.key"
kf.write_text(key, encoding="utf-8")
os.chmod(kf, 0o600)
print(f"Saved OpenRouter key to {kf}")
PY
fi

if [ -f cookies.txt ]; then
  echo "Found cookies.txt ($(wc -c < cookies.txt) bytes)"
else
  echo "Tip: drop cookies.txt into PeakCut/ if YouTube asks to verify you are not a bot."
fi

export PEAKCUT_PUBLIC_URL="${PEAKCUT_PUBLIC_URL:-https://${CODESPACE_NAME:-localhost}-8765.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}}"
echo "================================================================"
echo "OPEN PEAKCUT: ${PEAKCUT_PUBLIC_URL}/app"
echo "================================================================"
exec bash .devcontainer/start.sh
