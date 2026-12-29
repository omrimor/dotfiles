# `omrimor/dotfiles`

My Mac setup. Started from [cpojer/dotfiles](https://github.com/cpojer/dotfiles) and his post [Set up a new Mac, Fast](https://cpojer.net/posts/set-up-a-new-mac-fast).

## New Mac

1. On the Mac you use now, pack the private files, about 1 MB. Put the file in your work Google Drive:

   ```bash
   ~/.home/scripts/pack.sh
   ```

2. On the new Mac, sign in to the App Store, then run:

   ```bash
   bash -c "$(curl -fsSL https://gist.githubusercontent.com/omrimor/02253c729d087e1753d8ae62f77661fd/raw/setup.sh)"
   ```

3. Download the packed file, then unpack it. This also clones the repos:

   ```bash
   ~/.home/scripts/unpack.sh ~/Downloads/mac-private-*.tgz
   ```

4. See what is left, mostly logins:

   ```bash
   ~/.home/scripts/check.sh
   ```

Every script can run again. Without the packed file, everything public still installs.

## Every day

The files in `~` are links into this folder, so an edit to a live config file is an edit here. See what is not on GitHub yet:

```bash
drift
```

It lists uncommitted and unpushed changes, links that an app replaced, Claude files that `pack.sh` misses, apps and VS Code extensions that are in no Brewfile, and macOS settings that differ. It changes nothing: commit and push yourself. Run `pack.sh` now and then too, because `private/` is on no GitHub repo.

## What is where

| Path | What |
| --- | --- |
| `setup.sh` | First script on a new Mac. The gist holds the same file. |
| `install.sh` | Runs the steps `brew link claude repos macos xcode`, or only the ones you name |
| `home/` | Each file is linked to the same path in `~` |
| `private/` | Same as `home/`, but git ignores it: Claude settings, work email, internal hosts. Also `repos.txt` (repos to clone), `copy.txt` (folders to copy) and `ignore-apps.txt` (apps that `drift.sh` skips) |
| `scripts/pack.sh`, `scripts/unpack.sh` | Move `private/` and Claude's memory to another Mac in one file |
| `Brewfile` | Command-line tools, apps and VS Code extensions |
| `Brewfile.android` | Android builds: `brew bundle --file=Brewfile.android` |
| `scripts/macos.sh` | macOS settings, one per row |
| `scripts/drift.sh` | What on this Mac is not on GitHub yet |

This repo is public. Put anything about work in `private/`.

## Large history, optional

`pack.sh` leaves out Claude conversations, shell history and the folders in `copy.txt`. To bring them along, turn on System Settings > General > Sharing > Remote Login on the old Mac. Then run this on the new Mac:

```bash
~/.home/scripts/copy-from-old-mac.sh omrimor@old-mac.local:
```

## Old layout

Do not pull this version into a `~/.home` that has a `config.symlink` folder. The old layout linked `~/.zshrc` and all of `~/.config` to folders that no longer exist here, so a pull breaks both. On such a Mac, run `scripts/pack.sh` from the separate clone that holds `private/`.
