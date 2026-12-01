# AGENTS.md

Guidance for coding agents working in this repository.

## What this is

Dotfiles for two people's machines on macOS, Windows, Linux/SteamOS and in cloud environments,
managed with chezmoi. The overview is [docs/architecture.md](docs/architecture.md); decisions and
their reasons are in [docs/adr/](docs/adr/README.md). Read both before changing structure.

There is no build or test suite. A change is validated with `chezmoi diff` and `chezmoi apply` on
a machine it concerns, and with a run of `install.sh` in a container for anything the ephemeral
profile touches:

```sh
docker run --rm -v "$PWD":/dotfiles:ro -e CODESPACES=true mcr.microsoft.com/devcontainers/base:ubuntu \
  su vscode -c '/dotfiles/install.sh </dev/null'
```

## Conventions

- **The repository root holds no dotfile.** chezmoi's source is `home/`; every chezmoi special
  file (`.chezmoi.toml.tmpl`, `.chezmoiignore`, `.chezmoidata/`, `.chezmoiexternal.*`,
  `.chezmoiscripts/`, `.chezmoitemplates/`, `.chezmoiversion`) lives there
  ([0005](docs/adr/0005-bootstrap-from-repo-root.md)).
- **Files that people or apps edit stay plain** (no `.tmpl`, `private_`, `executable_`), so they
  are symlinks into the repository. A machine-specific part goes into a small generated file the
  plain file sources or includes ([0004](docs/adr/0004-symlinks-into-the-repo.md)).
- **Templates branch on the profile** (`.person`, `.work`, `.gui`, `.ephemeral`, `.steamdeck`,
  `.wsl`, `.chezmoi.os`), never on a hostname
  ([0003](docs/adr/0003-one-repo-profile-by-hostname.md)).
- **Secret lookups and package scripts are guarded with `not .ephemeral`**
  ([0006](docs/adr/0006-ephemeral-profile.md)); a 1Password lookup also with `lookPath "op"` and
  the account name ([0012](docs/adr/0012-private-details-from-1password.md)).
- **Packages** go into [`home/.chezmoidata/packages.yaml`](home/.chezmoidata/packages.yaml): only
  what is wanted on purpose, never dependencies (a library only when something needs it on
  purpose, with a comment saying what), no lock files
  ([0011](docs/adr/0011-packages-declared-in-repo.md)). The
  [`sync-packages`](.claude/skills/sync-packages/SKILL.md) skill compares the lists with a machine
  and updates them.
- **A script for one operating system renders empty on the others**
  (`{{ if eq .chezmoi.os "darwin" }}…{{ end }}`); chezmoi skips empty scripts.
- **Readable over clever.** Use a tool's documented setup (`eval "$(starship init zsh)"`,
  `antidote load`) instead of hand-rolled caching or other optimisation tricks, even when they
  would save milliseconds (user rule, 2026-12-01). An optimisation idea goes into the list
  "Optimisations not taken" in [ADR 0008](docs/adr/0008-zsh-without-framework.md), with its
  saving, instead of being built unasked.
- **A plugin before own code.** Before writing a zsh function, key binding or completion, check
  [`home/dot_zsh_plugins.txt`](home/dot_zsh_plugins.txt), which says what each plugin is there
  for, and oh-my-zsh's plugins. A new plugin gets a line there saying what it is for. Plugins
  whose only content is aliases are not added (user rule, 2026-12-01).
- **Deleting or renaming a managed file**: add its old target path to `home/.chezmoiremove`.
  chezmoi does not remove targets whose source is gone; in symlink mode they stay as broken
  links.
- **`.chezmoiignore` matches target paths** (`.zshrc`), not source names (`dot_zshrc`).
- **`install.sh` keeps its executable bit**; cloud environments refuse to run it otherwise.
- **Documentation** follows [0001](docs/adr/0001-documentation-arc42-and-madr.md): a decision
  that meets the test in [docs/adr/README.md](docs/adr/README.md) gets a record; a value lives
  only in the file that applies it.
- Commits follow Conventional Commits.

## Adding a machine

1. Read its hostname there: `scutil --get LocalHostName` on macOS, `hostname` elsewhere.
2. Add it lower-cased to the host map in
   [`home/.chezmoi.toml.tmpl`](home/.chezmoi.toml.tmpl) with its profile, and remove it from the
   pending list in [architecture.md, chapter 7](docs/architecture.md#7-deployment-view).
3. Run the installer on the machine.
