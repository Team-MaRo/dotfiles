---
status: proposed
date: 2026-12-05
decision-makers: [D3strukt0r]
---

# Symlinks on Windows without Developer Mode: detected when chezmoi's config is written, chezmoi run from an elevated shell

## Context and Problem Statement

[0004](0004-symlinks-into-the-repo.md) links every plain file into the repository. Windows lets a
process create symlinks only with Developer Mode on or with administrator rights. Rubynnn's
Windows PC, the first Windows machine in the host map, had Developer Mode off on 2026-12-05. The
mise configuration is a chezmoi `symlink_` entry, which fails without that right even in copy
mode.

How does chezmoi know whether it can link on a Windows machine, and what happens where it cannot?

## Decision Drivers

- Nothing edited gets lost ([0004](0004-symlinks-into-the-repo.md)).
- An apply must not fail on a machine that cannot create symlinks.
- No per-machine setting to remember: the check is done by the config template.

## Considered Options

- Detect Developer Mode or an elevated shell when chezmoi's config is written, and run chezmoi
  from an elevated shell on machines without Developer Mode
- Turn on Developer Mode on every Windows machine
- Copies on Windows, edits pulled back with `chezmoi re-add`

## Decision Outcome

Chosen option: "detect Developer Mode or an elevated shell", the user's choice on 2026-12-05 for
Rubynnn's PC: chezmoi runs from an elevated shell there instead of turning on Developer Mode.

- [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) asks PowerShell whether
  `AllowDevelopmentWithoutDevLicense` is 1 under `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock`
  or the current shell is elevated. If so it sets `mode = "symlink"`; the result is the profile
  flag `symlinks`, always true outside Windows.
- Without it, chezmoi writes copies and [`home/.chezmoiignore`](../../home/.chezmoiignore) skips
  the mise configuration link.

### Consequences

- Good, because a Windows machine links like a Mac as soon as it can, and an apply never fails
  for lack of the right.
- Bad, because `mode` is fixed when `chezmoi init` writes the config: a later `chezmoi init` (after
  a change to the config template) from a normal shell on a machine without Developer Mode
  switches it to copies, and the next apply replaces the links with copies.
- Bad, because everything chezmoi writes and installs from an elevated shell (winget packages,
  mise runtimes) runs with administrator rights.

## Pros and Cons of the Options

### Developer Mode on every Windows machine

- Good, because chezmoi runs from any shell, and nothing runs elevated that does not need to.
- Bad, because not chosen for Rubynnn's PC on 2026-12-05; a reason was not recorded.

### Copies with `chezmoi re-add`

- Good, because no right needed.
- Bad, because an edit made in the home folder is lost unless someone pulls it back by hand, which
  [0004](0004-symlinks-into-the-repo.md) rules out.

## More Information

- Symlinks and Developer Mode:
  https://learn.microsoft.com/windows/apps/get-started/enable-your-device-for-development
