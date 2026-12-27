#!/usr/bin/env bash
# Starts PeakCut in a Codespace (or any dev container) with Turbo settings and auto-loaded OpenRouter key.
if [ -n "$CODESPACE_NAME" ]; then
  export PEAKCUT_PUBLIC_URL="https://${CODESPACE_NAME}-8765.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
fi
export PEAKCUT_FAST_CPU="${PEAKCUT_FAST_CPU:-1}"
export PEAKCUT_FAST_FILTERS="${PEAKCUT_FAST_FILTERS:-1}"
export PEAKCUT_FAST_LAYOUT="${PEAKCUT_FAST_LAYOUT:-1}"
export PEAKCUT_MAX_DL_HEIGHT="${PEAKCUT_MAX_DL_HEIGHT:-720}"

# Auto-load OpenRouter key if saved once to ~/.peakcut_openrouter.key or set as Codespace secret OPENROUTER_API_KEY
if [ -z "${PEAKCUT_AI_KEY:-}" ] && [ -n "${OPENROUTER_API_KEY:-}" ]; then
  export PEAKCUT_AI_KEY="$OPENROUTER_API_KEY"
  export PEAKCUT_AI_PROVIDER="${PEAKCUT_AI_PROVIDER:-openrouter}"
  export PEAKCUT_AI_MODELS="${PEAKCUT_AI_MODELS:-nvidia/nemotron-3.5-lightning:free,nvidia/nemotron-3-ultra-550b-a55b:free}"
elif [ -z "${PEAKCUT_AI_KEY_FILE:-}" ] && [ -s "$HOME/.peakcut_openrouter.key" ]; then
  export PEAKCUT_AI_KEY_FILE="$HOME/.peakcut_openrouter.key"
  export PEAKCUT_AI_PROVIDER="${PEAKCUT_AI_PROVIDER:-openrouter}"
  export PEAKCUT_AI_MODELS="${PEAKCUT_AI_MODELS:-nvidia/nemotron-3.5-lightning:free,nvidia/nemotron-3-ultra-550b-a55b:free}"
fi

exec python -m studio.server
