---
status: accepted
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Managing dotfiles across macOS, Windows, Linux and cloud environments: chezmoi instead of dotbot

## Context and Problem Statement

Until December 2026 this repository used dotbot with one folder per host (`macOS/<host>/`,
`Windows/<host>/`, `Linux/<host>/`). Each host carried its own copy of `.gitconfig`, `.zshrc` and SSH config; the
copies drifted. dotbot only links files, so anything that differed between machines meant
another copy. On Windows it needed a patched third-party plugin, and several hosts were set up by
hand from README steps because no installer covered them. A codespace bootstrap existed only as
a stub.

Which tool should manage the dotfiles for macOS, Windows 11, Linux including SteamOS, and
throwaway cloud environments?

## Decision Drivers

- One source for what is shared, with machine differences expressed inside it, not as copies.
- Native Windows support, without a patched plugin.
- Runs without root (SteamOS's read-only system, cloud containers).
- Can run install scripts and fetch external files (shell plugins), not only link files.
- Secrets from 1Password at apply time, never in git.

## Considered Options

- chezmoi
- dotbot, restructured with shared files (the previous tool)
- GNU Stow (researched 2026-12-01 for this record)
- yadm (researched 2026-12-01 for this record)
- Nix with home-manager (researched 2026-12-01 for this record)

## Decision Outcome

Chosen option: "chezmoi", the user's choice on 2026-12-01, because it covers every driver in one
static binary: Go templates with machine data, scripts that run once or on change, externals,
1Password functions, and Windows, macOS and Linux support from the same project.

### Consequences

- Good, because a file that differs between machines is one template, not one copy per host.
- Good, because the same binary and source work on every target, installed into `~/.local/bin`.
- Bad, because templated files are rendered copies, not links; handled by
  [0004](0004-symlinks-into-the-repo.md).
- Bad, because chezmoi's source naming (`dot_`, `private_`, `run_onchange_`) has to be learnt.

### Confirmation

[`home/.chezmoiversion`](../../home/.chezmoiversion) makes an older chezmoi refuse to run.

## Pros and Cons of the Options

### dotbot, restructured

- Good, because familiar.
- Bad, because it only links; every machine difference stays a copy or needs a plugin.
- Bad, because Windows needed a patched fork of a third-party plugin.

### GNU Stow (researched 2026-12-01 for this record)

- Good, because minimal.
- Bad, because symlinks only, no templating, no scripts, no Windows support.

### yadm (researched 2026-12-01 for this record)

- Good, because it is plain git with alternates per host and templates.
- Bad, because it is a shell script that needs bash; Windows only through WSL or Git Bash.

### Nix with home-manager (researched 2026-12-01 for this record)

- Good, because fully declarative, packages and config together.
- Bad, because no native Windows, and `/nix` needs root - on SteamOS it does not survive system
  updates without workarounds.
- Bad, because a language and ecosystem far larger than the problem.

## More Information

- chezmoi: https://www.chezmoi.io/
- Comparison by chezmoi's author: https://www.chezmoi.io/comparison-table/
