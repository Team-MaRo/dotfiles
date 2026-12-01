---
status: accepted
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Cloud environments without a terminal or password manager: an ephemeral profile

## Context and Problem Statement

GitHub Codespaces, the Copilot cloud agent, Dev Containers, DevPod and Coder clone a dotfiles
repository and run its install script. They run it without a terminal: a prompt hangs or fails.
1Password is not available there, and installing desktop apps makes no sense.

How does the same installer behave in such an environment?

## Decision Drivers

- No prompt may ever block an unattended install.
- No secret lookups where no password manager exists.
- The shell and git still feel familiar inside a codespace.

## Considered Options

- An `ephemeral` flag in the profile, set from the environment, that templates and scripts check
- A separate, minimal install script for cloud environments

## Decision Outcome

Chosen option: "an `ephemeral` flag", recommended by Claude on 2026-12-01 and accepted.

- [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) sets `ephemeral` when one of the
  environments' variables is present or `/.dockerenv` exists, and for an unknown host without a
  terminal. It asks nothing in that case.
- Templates and scripts check `.ephemeral`: shell and git config are applied, secrets, packages
  and GUI configuration are not.
- The one tool installed there is starship, with its own installer into `~/.local/bin`
  ([`home/.chezmoiscripts/linux/`](../../home/.chezmoiscripts/linux)), because the prompt is part
  of the shell config and there is no Homebrew. Runtimes come from the environment itself.

### Consequences

- Good, because one installer serves real machines and cloud environments.
- Good, because a template without a 1Password lookup in an ephemeral environment cannot fail
  for lack of `op`.
- Bad, because every secret lookup and every package script must remember the guard.

### Confirmation

A run of `install.sh` with `CODESPACES=true` and no terminal finished without a prompt on
2026-12-01.

## Pros and Cons of the Options

### A separate install script

- Good, because the minimal case is visible in one file.
- Bad, because the shell and git config would exist twice and drift.

## More Information

Environments that take a dotfiles repository, researched 2026-12-01:

- GitHub Codespaces and the Copilot cloud agent, one setting for both:
  https://docs.github.com/en/codespaces/setting-your-user-preferences/personalizing-github-codespaces-for-your-account
- Coder: https://coder.com/docs/user-guides/workspace-dotfiles
- DevPod: https://devpod.sh/docs/developing-in-workspaces/dotfiles-in-a-workspace
- Codex Cloud has no dotfiles setting; an environment's setup script can run the installer:
  https://developers.openai.com/codex/cloud/environments
- Ona (formerly Gitpod) closed its cloud on 2026-10-31: https://ona.com/stories/ona-core-shutdown
