---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Installing apps on a new machine: package lists in the repository, applied by chezmoi

## Context and Problem Statement

The dotbot setup this repository had until December 2026 kept a `Brewfile` per Mac, winget
exports and hand-written `winget install` lists per Windows machine, and a flatpak list for the
Steam Deck. Some were run by an installer, many by hand from README steps; one Windows list was a
copy of another person's.

Should the installer also install apps, and from where?

## Decision Drivers

- A new machine set up by one command.
- Lists that say what a machine has, kept in one place per kind of machine.
- Nothing installed in cloud environments ([0006](0006-ephemeral-profile.md)).

## Considered Options

- Configuration and packages: lists in chezmoi's data, applied by scripts that run when a list
  changes; manual steps documented
- Configuration and the command-line tools the dotfiles need only
- Configuration only

## Decision Outcome

Chosen option: "configuration and packages", recommended by Claude on 2026-12-01 and accepted.

- Lists live in `home/.chezmoidata/`, grouped so that profiles select them.
- One script per package manager (Homebrew, winget, flatpak) installs them and runs again only
  when its list changes.
- Steps no package manager can do (system settings, drivers, hardware) are written down in
  `docs/`.

### Consequences

- Good, because a new machine needs the installer and the documented manual steps only.
- Bad, because an app installed by hand is missing from the list until someone adds it.

## Pros and Cons of the Options

### Command-line tools only

- Good, because the installer stays fast and harmless.
- Bad, because desktop apps are installed by hand on every machine.

### Configuration only

- Good, because the simplest.
- Bad, because the shell config refers to tools nobody installed.
