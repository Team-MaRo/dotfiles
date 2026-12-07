---
status: proposed
date: 2026-12-06
decision-makers: [D3strukt0r]
---

# A Linux desktop without root that resets with updates: SteamOS's zsh, Homebrew and Flatpak, OpenSSH's agent

## Context and Problem Statement

The Steam Deck is the first Linux desktop machine on this setup. SteamOS keeps its root
filesystem read-only and replaces it with every update; only `/home` persists, and the `deck`
user has no password, so no `sudo`, by default. Checked on 2026-12-06 (SteamOS 3.9.5):

- zsh 5.9.2 is part of the SteamOS image (`/usr/bin/zsh`, listed in `/etc/shells`); the login
  shell is bash.
- Homebrew was installed by hand into `/home/linuxbrew/.linuxbrew` about two years earlier and
  survived every update. Homebrew does not list SteamOS as supported and SteamOS has no compiler,
  but every command-line tool the setup wants has a prebuilt Linux bottle.
- 1Password runs as a Flatpak, the only way that needs no root. Its Flatpak has no SSH agent and
  no integration with the 1Password CLI (1Password's documentation, and the app's own settings).
- Most apps were already Flatpaks, and `brew bundle` installs Flatpaks on Linux.

How do the shell, packages, SSH and 1Password work on a machine like this?

## Decision Drivers

- Everything in the home folder: nothing that a SteamOS update removes or that needs root.
- The same repository, package lists and scripts as on the Macs.
- Nothing that can break logging in, in Desktop Mode or over SSH.
- Signed commits and pushes from the terminal and from a Flatpak git app (SmartGit).

## Considered Options

For zsh:

- SteamOS's zsh, started by a Konsole profile; the login shell stays bash
- Homebrew's zsh, started by a Konsole profile
- SteamOS's zsh as the login shell (`chsh`)
- Nix, or a static zsh in `~/.local`, or bash with starship only (researched 2026-12-06; not
  needed, because zsh exists on the machine)

For SSH:

- The key on disk with a passphrase, held by OpenSSH's agent (systemd user socket)
- The key on disk without a passphrase
- Pushing over HTTPS with the GitHub CLI's credentials
- 1Password from its tarball instead of the Flatpak, for its SSH agent (needs root to install)

## Decision Outcome

The user's choices on 2026-12-06; Claude recommended SteamOS's zsh with a Konsole profile and the
1Password CLI from Homebrew, the user chose the passphrase and agent for SSH over the recommended
key without one.

- **zsh**: SteamOS's own, started as a login shell by a Konsole profile from this repository,
  which a script makes Konsole's default. The login shell stays bash, so Game Mode, SSH logins
  and a recovery shell do not depend on it.
- **Packages**: Homebrew for command-line tools and fonts, Flatpak for apps, both listed in
  `packages.linux` and installed by `brew bundle` ([0011](0011-packages-declared-in-repo.md)).
  The package script runs only where Homebrew already exists; installing Homebrew needs `sudo`
  once and stays a manual step ([runbook](../runbooks/linux.md)). starship and mise come from
  Homebrew, as on Apple Silicon Macs. A formula without a bottle counts as a source build, for
  which Homebrew wants a `gcc`; a script links Homebrew's own gcc under that name (added
  2026-12-07, for cc-statusline, which only downloads a prebuilt binary).
- **SSH**: the personal key in `~/.ssh` under OpenSSH's default name, with a passphrase.
  OpenSSH's agent runs as a systemd user socket, `~/.config/environment.d/` points the whole
  session at it, so Flatpaks with SSH access (SmartGit) use it too, and `AddKeysToAgent` asks for
  the passphrase once per session. Where ssh has no terminal (a command run from Claude Code or a
  script), KDE's `ksshaskpass` asks in a dialog (added 2026-12-07).
- **1Password CLI**: from Homebrew, signed in on its own (`op account add`), so `chezmoi apply`
  asks for the master password when its session has expired. Templates name the account so that
  this standalone CLI matches it ([0012](0012-private-details-from-1password.md)).
- **Runtimes**: no PHP and no Rust on the Steam Deck: without a C compiler PHP cannot be built
  and Rust cannot link ([0010](0010-mise-for-runtimes.md)).

### Consequences

- Good, because nothing lives outside `/home`, so SteamOS updates cannot remove it.
- Good, because the Deck uses the same package lists, Brewfile and scripts as the Macs.
- Good, because a broken zsh setup only affects Konsole, never logging in.
- Bad, because the shell depends on Valve keeping zsh in the image. If it disappears, Konsole's
  profile fails to start a shell, and Homebrew's zsh is the replacement.
- Bad, because the SSH key exists as a file on the machine, protected by its passphrase, instead
  of only in 1Password.
- Bad, because the 1Password CLI and SSH ask for their passwords per session, where the Macs use
  the unlocked app.
- Bad, because shells outside Konsole (Konsole's other profiles, SSH logins) stay bash.

## Pros and Cons of the Options

### Homebrew's zsh

- Good, because it does not depend on the SteamOS image.
- Bad, because one more package for a shell the system already has.

### zsh as the login shell

- Good, because every terminal and the session's environment would use it.
- Bad, because `chsh` needs a password for `deck`, and a zsh missing after an update would break
  logging in.

### The key without a passphrase

- Good, because nothing to type and no agent to set up.
- Bad, because whoever has the file has the key.

### HTTPS with the GitHub CLI

- Good, because no SSH key for GitHub.
- Bad, because the SSH hosts from 1Password still need a key.

### 1Password from its tarball

- Good, because its SSH agent and CLI integration would work as on the Macs.
- Bad, because its installation needs root and parts of it live outside `/home`.

## More Information

- 1Password's Linux packages and what the Flatpak lacks: https://support.1password.com/install-linux/
- `brew bundle` and Flatpak: https://docs.brew.sh/Brew-Bundle-and-Brewfile
- OpenSSH's agent as a systemd user unit: https://wiki.archlinux.org/title/SSH_keys
