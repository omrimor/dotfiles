#!/bin/bash
# Show what on this Mac is not on GitHub yet. Changes nothing. Exit 1 if there is drift.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export HOMEBREW_NO_AUTO_UPDATE=1
out=$(mktemp -d)
ignore=private/ignore-apps.txt
[[ -f $ignore ]] || ignore=/dev/null
trap 'rm -rf "$out"' EXIT

# Uncommitted, unpushed or missing commits
repo() {
  local upstream
  git status --short
  upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null) ||
    { echo "branch $(git branch --show-current) is not on GitHub"; return; }
  [[ $upstream == origin/main ]] || echo "on branch $upstream, a new Mac gets origin/main"
  git fetch --quiet 2>/dev/null || echo "could not reach GitHub, the lines below may be old"
  git log --format='not pushed: %h %s' '@{upstream}..'
  git log --format='not pulled: %h %s' '..@{upstream}'
}

# Claude files next to the linked ones that are not in private/
claude_files() {
  find "$HOME/.claude/rules" "$HOME/.claude/skills" "$HOME/.claude/scheduled-tasks" "$HOME/.claude/hooks" \
    -mindepth 1 -maxdepth 1 ! -type l ! -name '.*' ! -name synced ! -name '*.json' 2>/dev/null |
    while read -r path; do
      # A scheduled task is a real folder that holds a linked file
      [[ -L $path/SKILL.md ]] || echo "$path"
    done
}

# Names of one kind (brew, cask, vscode) in the Brewfiles
listed() { sed -nE "s/^$1 \"([^\"]+)\".*/\1/p" Brewfile Brewfile.android; }
# Names on stdin that are not in the Brewfiles, as "label: name"
unlisted() { grep -vxiFf <(listed "$1") | sed "s/^/$2: /"; }

installed_extra() {
  {
    brew leaves --installed-on-request | unlisted brew formula
    brew list --cask -1 | unlisted cask cask
    code --list-extensions 2>/dev/null | unlisted vscode "VS Code"
    apps_by_hand
  } 2>/dev/null | wanted
}

# Apps that no installed or listed cask owns. Installed casks are read from their receipts:
# one cask from an untrusted tap makes "brew info" fail for all of them.
apps_by_hand() {
  # shellcheck disable=SC2046
  ls /Applications | sed -n 's/\.app$//p' | grep -vxFf <(printf '%s\n' Safari Xcode
    {
      jq -c '.uninstall_artifacts[]?' "$(brew --prefix)"/Caskroom/*/.metadata/INSTALL_RECEIPT.json
      brew info --cask --json=v2 $(listed cask) | jq -c '.casks[].artifacts[]'
    } | jq -r '.app[]? | strings | split("/")[-1] | sub("\\.app$"; "")') | sed 's/^/app: /'
}

# Drop "kind: name" lines whose name is in private/ignore-apps.txt, one per line. "#" starts a comment.
wanted() {
  awk 'FILENAME != "-" {sub(/ *#.*/, ""); skip[$0]; next}
       {name = $0; sub(/^[^:]*: /, "", name)} !(name in skip)' "$ignore" -
}

titles=(
  "Repo, $PWD"
  "Links"
  "Claude files that pack.sh misses. Move them to private/, then run install.sh link"
  "Installed, but in no Brewfile. Add them, or put the name in private/ignore-apps.txt"
  "macOS settings, now -> repo"
)
repo >"$out/0" &
scripts/link.sh --check >"$out/1" 2>&1 &
claude_files >"$out/2" &
installed_extra >"$out/3" &
scripts/macos.sh --check >"$out/4" &
wait

drift=0
for i in "${!titles[@]}"; do
  [[ -s $out/$i ]] || continue
  drift=1
  echo "${titles[$i]}"
  sed 's/^/  /' "$out/$i"
done
[[ $drift == 0 ]] && echo "No drift."
exit $drift
