# `omrimor/dotfiles`

My Mac setup. Started from [cpojer/dotfiles](https://github.com/cpojer/dotfiles) and his post [Set up a new Mac, Fast](https://cpojer.net/posts/set-up-a-new-mac-fast).

## New Mac

1. On the old Mac, run `scripts/snapshot-private.sh` in `~/code/dotfiles-next`. Then turn on System Settings > General > Sharing > Remote Login.
2. On the new Mac, sign in to the App Store, then run:

   ```bash
   bash -c "$(curl -fsSL https://gist.githubusercontent.com/omrimor/02253c729d087e1753d8ae62f77661fd/raw/setup.sh)"
   ```

3. Copy the private files and local folders:

   ```bash
   ~/.home/scripts/copy-from-old-mac.sh omrimor@old-mac.local:
   ```

4. Link the private files and clone the repos:

   ```bash
   ~/.home/install.sh link repos
   ```

5. See what is left, mostly logins:

   ```bash
   ~/.home/scripts/check.sh
   ```

Every script can run again.

## What is where

| Path | What |
| --- | --- |
| `setup.sh` | First script on a new Mac. The gist holds the same file. |
| `install.sh` | Runs the steps `brew link claude repos macos xcode`, or only the ones you name |
| `home/` | Each file is linked to the same path in `~` |
| `private/` | Same as `home/`, but git ignores it: Claude settings, work email, internal hosts. Also `repos.txt` (repos to clone) and `copy.txt` (folders to copy) |
| `Brewfile` | Command-line tools, apps and VS Code extensions |
| `Brewfile.android` | Android builds: `brew bundle --file=Brewfile.android` |
| `scripts/macos.sh` | macOS settings, one per row |

This repo is public. Put anything about work in `private/`.

## Old Mac

Do not pull this version into an existing `~/.home`. The old layout linked `~/.zshrc` and all of `~/.config` to folders that no longer exist here, so a pull breaks both.
