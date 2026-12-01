---
status: accepted
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# One command per machine: installers in the repository root, chezmoi source in `home/`

## Context and Problem Statement

The dotbot setup this repository had until December 2026 had to be installed from inside the
right host folder. Cloud environments that take a dotfiles repository look for an install script in its root and, when
none exists, symlink every dotfile in the root into the home folder.

Where does the installer live, and where the files chezmoi manages?

## Decision Drivers

- One command per operating system, the same on every machine (user requirement, 2026-12-01).
- Found by the cloud environments' own lookup (researched 2026-12-01, see
  [0006](0006-ephemeral-profile.md)).
- Works without chezmoi installed, and on Windows from PowerShell or `cmd`.

## Considered Options

- `install.sh`, `install.ps1` and `install.bat` in the root; chezmoi's source in `home/` through
  `.chezmoiroot`
- chezmoi's one-liner (`sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply <repo>`) only, source
  in the root

## Decision Outcome

Chosen option: "installers in the root, source in `home/`", the user's requirement on 2026-12-01,
with the layout recommended by Claude after researching chezmoi's documentation.

- [`install.sh`](../../install.sh) and [`install.ps1`](../../install.ps1) put chezmoi into
  `~/.local/bin` if it is missing and run `chezmoi init --apply` with the checkout they sit in as
  source. Run through `curl | sh` or `irm | iex`, they have no checkout and let chezmoi clone the
  repository.
- [`install.bat`](../../install.bat) runs `install.ps1` with `pwsh`, or Windows PowerShell where
  `pwsh` is missing, bypassing the execution policy.
- [`.chezmoiroot`](../../.chezmoiroot) points chezmoi at `home/`; the root holds no dotfile, so
  the cloud environments' symlink fallback has nothing to link.
- `chezmoi init --source` does not keep the source path, so the config template writes
  `sourceDir` itself (found on 2026-12-01: a later `chezmoi apply` looked in
  `~/.local/share/chezmoi`).

### Consequences

- Good, because every machine and every cloud environment runs the same script.
- Good, because the root stays readable: installers, docs, `home/`.
- Bad, because `install.sh` must keep its executable bit; Codespaces and Coder refuse to run it
  otherwise.

### Confirmation

A run of `install.sh` without a terminal in the `mcr.microsoft.com/devcontainers/base:ubuntu`
image installed chezmoi, applied the ephemeral profile and exited 0 on 2026-12-01.

## Pros and Cons of the Options

### chezmoi's one-liner only

- Good, because no script to maintain.
- Bad, because cloud environments look for a script in the root, not a one-liner.
- Bad, because with the source in the root, the root fills with `dot_` files and chezmoi special
  files.

## More Information

- `.chezmoiroot`: https://www.chezmoi.io/reference/special-files/chezmoiroot/
- chezmoi's author uses the same layout: https://github.com/twpayne/dotfiles
