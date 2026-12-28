#!/bin/bash
# Copy what is in no git repo. Run on the new Mac:
#   copy-from-old-mac.sh omrimor@old-mac.local:   over the network (old Mac: turn on Remote Login)
#   copy-from-old-mac.sh /Volumes/disk/omrimor    from a disk that holds the old home folder
# Add --dry-run to list the files only. Never deletes, and keeps a file that is newer here.
set -uo pipefail

from=${1:?old home folder, like omrimor@old-mac.local: or /Volumes/disk/omrimor}
shift
[[ $from == *: ]] || from=${from%/}/
repo=$(cd "$(dirname "$0")/.." && pwd -P)
failed=0

# One connection for every copy, so the password is asked once
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
export RSYNC_RSH="ssh -o ControlMaster=auto -o ControlPath=$HOME/.ssh/copy-%C -o ControlPersist=60"

copy() {
  echo "== $1"
  mkdir -p "$2"
  rsync -au --partial --exclude node_modules --exclude .DS_Store "${@:3}" "$from$1" "$2/" || failed=1
}

copy code/dotfiles-next/private/ "$repo/private" "$@"
copy .claude/projects "$HOME/.claude" "$@"
copy .claude/history.jsonl "$HOME/.claude" "$@"
copy .claude/scheduled-tasks "$HOME/.claude" "$@"
copy .aws/config "$HOME/.aws" "$@"
copy .kube/config "$HOME/.kube" "$@"
copy .zsh_history "$HOME" "$@"
# Other folders that are in no repo, one path per line
while read -r path <&3; do
  [[ -z $path ]] || copy "$path" "$HOME/$(dirname "$path")" "$@"
done 3< <(cat "$repo/private/copy.txt" 2>/dev/null)

[[ $failed == 0 ]] || { echo "Some folders failed. Run the same command again." >&2; exit 1; }
echo "Now run: $repo/install.sh link repos"
