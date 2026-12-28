#!/bin/bash
# Run on the old Mac, last thing before you copy: refresh private/ from the live files.
set -euo pipefail

private=$(cd "$(dirname "$0")/.." && pwd -P)/private
mkdir -p "$private/.claude/hooks" "$private/.config/rex"

cp "$HOME/.claude/CLAUDE.md" "$HOME/.claude/statusline-command.sh" "$private/.claude/"
cp "$HOME/.zshrc.local" "$private/"
cp "$HOME/.config/rex/session-reaper.sh" "$private/.config/rex/"
rsync -a --delete "$HOME/.claude/rules/" "$private/.claude/rules/"
rsync -a --delete --exclude='herdr*' --include='*.sh' --exclude='*' "$HOME/.claude/hooks/" "$private/.claude/hooks/"
# synced/ comes back with the claude.ai login. codiff links into an app.
rsync -a --delete --copy-links --exclude=/.trash --exclude=/synced --exclude=/codiff --exclude=.DS_Store \
  "$HOME/.claude/skills/" "$private/.claude/skills/"

# $HOME instead of the user name, without the herdr hook (app removed) and
# permissions for scripts in temp folders.
jq --arg home "$HOME" '
  def portable: walk(if type == "string" then gsub($home; "$HOME") else . end);
  .hooks |= (map_values(map(select(any(.hooks[]; .command | contains("herdr")) | not))) | portable)
  | .statusLine |= portable
  | .permissions.allow |= map(select(contains("/private/tmp/") | not))
' "$HOME/.claude/settings.json" > "$private/.claude/settings.json"

for dir in "$HOME"/code/*/; do
  [[ -d $dir/.git ]] || continue # a worktree has a .git file, not a folder
  url=$(git -C "$dir" config remote.origin.url)
  [[ $url == */dotfiles.git ]] || echo "$(basename "$dir") $url"
done > "$private/repos.txt"
echo "Refreshed $private"
