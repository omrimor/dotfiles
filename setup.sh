#!/bin/bash
# Set up a new Mac. Safe to run again.
#   bash -c "$(curl -fsSL https://gist.githubusercontent.com/omrimor/02253c729d087e1753d8ae62f77661fd/raw/setup.sh)"
# Source: https://github.com/omrimor/dotfiles/blob/main/setup.sh
set -euo pipefail

main() {
  local dir=$HOME/.home

  # On the old layout, a pull removes the folders that ~/.zshrc and ~/.config link into
  if [[ -d $dir/config.symlink ]]; then
    echo "This Mac uses the old dotfiles layout. Nothing was changed. See \"Old Mac\" in the README." >&2
    exit 1
  fi

  # Also installs Apple's Command Line Tools
  if [[ ! -x /opt/homebrew/bin/brew ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"

  brew install git gh
  gh auth status --hostname github.com >/dev/null 2>&1 ||
    gh auth login --hostname github.com --git-protocol https --web

  if [[ -d $dir/.git ]]; then
    git -C "$dir" pull --ff-only
  else
    git clone https://github.com/omrimor/dotfiles.git "$dir"
  fi
  exec "$dir/install.sh"
}

main
