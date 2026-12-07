#!/usr/bin/env bash
set -euo pipefail
export CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
export HOME="$PWD/.fakehome"
mkdir -p "$HOME"
exec codex exec --skip-git-repo-check --sandbox workspace-write -