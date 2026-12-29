#!/bin/bash
# Pack what this public repo must not hold into one small file: private/ and Claude's memory.
#   pack.sh [folder]   default: ~/Desktop
# Put the file in your work Google Drive. On the new Mac, run unpack.sh with it.
# Reads the live files and changes none of them.
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd -P)
file=${1:-$HOME/Desktop}/mac-private-$(date +%Y-%m-%d).tgz
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
private=$stage/private
mkdir -p "$private"
rsync -a --exclude .DS_Store "$repo/private/" "$private/"

# On the new layout the live files are links into private/, so it is up to date already
if [[ ! -L $HOME/.claude/CLAUDE.md ]]; then
  mkdir -p "$private/.claude/hooks" "$private/.config/rex" "$private/.aws"
  cp "$HOME/.claude/CLAUDE.md" "$HOME/.claude/statusline-command.sh" "$private/.claude/"
  cp "$HOME/.zshrc.local" "$private/"
  cp "$HOME/.config/rex/session-reaper.sh" "$private/.config/rex/"
  cp "$HOME/.aws/config" "$private/.aws/" # SSO settings, no keys
  rsync -a --delete "$HOME/.claude/rules/" "$private/.claude/rules/"
  rsync -a --delete "$HOME/.claude/scheduled-tasks/" "$private/.claude/scheduled-tasks/"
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
fi

for dir in "$HOME"/code/*/; do
  [[ -d $dir/.git ]] || continue # a worktree has a .git file, not a folder
  url=$(git -C "$dir" config remote.origin.url) || continue
  [[ $url == */dotfiles.git ]] || echo "$(basename "$dir") $url"
done > "$private/repos.txt"

# Claude's memory: normal folders, because Claude can refuse to write through a link
(cd "$HOME/.claude/projects" && find . -path './*/memory/*' -type f ! -name .DS_Store -print0) |
  rsync -a --from0 --files-from=- "$HOME/.claude/projects/" "$stage/projects/"

(umask 077 && tar -czf "$file" -C "$stage" private projects)
echo "Packed $(find "$stage" -type f | wc -l | tr -d ' ') files, $(du -h "$file" | cut -f1 | tr -d ' '): $file"
