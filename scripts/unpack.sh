#!/bin/bash
# Unpack the file from pack.sh, link its files and clone the repos. Run on the new Mac:
#   unpack.sh ~/Downloads/mac-private-2026-12-29.tgz
# Can run again with a later file. Deletes nothing, and keeps a file that is newer here.
set -euo pipefail

file=${1:?the file from pack.sh, like ~/Downloads/mac-private-2026-12-29.tgz}
repo=$(cd "$(dirname "$0")/.." && pwd -P)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
tar -xzf "$file" -C "$stage"
mkdir -p "$repo/private" "$HOME/.claude/projects"
rsync -au "$stage/private/" "$repo/private/"
rsync -au "$stage/projects/" "$HOME/.claude/projects/"
exec "$repo/install.sh" link repos
