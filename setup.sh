#!/usr/bin/env bash
# Run this on any new machine to install Claude Code statusline config
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$HOME/.claude"
cp "$DOTFILES_DIR/.claude/settings.json" "$HOME/.claude/settings.json"
cp "$DOTFILES_DIR/.claude/statusline-command.sh" "$HOME/.claude/statusline-command.sh"
chmod +x "$HOME/.claude/statusline-command.sh"

echo "Done. Claude Code statusline config installed."
