---
status: proposed
date: 2026-12-05
decision-makers: [D3strukt0r]
---

# Symlinks on Windows: Developer Mode, detected when chezmoi's config is written

## Context and Problem Statement

[0004](0004-symlinks-into-the-repo.md) links every plain file into the repository. Windows lets a
process create symlinks only with Developer Mode on or with administrator rights. Rubynnn's
Windows PC, the first Windows machine in the host map, had Developer Mode off on 2026-12-05. The
mise configuration is a chezmoi `symlink_` entry, which fails without that right even in copy
mode.

How does a Windows machine get symlinks, how does chezmoi know whether it can create them, and
what happens where it cannot?

## Decision Drivers

- Nothing edited gets lost ([0004](0004-symlinks-into-the-repo.md)).
- An apply must not fail on a machine that cannot create symlinks.
- Nothing runs with administrator rights that does not need them.
- No developer feature on Rubynnn's PC beyond what the dotfiles need (user's concern, 2026-12-05).

## Considered Options

- Developer Mode on, with Device Portal and Device Discovery left off
- An elevated shell for every chezmoi run, Developer Mode off
- Windows' `sudo` for every chezmoi run, Developer Mode off
- Copies on Windows, edits pulled back with `chezmoi re-add`

## Decision Outcome

Chosen option: "Developer Mode on, Device Portal and Device Discovery off", the user's choice on
2026-12-05. The user first chose an elevated shell, then changed to Developer Mode the same day,
after reading what it enables (researched by Claude from Microsoft's documentation): app packages
from outside the Store and symlinks without elevation; its SSH deploy server and remote
diagnostics only run with Device Discovery and Device Portal, which are separate switches.

- [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) asks PowerShell whether
  `AllowDevelopmentWithoutDevLicense` is 1 under `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock`
  or the current shell is elevated. If so it sets `mode = "symlink"`; the result is the profile
  flag `symlinks`, always true outside Windows. The elevated shell is the way to link on a
  Windows machine without Developer Mode.
- Without either, chezmoi writes copies and [`home/.chezmoiignore`](../../home/.chezmoiignore)
  skips the mise configuration link.
- A machine whose config already says `mode = "symlink"` never switches to copies: the template
  stops `chezmoi init` with an error when the shell cannot create symlinks (the user's
  requirement, 2026-12-05, so that edits do not quietly stop reaching the repository).

### Consequences

- Good, because chezmoi, winget and mise run from a normal terminal, without administrator rights.
- Good, because a Windows machine without Developer Mode can still link from an elevated shell,
  and a machine that links never falls back to copies unnoticed.
- Bad, because the first `chezmoi init` on a machine without Developer Mode, run from a normal
  shell, writes copies without a warning: the guard only knows a machine that already links.
- Bad, because Developer Mode also lets Windows install app packages from loose files and unknown
  sources, which Windows warns about when it is turned on.

### Confirmation

On Rubynnn's PC on 2026-12-05, after turning on Developer Mode: a non-elevated PowerShell created
a symlink, and no SSH deploy service (SSH Server Broker, SSH Server Proxy) was installed.

## Pros and Cons of the Options

### An elevated shell for every chezmoi run

- Good, because no developer setting.
- Bad, because everything chezmoi starts (winget installers, mise) runs with administrator rights,
  and one `chezmoi init` from a normal shell would have switched the machine to copies without
  the guard.

### Windows' `sudo` (researched 2026-12-05)

- Good, because one command elevated from a normal terminal, with a UAC prompt.
- Bad, because the whole chezmoi run is still elevated, and `sudo` is itself a setting Windows
  warns about.

### Copies with `chezmoi re-add`

- Good, because no right needed.
- Bad, because an edit made in the home folder is lost unless someone pulls it back by hand, which
  [0004](0004-symlinks-into-the-repo.md) rules out.

## More Information

- Developer Mode: https://learn.microsoft.com/windows/advanced-settings/developer-mode
- Symlinks without elevation in Developer Mode:
  https://blogs.windows.com/windowsdeveloper/2016/12/02/symlinks-windows-10/
