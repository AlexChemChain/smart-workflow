#!/usr/bin/env bash
set -euo pipefail

# Zero-clone 1-line installer for Smart Workflow
# Usage: curl -fsSL https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.sh | bash -s -- [antigravity|claude|agents] [en|ru]

AGENT="${1:-antigravity}"
LANG_CODE="${2:-en}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

git clone --depth 1 --quiet https://github.com/AlexChemChain/smart-workflow.git "$TMP_DIR/smart-workflow"
bash "$TMP_DIR/smart-workflow/scripts/install.sh" "$AGENT" "$LANG_CODE"
