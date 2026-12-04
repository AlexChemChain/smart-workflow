#!/usr/bin/env bash
set -euo pipefail

# Smart Workflow 1-command installer (Antigravity / Claude Code / Cursor / Codex)
AGENT="${1:-antigravity}"   # antigravity | claude | agents
LANG_CODE="${2:-en}"        # en | ru
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$LANG_CODE" == "ru" ]]; then
  SRC_RULES="$REPO_DIR/i18n/ru/rules/AGENTS.md"
  SRC_SKILL="$REPO_DIR/i18n/ru/skills/smart-workflow"
else
  SRC_RULES="$REPO_DIR/rules/AGENTS.md"
  SRC_SKILL="$REPO_DIR/skills/smart-workflow"
fi

case "$AGENT" in
  antigravity)
    DEST="$HOME/.gemini/config/plugins/smart-workflow"
    mkdir -p "$DEST/rules" "$DEST/skills"
    cp "$REPO_DIR/plugin.json" "$DEST/plugin.json"
    cp "$SRC_RULES" "$DEST/rules/AGENTS.md"
    rm -rf "$DEST/skills/smart-workflow"
    cp -R "$SRC_SKILL" "$DEST/skills/smart-workflow"
    echo "Installed Smart Workflow ($LANG_CODE) to Antigravity plugin: $DEST"
    ;;
  claude)
    mkdir -p ".claude/skills"
    rm -rf ".claude/skills/smart-workflow"
    cp -R "$SRC_SKILL" ".claude/skills/smart-workflow"
    echo "" >> CLAUDE.md
    cat "$SRC_RULES" >> CLAUDE.md
    echo "Installed Smart Workflow ($LANG_CODE) to .claude/skills/smart-workflow and appended trigger to CLAUDE.md"
    ;;
  agents|cursor|codex)
    mkdir -p ".agents/skills"
    rm -rf ".agents/skills/smart-workflow"
    cp -R "$SRC_SKILL" ".agents/skills/smart-workflow"
    echo "" >> AGENTS.md
    cat "$SRC_RULES" >> AGENTS.md
    echo "Installed Smart Workflow ($LANG_CODE) to .agents/skills/smart-workflow and appended trigger to AGENTS.md"
    ;;
  *)
    echo "Usage: ./scripts/install.sh [antigravity|claude|agents] [en|ru]"
    exit 1
    ;;
esac
