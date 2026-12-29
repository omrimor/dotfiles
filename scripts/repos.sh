#!/bin/bash
# Clone the repos in private/repos.txt ("folder url" per line) and prepare Node for each.
set -uo pipefail

list=$(cd "$(dirname "$0")/.." && pwd -P)/private/repos.txt
[[ -f $list ]] || { echo "No private/repos.txt yet. scripts/unpack.sh brings it and clones the repos."; exit 0; }
eval "$(fnm env --shell bash)"
failed=0

while read -r folder url; do
  [[ -n $folder ]] || continue
  dir=$HOME/code/$folder
  [[ -d $dir ]] || git clone "$url" "$dir" </dev/null || { failed=1; continue; }
  [[ -f $dir/.nvmrc ]] || continue
  # fnm keeps global packages per Node version, so each version needs its own Corepack.
  (cd "$dir" && fnm use --install-if-missing && { command -v corepack >/dev/null || npm install -g corepack; } && corepack enable) </dev/null || failed=1
done < "$list"
exit $failed
