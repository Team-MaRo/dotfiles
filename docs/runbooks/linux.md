# Linux and the Steam Deck: manual steps

What a Linux machine needs beyond the installer, written for the Steam Deck (SteamOS, Desktop
Mode): settings and apps that have no command line, need root once, or are bound to an account.
Everything else is applied by chezmoi, through the scripts in
[`home/.chezmoiscripts/`](../../home/.chezmoiscripts). Why SteamOS is set up this way:
[0015](../adr/0015-steamos-without-root.md). UI labels are quoted as KDE shows them in German,
with the English label in parentheses.

## Before the installer

1. **Homebrew**, once per machine. Its installer needs `sudo` to create `/home/linuxbrew`, so the
   `deck` user needs a password first (`passwd`). Then follow https://brew.sh, and
   `brew install gcc`: Homebrew's programs on the Steam Deck load its `libgcc_s`, so gcc may never
   be uninstalled. Homebrew's glibc is not installed on a new Deck (Homebrew refuses it where the
   system's glibc is newer); on D3strukt0r's Steam Deck, where it was installed in 2025, it is
   Homebrew's loader and stays, and `packages.linux.steamdeck` lists it for that machine.
   `brew doctor` reports `bin/gcc` as a file Homebrew did not create: a chezmoi script links it
   to Homebrew's gcc, so formulae without a bottle install. Everything Homebrew installs stays in
   `/home`, which SteamOS updates keep.
   Not repeated on 2026-12-06: the Steam Deck, bought in December 2024, already had Homebrew.
2. **1Password**: install the Flatpak from 1Password's own remote,
   `flatpak install https://downloads.1password.com/linux/flatpak/1Password.flatpakref`, and
   sign in. Its Flatpak has no SSH agent and no CLI integration.
3. **1Password CLI**: `brew install --cask 1password-cli`, then once
   `op account add --address my.1password.com` (with the Secret Key). Without it, the templates
   that read 1Password skip their files.
4. **SSH key**: the personal key as `~/.ssh/id_ed25519` (OpenSSH's default name), with a
   passphrase (`ssh-keygen -p -f ~/.ssh/id_ed25519`).
5. **GPG key**: the import script asks 1Password for it. To import it by hand:
   `eval "$(op signin --account my.1password.com)" && op document get <document id> --account my.1password.com | gpg --import`
   (the document id is in
   [`run_after_90-gpg-secret-keys.sh.tmpl`](../../home/.chezmoiscripts/run_after_90-gpg-secret-keys.sh.tmpl)).
   Piped, the key never lands in a file.
6. Run the installer as in the [README](../../README.md), from Konsole: its bash puts Homebrew on
   the PATH. `chezmoi apply` asks for 1Password's master password when the CLI's session has
   expired, and may ask before replacing files left by an earlier setup.

## After the installer

1. **Log out and back in** once: the session then has OpenSSH's agent
   (`~/.config/environment.d/ssh-agent.conf`).
2. Open Konsole, which now starts the "Dotfiles" profile with zsh, then run `chezmoi apply` a
   second time. A script that looks a tool up on the PATH renders empty when the first apply
   ran from a shell without that tool's folder on its PATH.
3. Check signing in a throwaway repository:
   `cd "$(mktemp -d)" && git init -q && git commit --allow-empty -m "test: signing" && git log --show-signature -1`.
   gpg asks for the key's passphrase in a dialog.

## After pulling changes

- A change to [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) needs `chezmoi init`
  before `chezmoi apply`.

## Upgrades

- Homebrew: `brew upgrade`. There is no schedule as on macOS: `brew autoupdate` uses launchd.
- Flatpaks: `flatpak update`, or Discover.
- Runtimes: `mise upgrade`.
- Emulators: EmuDeck's own update.

## 1Password CLI

- `chezmoi apply`, `diff` and `update` sign in to 1Password on every run and ask for the master
  password, so they need a terminal: run them from Konsole, not from an app's command runner.
- When `op` asks for the password and then reports "You are not currently signed in"
  (`op signin --debug` shows "session is no longer valid" after the requests succeeded), register
  the CLI again, with the Secret Key:
  `op account forget my && op account add --address my.1password.com`. Seen on 2026-12-07; why
  1Password dropped the earlier registration is not known.

## Terminal

- **Konsole**: the "Dotfiles" profile is a link into this repository, so a change made in
  Konsole's profile settings lands there. Its font, MesloLGS NF, comes from the package list.
- **Shell**: zsh is SteamOS's own and only Konsole's profile starts it; the login shell stays bash
  ([0015](../adr/0015-steamos-without-root.md)). If a SteamOS update removes zsh, add `zsh` to
  `packages.linux` and set the profile's command to Homebrew's zsh.

## Apps

### Every Linux machine

- **git identity**: set in
  [`profile.tmpl`](../../home/dot_config/private_git/profile.tmpl) per person, not in SmartGit
  or with `git config --global`. `~/.gitconfig` is a link to the shared file in this repository.
- **SmartGit** signs and pushes through the host's gpg-agent and SSH agent; pushing needs the
  login after the installer (step 1).

### Steam Deck

These steps come from the dotbot setup's Steam Deck notes and were not repeated on 2026-12-06.

- **KDE Wallet**: set it up first, by starting Brave, before apps that keep passwords in it.
- **VS Code** and **Signal** use KDE Wallet only when told to: copy
  `/var/lib/flatpak/exports/share/applications/com.visualstudio.code.desktop` to
  `~/.local/share/applications/` and add `--password-store=gnome-libsecret` to its command; for
  Signal, `flatpak override --user --env=SIGNAL_PASSWORD_STORE=gnome-libsecret org.signal.Signal`.
- **EmuDeck** (https://www.emudeck.com/): installs and updates the emulators, which are therefore
  not in the package list. Its export and import tools move saves and settings between machines.
- **Decky Loader** (https://decky.xyz/): needs `sudo`; its plugins are installed from its store
  in Game Mode.
