#!/bin/bash
# Install everything, or only the steps you name: ./install.sh link macos
# Every step can run again. A failed step does not stop the next one.
set -uo pipefail
cd "$(dirname "$0")" || exit 1

STEPS=(brew link claude repos macos xcode)

step_brew()   { brew bundle --file=Brewfile; }
step_link()   { scripts/link.sh; }
step_claude() { [[ -x $HOME/.local/bin/claude ]] || curl -fsSL https://claude.ai/install.sh | bash; }
step_repos()  { scripts/repos.sh; }
step_macos()  { scripts/macos.sh; }
step_xcode()  { scripts/xcode.sh; }

[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

[[ $# -gt 0 ]] || set -- "${STEPS[@]}"
for step in "$@"; do
  declare -F "step_$step" >/dev/null || { echo "Unknown step: $step. Steps: ${STEPS[*]}" >&2; exit 2; }
done

failed=()
for step in "$@"; do
  printf '\n== %s\n' "$step"
  "step_$step" || failed+=("$step")
done

if [[ ${#failed[@]} -gt 0 ]]; then
  printf '\nFailed: %s\nFix the cause, then run: ./install.sh %s\n' "${failed[*]}" "${failed[*]}"
  exit 1
fi
printf '\nDone. Open a new terminal, then run scripts/check.sh\n'
