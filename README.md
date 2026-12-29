# omrimor/dotfiles

Set up a new Mac with one command: apps, command-line tools, shell, git, VS Code, Claude Code, macOS settings and Xcode.

Two things make a complete Mac:

| Part | Where it comes from |
| --- | --- |
| Everything public | This repo |
| Work config, Claude settings and Claude's memory | One small file that you pack on your current Mac |

You need a Mac with Apple silicon.

## Quick start

For when you have done this before. [Set up a new Mac](#set-up-a-new-mac) explains every step.

**Current Mac:** pack the private files, then upload the file from your Desktop to your work Google Drive.

```bash
~/.home/scripts/pack.sh
```

**New Mac:** sign in to the App Store, then run these in order.

```bash
bash -c "$(curl -fsSL https://gist.githubusercontent.com/omrimor/02253c729d087e1753d8ae62f77661fd/raw/setup.sh)"
```

Download the packed file from Google Drive. Open a new terminal.

```bash
~/.home/scripts/unpack.sh "$(ls -t ~/Downloads/mac-private-*.tgz | head -1)"
```

```bash
~/.home/scripts/check.sh
```

## Set up a new Mac

### 1. On your current Mac: push your code

Commit and push every branch you want to keep. The packed file holds no code, and the new Mac gets only what is on GitHub.

### 2. On your current Mac: pack the private files

```bash
~/.home/scripts/pack.sh
```

> [!NOTE]
> "No such file"? This Mac has the [old layout](#old-layout). Run `~/code/dotfiles-next/scripts/pack.sh` instead.

You should see:

```text
Packed 468 files, 964K: /Users/you/Desktop/mac-private-2026-12-29.tgz
```

Upload that file to your work Google Drive. Do not share it, and do not put it in a git repo: it holds work config.

Pack on the day you switch. The file is a copy of that moment and does not update itself.

| In the file | Not in the file |
| --- | --- |
| Claude settings, skills, rules, hooks and memory | Claude conversations |
| Work git email, work shell settings, AWS SSO settings | Passwords, logins and tokens |
| The list of repos to clone | Code that you did not push |

### 3. On the new Mac: get ready

1. Install the macOS updates.
2. Open the App Store and sign in. Xcode needs it.
3. Keep your phone near you. You sign in to GitHub before 1Password is on this Mac.

### 4. On the new Mac: run the setup

Open Terminal and paste:

```bash
bash -c "$(curl -fsSL https://gist.githubusercontent.com/omrimor/02253c729d087e1753d8ae62f77661fd/raw/setup.sh)"
```

Stay close, because it asks for a few things:

| It asks for | Do this |
| --- | --- |
| Your Mac password, more than once | Type it and press Return. Nothing shows while you type. |
| To press Return | Press it. Homebrew starts to install. |
| A GitHub login | Copy the code from the terminal and paste it in the browser page that opens. |

Xcode and the iOS Simulator come last. They are about 20 GB.

You should see this at the end:

```text
Done. Open a new terminal, then run scripts/check.sh
```

If you see `Failed: ...`, the other steps are still done. Go to [If something fails](#if-something-fails).

Now open a new terminal window. The old one does not have the new shell settings.

### 5. On the new Mac: unpack the private files

1. Open 1Password and sign in.
2. Open Brave, go to your work Google Drive and download the packed file. Safari can open the file by itself and change it.
3. Run:

   ```bash
   ~/.home/scripts/unpack.sh "$(ls -t ~/Downloads/mac-private-*.tgz | head -1)"
   ```

This takes the newest packed file in Downloads, links the private files and clones your repos into `~/code`. It ends with the same `Done.` line.

### 6. On the new Mac: sign in

See what is left:

```bash
~/.home/scripts/check.sh
```

Each `MISS` line has its fix on the line below it:

```text
Logins
  ok   GitHub
  MISS npm
       npm login
```

Fix one, then run `check.sh` again. Fixes that start with `./` or `scripts/` run from `~/.home`.

`check.sh` cannot see these, so do them by hand:

- [ ] Okta Verify
- [ ] VPN
- [ ] Vault
- [ ] AWS: `aws sso login`
- [ ] Connectors on claude.ai
- [ ] Log out of the Mac and in again, for the keyboard and trackpad settings

You are done when `check.sh` shows no `MISS`.

## Every day

The config files in your home folder are links into `~/.home`. When you edit one, you edit this repo.

See what is not on GitHub yet:

```bash
drift
```

`drift` only reports. `No drift.` means that this Mac and the repo match. It does not check when you last ran `pack.sh`.

### Change a config file

Edit it as usual, for example `~/.zshrc`. Then commit and push:

```bash
cd ~/.home && git add -p && git commit && git push
```

### Add an app

1. Add a line to `Brewfile`: `cask "name"` for an app, `brew "name"` for a command-line tool. Find the name with `brew search`.
2. Install it:

   ```bash
   ~/.home/install.sh brew
   ```

3. Commit and push.

To keep an app off new Macs and out of `drift`, put its name in `private/ignore-apps.txt`.

### Add a config file

1. Put the file in `home/`, at the path it has in your home folder. `~/.config/foo/config` becomes `home/.config/foo/config`. Use `private/` in place of `home/` if it is about work.
2. Link it:

   ```bash
   ~/.home/install.sh link
   ```

3. Commit and push. For `private/`, run `pack.sh` again and upload the new file.

> [!WARNING]
> This repo is public. Work names, internal hosts and tokens never go in `home/`.

### Change a macOS setting

Edit its row in `scripts/macos.sh`, then run:

```bash
~/.home/install.sh macos
```

## If something fails

Every script can run again. Nothing gets installed twice, and no file gets deleted.

| You see | Do this |
| --- | --- |
| `Failed: brew` (or another step) | Read the error above it and fix the cause. Then run only that step: `~/.home/install.sh brew` |
| Homebrew says that there is already an app at that path | `brew install --cask --adopt NAME`, then `~/.home/install.sh brew` |
| `Sign in to the App Store, install Xcode there` | Do that, then `~/.home/install.sh xcode` |
| A repo does not clone | Check that `gh auth status` shows the right account. Then `~/.home/install.sh repos` |
| `brew: command not found` or `drift: command not found` | Open a new terminal window |
| `no matches found: .../mac-private-*.tgz` | The packed file is not in Downloads. Download it, or give its path: `~/.home/scripts/unpack.sh PATH` |
| `No private/repos.txt yet` | Normal before step 5 |
| `replaced by a normal file` in `drift` | An app replaced the link. Run the `diff` command that `drift` shows, copy what you want to keep into `~/.home`, then `~/.home/install.sh link` |
| `This Mac uses the old dotfiles layout` | See [Old layout](#old-layout) |
| A file you had is gone | It is in `~/.dotfiles-backup`, in a folder named after the date and time |

## Reference

### Commands

| Command | What it does |
| --- | --- |
| `setup.sh` | First run on a new Mac: Homebrew, GitHub login, this repo, then `install.sh`. The gist holds the same file. |
| `install.sh [step ...]` | Runs all steps, or only the ones you name |
| `scripts/check.sh` | Shows what is missing. Changes nothing. |
| `scripts/drift.sh` | Shows what is not on GitHub yet. Changes nothing. Same as `drift`. |
| `scripts/pack.sh [folder]` | Packs the private files. The default folder is `~/Desktop`. |
| `scripts/unpack.sh FILE` | Restores them, then links and clones. Keeps a file that is newer on this Mac. |
| `scripts/copy-from-old-mac.sh FROM` | Optional: [copies large history](#bring-large-history-optional) |

### Install steps

| Step | What it does |
| --- | --- |
| `brew` | Installs everything in `Brewfile` |
| `link` | Links `home/` and `private/` into your home folder. Moves a file that is in the way to `~/.dotfiles-backup`. |
| `claude` | Installs Claude Code with Anthropic's own installer, not with Homebrew |
| `repos` | Clones the repos in `private/repos.txt` into `~/code` and installs their Node version |
| `macos` | Applies the macOS settings, and Touch ID for `sudo` |
| `xcode` | Installs Xcode and the iOS Simulator |

### Files

| Path | What |
| --- | --- |
| `home/` | Public config. Same paths as in your home folder. |
| `private/` | Private config. Git ignores it, and only `pack.sh` moves it. |
| `private/repos.txt` | Repos to clone. `pack.sh` writes it from `~/code`. |
| `private/ignore-apps.txt` | Apps that `drift` skips |
| `private/copy.txt` | Extra folders for `copy-from-old-mac.sh` |
| `Brewfile` | Command-line tools, apps and VS Code extensions |
| `Brewfile.android` | Android tools. Not part of the setup. |

### Android tools (optional)

```bash
brew bundle --file ~/.home/Brewfile.android
```

### Bring large history (optional)

`pack.sh` leaves out Claude conversations, shell history and the folders in `private/copy.txt`. Copy them straight from the old Mac, after step 5:

1. On the old Mac, turn on System Settings > General > Sharing > Remote Login. The page shows the address, like `omrimor@old-mac.local`.
2. On the new Mac, run this with that address. Keep the `:` at the end.

   ```bash
   ~/.home/scripts/copy-from-old-mac.sh omrimor@old-mac.local:
   ```

Add `--dry-run` to see the list first.

### Old layout

> [!WARNING]
> Do not run `git pull` in a `~/.home` that has a `config.symlink` folder. It breaks the shell and the app config on that Mac.

Those Macs use an older version of this repo, and `setup.sh` stops there without a change. You can still pack from one: run `scripts/pack.sh` from the separate clone that holds `private/`, for example `~/code/dotfiles-next`.

## Credits

Started from [cpojer/dotfiles](https://github.com/cpojer/dotfiles) and the post [Set up a new Mac, Fast](https://cpojer.net/posts/set-up-a-new-mac-fast).
