#!/usr/bin/env bash
# opencode-sandbox.sh — Run opencode with access to one directory only.
#
# Usage:
#   ./opencode-sandbox.sh [project-dir]
#
# Examples:
#   ./opencode-sandbox.sh                  # use current directory
#   ./opencode-sandbox.sh ~/projects/myapp # use a specific directory

set -euo pipefail

PROJECT_DIR="$(cd "${1:-$(pwd)}" && pwd)"
AUTH_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/opencode/auth.json"

if [[ ! -d "$PROJECT_DIR" ]]; then
  echo "Error: '$PROJECT_DIR' is not a directory." >&2
  exit 1
fi

# Forward any provider API keys present in the shell environment
ENV_ARGS=()
for var in ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY GROQ_API_KEY \
           OPENROUTER_API_KEY AZURE_OPENAI_API_KEY \
           AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_REGION; do
  [[ -n "${!var:-}" ]] && ENV_ARGS+=(--env "$var=${!var}")
done

# Mount auth.json read-only if it exists
AUTH_ARGS=()
[[ -f "$AUTH_FILE" ]] && AUTH_ARGS+=(--volume "$AUTH_FILE:/root/.local/share/opencode/auth.json:ro")

echo "Sandboxing: $PROJECT_DIR"

docker run --rm -it \
  --volume "$PROJECT_DIR:/workspace" \
  --workdir /workspace \
  "${AUTH_ARGS[@]}" \
  "${ENV_ARGS[@]}" \
  node:20-slim \
  /bin/bash -c "
    npm install -g opencode-ai@latest --silent 2>/dev/null
    exec opencode
  "
