#!/bin/bash
# Report what is still missing. Read-only.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

missing=0
ok()   { printf '  ok   %s\n' "$1"; }
miss() { printf '  MISS %s\n       %s\n' "$1" "$2"; missing=1; }
# check "what" "how to fix it" command...
check() { local what=$1 fix=$2; shift 2; if "$@" >/dev/null 2>&1; then ok "$what"; else miss "$what" "$fix"; fi; }

echo "Setup"
check "Brewfile installed" "./install.sh brew" brew bundle check --file=Brewfile
check "dotfiles linked" "./install.sh link" scripts/link.sh --check
check "macOS settings" "./install.sh macos" scripts/macos.sh --check
check "Touch ID for sudo" "./install.sh macos" grep -q '^auth.*pam_tid' /etc/pam.d/sudo_local
check "iOS Simulator" "./install.sh xcode" sh -c 'xcrun simctl list runtimes | grep -q "^iOS"'
check "private files" "scripts/copy-from-old-mac.sh" test -f private/.claude/settings.json

echo "Git"
check "email" "home/.gitconfig is not linked" git config --global user.email
check "pager" "./install.sh brew" command -v delta
check "work email file" "scripts/copy-from-old-mac.sh, then ./install.sh link" test -f "$HOME/.gitconfig.local"

echo "Logins"
check "GitHub" "gh auth login" gh auth status
check "npm" "npm login" npm whoami
check "Claude Code" "run claude, then /login" sh -c 'claude auth status | grep -q "loggedIn.*true"'
check "Docker running" "open -a Docker" docker info

echo "By hand: 1Password, Okta Verify, VPN, Rex (no Homebrew cask), claude.ai connectors, Vault, AWS SSO"
exit $missing
