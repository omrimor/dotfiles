#!/bin/bash
# Link every file in home/ and private/ to the same path under $HOME.
# A file already there moves to ~/.dotfiles-backup first. Nothing is deleted.
#   link.sh          make the links
#   link.sh --check  only report, exit 1 if a link is missing or wrong
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd -P)
backup=$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)
check=${1:-}
bad=0

# The old layout linked all of ~/.config into the repo. Writing through that link
# would put app state and tokens in a public checkout.
if [[ -L $HOME/.config ]]; then
  echo "$HOME/.config is a symlink from the old dotfiles. Replace it with a real folder first (README, \"Old layout\")." >&2
  exit 1
fi

# A skill is one link to its folder, so files added to it later stay in the repo.
list() {
  (cd "$1" && find . -path './.claude/skills/*' -prune -print0 -o \
    \( -type f -o -type l \) ! -name .DS_Store \
    ! -path ./repos.txt ! -path ./copy.txt ! -path ./ignore-apps.txt -print0)
}

link() {
  local src=$1 dst=$2 rel=$3
  [[ -L $dst && $(readlink "$dst") == "$src" ]] && return
  if [[ $check == --check ]]; then
    if [[ -e $dst && ! -L $dst ]]; then
      echo "replaced by a normal file: $dst"
      echo "  compare: diff -r '$dst' '$src'"
    else
      echo "not linked: $dst"
    fi
    bad=1
    return
  fi
  if [[ -e $dst || -L $dst ]]; then
    mkdir -p "$backup/$(dirname "$rel")"
    mv "$dst" "$backup/$rel"
    echo "backed up: $dst -> $backup/$rel"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked: $dst"
}

for tree in home private; do
  [[ -d $repo/$tree ]] || continue
  while IFS= read -r -d '' path; do
    path=${path#./}
    link "$repo/$tree/$path" "$HOME/$path" "$path"
  done < <(list "$repo/$tree")
done
exit $bad
