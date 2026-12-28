# Architecture

The entry point to this repository's architecture, in the twelve chapters of
[arc42](https://arc42.org/overview). A chapter whose content already lives elsewhere is a link to
that place ([0001](adr/0001-documentation-arc42-and-madr.md)); only what spans the repository and
has no other home is written here.

## 1. Introduction and goals

The dotfiles of Team MaRo's two people: shell, git, SSH, editor and app configuration, plus the
packages each machine needs, for macOS, Windows, Linux including SteamOS, and throwaway cloud
environments. One command sets up a machine; chezmoi keeps it in line with this repository
afterwards. Installing and daily use: [README.md](../README.md). The quality goals are in
chapter 10.

## 2. Constraints

- Two people, machines on three operating systems, one repository
  ([0003](adr/0003-one-repo-profile-by-hostname.md)).
- A public repository: no secrets in it; secret values come from 1Password at apply time.
- SteamOS and cloud containers give no root: everything installs into the home folder
  ([0002](adr/0002-chezmoi.md)).
- Cloud environments run the installer without a terminal
  ([0006](adr/0006-ephemeral-profile.md)).
- Windows creates symlinks only with Developer Mode or administrator rights
  ([0004](adr/0004-symlinks-into-the-repo.md), [0014](adr/0014-symlinks-on-windows.md)).

## 3. Context and scope

| External system | What for | Record |
|---|---|---|
| GitHub | Hosts the repository; Codespaces and the Copilot cloud agent install it | [0007](adr/0007-org-repo-personal-forks.md), [0006](adr/0006-ephemeral-profile.md) |
| get.chezmoi.io | chezmoi's installer, used when chezmoi is missing | [0005](adr/0005-bootstrap-from-repo-root.md) |
| starship.rs, mise.run | The installers of starship and mise, where Homebrew does not provide them (Intel Macs; starship also in cloud environments and on Linux without Homebrew) | [0013](adr/0013-homebrew-on-intel-macs.md) |
| 1Password | Source of every secret value and of private details (SSH hosts, the Context7 key, the npm registry token, GPG secret keys); exceptions are named in ADR 0012 | [0012](adr/0012-private-details-from-1password.md) |
| Homebrew, winget, Flathub | Apps and command-line tools | [0011](adr/0011-packages-declared-in-repo.md) |
| GitHub repositories of zsh plugins | Cloned by antidote; antidote itself fetched by chezmoi | [0008](adr/0008-zsh-without-framework.md) |
| Cloud environments (Codespaces, Dev Containers, DevPod, Coder) | Run `install.sh` from the root | [0006](adr/0006-ephemeral-profile.md) |

Inside the boundary: everything chezmoi writes into a home folder, and the system settings that
have a command line (scripts, chapter 5). Outside: hardware, and settings or apps bound to a
window, an account or a licence, which stay manual steps (chapter 7).

## 4. Solution strategy

[0002](adr/0002-chezmoi.md) chezmoi manages everything,
[0003](adr/0003-one-repo-profile-by-hostname.md) one source with a profile per machine,
[0004](adr/0004-symlinks-into-the-repo.md) edited files are links into the repository,
[0005](adr/0005-bootstrap-from-repo-root.md) one installer per operating system in the root,
[0006](adr/0006-ephemeral-profile.md) cloud environments get a reduced profile.

## 5. Building block view

- **Bootstrap**: [`install.sh`](../install.sh), [`install.ps1`](../install.ps1),
  [`install.bat`](../install.bat).
- **Source state**: [`home/`](../home), selected by [`.chezmoiroot`](../.chezmoiroot). A file
  under it maps to the same path under `$HOME`, with chezmoi's prefixes (`dot_`, `private_`, …)
  translated.
- **Profile**: [`home/.chezmoi.toml.tmpl`](../home/.chezmoi.toml.tmpl) writes chezmoi's config,
  including the profile data every template reads.
- **Per-machine exclusions**: [`home/.chezmoiignore`](../home/.chezmoiignore).
- **zsh**: [`home/dot_zshrc`](../home/dot_zshrc) (interactive shell),
  [`home/dot_config/zsh/path.zsh`](../home/dot_config/zsh/path.zsh) (PATH and environment, also
  read by login shells through [`home/dot_zprofile`](../home/dot_zprofile)), the generated
  [`host.zsh`](../home/dot_config/zsh/host.zsh.tmpl) for profile-specific settings, functions in
  [`home/dot_config/zsh/functions/`](../home/dot_config/zsh/functions), plugins listed in
  [`home/dot_zsh_plugins.txt`](../home/dot_zsh_plugins.txt) for antidote
  ([0008](adr/0008-zsh-without-framework.md)).
- **PowerShell** (Windows): [`home/dot_config/powershell/profile.ps1`](../home/dot_config/powershell/profile.ps1),
  loaded by PowerShell 7's own profile in the Documents folder, which a
  [script](../home/.chezmoiscripts/run_onchange_after_15-powershell-profile.ps1.tmpl) writes.
- **Prompt**: [`home/dot_config/starship.toml`](../home/dot_config/starship.toml)
  ([0009](adr/0009-starship-prompt.md)); starship itself from Homebrew on Apple Silicon Macs and
  Linux with Homebrew (the Steam Deck), from its own installer on Intel Macs, in cloud
  environments and on Linux without Homebrew ([0013](adr/0013-homebrew-on-intel-macs.md)), from
  winget on Windows. PowerShell reads a variant generated from it,
  [`starship-pwsh.toml`](../home/dot_config/starship-pwsh.toml.tmpl), with the exit code and the
  duration on the left.
- **git**: [`home/dot_gitconfig`](../home/dot_gitconfig) (shared settings, and the work identity
  through `includeIf` for remotes on git.iwf.io, from
  the generated [`~/.gitconfig-iwf`](../home/private_dot_gitconfig-iwf.tmpl) on work machines), the
  generated [`profile`](../home/dot_config/private_git/profile.tmpl) (identity, signing, diff tool, and on
  Windows its OpenSSH and long paths, on Linux desktops the global ignore's path for Flatpak
  apps), the global ignore
  [`home/dot_config/private_git/ignore`](../home/dot_config/private_git/ignore).
- **SSH**: [`home/private_dot_ssh/config`](../home/private_dot_ssh/config) includes the generated
  files in `~/.ssh/config.d/`: the 1Password agent per operating system (on SteamOS, whose
  1Password Flatpak has no agent, OpenSSH's agent as a systemd user socket, made known to the
  session's apps by `~/.config/environment.d/ssh-agent.conf`), and the hosts from 1Password
  ([0012](adr/0012-private-details-from-1password.md)).
- **GPG**: [`home/private_dot_gnupg/`](../home/private_dot_gnupg) (agent with GPG Suite's
  pinentry on macOS, default key, keyserver). On Windows, git uses Gpg4win's gpg, whose keyring
  is in `%APPDATA%\gnupg`; `~/.gnupg` does not apply to it.
- **Packages**: [`home/.chezmoidata/packages.yaml`](../home/.chezmoidata/packages.yaml) (per
  operating system and group), rendered into `~/.config/homebrew/Brewfile` on macOS and Linux
  (with the Flatpak apps on Linux) and `~/.config/winget/packages.json` on Windows, and installed
  by the scripts in [`home/.chezmoiscripts/`](../home/.chezmoiscripts)
  ([0011](adr/0011-packages-declared-in-repo.md)).
- **Runtimes**: one list per person in [`home/dot_config/mise/`](../home/dot_config/mise);
  `~/.config/mise/config.toml` links to the person's list, and a generated
  [`conf.d/host.toml`](../home/dot_config/mise/conf.d/host.toml.tmpl) holds what differs per
  machine ([0010](adr/0010-mise-for-runtimes.md)).
- **Coding agents**: Claude Code's global instructions, settings and skills in
  [`home/dot_claude/`](../home/dot_claude), OpenCode's in
  [`home/dot_config/opencode/`](../home/dot_config/opencode) (instructions, settings, commands,
  skills, a plugin, and the Context7 key from 1Password). The two instruction files mirror their
  shared rules. Only the listed files are managed; the rest of `~/.claude` and
  `~/.config/opencode` is the apps' own state.
- **Storage** (macOS): the skill
  [`free-storage`](../home/dot_claude/skills/free-storage/SKILL.md) measures what fills the disk and
  checks projects before they are deleted; a daily launchd job stores the SSD's wear in
  `~/.local/state/free-storage/` for it.
- **Hammerspoon**: [`home/dot_hammerspoon/init.lua`](../home/dot_hammerspoon/init.lua) (macOS).
- **iTerm2**: the profile as a dynamic profile,
  [`home/private_Library/private_Application Support/iTerm2/DynamicProfiles/default.json`](<../home/private_Library/private_Application Support/iTerm2/DynamicProfiles/default.json>),
  made the default profile by a script. A running iTerm2 picks up an edit to the JSON. The profile
  is marked `Rewritable`, so a change in the settings window is written back to the JSON, in
  iTerm2's own key order and without the keys whose value equals the parent profile's. The parent,
  "Default", therefore has to keep its factory settings on every machine
  ([runbook](runbooks/macos.md)): a value customised there disappears from the repository.
- **Konsole** (Linux): the profile
  [`home/private_dot_local/private_share/konsole/Dotfiles.profile`](../home/private_dot_local/private_share/konsole/Dotfiles.profile)
  starts zsh as a login shell with the Nerd Font, and a script makes it Konsole's default. The
  login shell itself stays bash ([0015](adr/0015-steamos-without-root.md)).
- **Docker**: [`home/dot_docker/modify_private_config.json`](../home/dot_docker/modify_private_config.json) sets
  only the credential store; Docker and OrbStack keep writing the rest of the file.
- **Neovim**: [`home/dot_config/nvim/`](../home/dot_config/nvim), AstroNvim with lazy.nvim;
  `lazy-lock.json` is a symlink like the rest, so plugin updates land in the repository.
- **npm registries**: [`home/dot_npmrcs/`](../home/dot_npmrcs), profiles for `npmrc`, which
  switches `~/.npmrc` between them; chezmoi manages the work registry's profile, with its token
  from 1Password, and creates an empty `default` profile once, which `npmrc` itself only creates
  when the folder is missing.
- **Setup scripts**: [`home/.chezmoiscripts/`](../home/.chezmoiscripts), one folder for every
  operating system. Each script says in its header what it does and checks its operating system
  and profile; the number sets the order.
- **Repository automation**: [`.github/`](../.github): Dependabot for the workflows' actions,
  labels on pull requests, stale issues, code owners.
- Working rules for changing any of it: [AGENTS.md](../AGENTS.md).

## 6. Runtime view

**Setting up a machine**

1. The installer finds or installs chezmoi into `~/.local/bin`
   ([0005](adr/0005-bootstrap-from-repo-root.md)).
2. `chezmoi init` renders the profile from the host map; an unknown host is asked once in a
   terminal, or gets the ephemeral profile without one
   ([0003](adr/0003-one-repo-profile-by-hostname.md), [0006](adr/0006-ephemeral-profile.md)).
3. `chezmoi apply` links plain files into the repository, writes templates as copies and runs
   the scripts in the order of their number: `run_once_` and `run_onchange_` scripts when their
   content is new or changed, `run_after_` scripts on every apply, where they exit early once
   their work is done or their precondition (a login, a key, SSH access) is missing
   ([0004](adr/0004-symlinks-into-the-repo.md)).

**Changing a configuration**

A linked file is edited in place, by hand or by its app, and the change is in the repository's
working tree. A generated file is changed in its template under `home/`, followed by
`chezmoi apply`. Other machines receive it with `chezmoi update`.

## 7. Deployment view

The machines and their profiles are the host map in
[`home/.chezmoi.toml.tmpl`](../home/.chezmoi.toml.tmpl); adding one is described in
[AGENTS.md, "Adding a machine"](../AGENTS.md#adding-a-machine).

Machines not in the host map on 2026-12-06, to be added when they are set up: D3strukt0r's Windows
laptop and Linux gaming PC; Rubynnn's Windows laptop. The Raspberry Pis
(Pi-hole, Home Assistant, OctoPrint) are set up by hand and are outside this repository.

What a Mac needs beyond the installer: [docs/runbooks/macos.md](runbooks/macos.md); a Windows PC:
[docs/runbooks/windows.md](runbooks/windows.md); the Steam Deck and other Linux machines:
[docs/runbooks/linux.md](runbooks/linux.md).

## 8. Cross-cutting concepts

- **Profile data**: `person`, `work`, `gui`, `groups`, `ephemeral`, `steamdeck`, `wsl`,
  `symlinks`. Templates branch on these, never on a hostname
  ([0003](adr/0003-one-repo-profile-by-hostname.md)). Next to them, `homebrewPrefix`, derived from
  the operating system and the chip.
- **Links and generated files**: plain files are linked, machine-specific parts go into small
  generated files ([0004](adr/0004-symlinks-into-the-repo.md)).
- **Secrets and private details**: looked up in 1Password at apply time, guarded by the profile
  ([0012](adr/0012-private-details-from-1password.md), [0006](adr/0006-ephemeral-profile.md)).
- **Git identity**: chosen by where a repository is pushed: the personal identity by default, the
  work identity for remotes on git.iwf.io ([`home/dot_gitconfig`](../home/dot_gitconfig)).
- **Line endings**: LF everywhere except `.bat` and `.cmd` ([`.gitattributes`](../.gitattributes)).

## 9. Architecture decisions

[`docs/adr/`](adr/README.md).

## 10. Quality requirements

1. **Nothing edited gets lost.** An edit in the home folder, by hand or by an app, is in the
   repository ([0004](adr/0004-symlinks-into-the-repo.md)).
2. **One command per machine.** The same installer on every machine and in every cloud
   environment, unattended where needed ([0005](adr/0005-bootstrap-from-repo-root.md),
   [0006](adr/0006-ephemeral-profile.md)).
3. **A fast shell, readable first.** A new terminal tab reaches its first prompt within half a
   second on the work laptop ([0008](adr/0008-zsh-without-framework.md), "Confirmation"). Below
   that, a readable configuration and using what plugins already do win over saved
   milliseconds.
4. **Readable configuration.** Each tool set up the way its documentation shows; no hand-rolled
   optimisation ([AGENTS.md, "Conventions"](../AGENTS.md#conventions)).
5. **No secrets in git.** Secret values exist only in 1Password and on the machines.

## 11. Risks and technical debt

| Risk | Record |
|---|---|
| A generated file edited by hand is overwritten at the next apply | [0004](adr/0004-symlinks-into-the-repo.md) |
| On a Windows machine without Developer Mode, chezmoi links only from an elevated shell, and everything it starts (winget, mise) runs with administrator rights | [0014](adr/0014-symlinks-on-windows.md) |
| A Windows machine without Developer Mode gets copies when its first `chezmoi init` runs from a normal shell | [0014](adr/0014-symlinks-on-windows.md) |
| A personal fork far behind gives codespaces an old configuration | [0007](adr/0007-org-repo-personal-forks.md) |
| The Copilot cloud agent's firewall can block get.chezmoi.io | [0006](adr/0006-ephemeral-profile.md) |
| Hostnames of every machine are public | [0003](adr/0003-one-repo-profile-by-hostname.md) |
| Homebrew builds nothing new for Intel Macs since Homebrew 7 (September 2026) and is reported to stop working on them around September 2027 | [0013](adr/0013-homebrew-on-intel-macs.md) |
| Office network details (the work printer's internal address) and a client's remote-access URL are public | [0012](adr/0012-private-details-from-1password.md) |
| The Vagrant sudoers rules (Vagrant's documented ones) contain wildcards in `sh -c` and `sed` arguments: a process running as an admin user could use them to run commands as root without a password. Accepted on 2026-12-01, because Vagrant and vagrant-hostsupdater call exactly these commands | [`run_onchange_after_72-vagrant-sudoers.sh.tmpl`](../home/.chezmoiscripts/run_onchange_after_72-vagrant-sudoers.sh.tmpl) |

## 12. Glossary

| Term | Meaning |
|---|---|
| Source state | The files under `home/` that describe what a home folder should contain |
| Target | The home folder chezmoi writes into |
| Apply | chezmoi bringing the target in line with the source state |
| Profile | The data `home/.chezmoi.toml.tmpl` writes for a machine: `person`, `work`, `gui`, … |
| Host map | The table in the config template from hostname to profile |
| Ephemeral | A cloud environment or unknown machine without a terminal: no secrets, no packages, no prompts |
| Generated file | A target written from a template, a copy rather than a link |
| External | A file or archive chezmoi downloads into the target, such as antidote |
