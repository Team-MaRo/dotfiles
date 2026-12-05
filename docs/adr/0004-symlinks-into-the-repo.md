---
status: accepted
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Edits in the home folder getting lost: symlinks into the repository, templates only for generated parts

## Context and Problem Statement

With dotbot every managed file in the home folder was a symlink into the repository: editing
`~/.zshrc` by hand, or an app rewriting its own settings file (Claude Code's `settings.json`),
changed the file in the repository, ready to commit. chezmoi writes plain copies by default. An
edit to a copy stays on the machine and is overwritten, or stopped as a conflict, at the next
`chezmoi apply`.

How do edits made in the home folder reach the repository?

## Decision Drivers

- Nothing edited in the home folder may get lost (user requirement, 2026-12-01).
- Apps that write their own settings must keep working.
- Machine differences still need templates.

## Considered Options

- chezmoi's symlink mode, with every edited file kept plain and machine differences moved into
  small generated files
- chezmoi's default copies, edits pulled back with `chezmoi re-add`
- Copies, edited only through `chezmoi edit`

## Decision Outcome

Chosen option: "symlink mode with plain edited files", the user's requirement on 2026-12-01.

- [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) sets `mode = "symlink"` outside
  Windows. chezmoi then links every plain source file into the repository; templates, `private_`
  and `executable_` files are still written as copies (tested with chezmoi 2.74.2 on
  2026-12-01).
- A file that people or apps edit stays plain. Its machine-specific part goes into a small
  generated file it sources or includes, e.g. `~/.zshrc` sources `~/.config/zsh/host.zsh`,
  `~/.gitconfig` includes `~/.config/git/profile`.
- Windows uses copies where it cannot create symlinks, because creating them there needs
  Developer Mode or administrator rights; how that is detected is in
  [0014](0014-symlinks-on-windows.md).

### Consequences

- Good, because hand edits and app edits are in the repository at once, as with dotbot.
- Good, because `git diff` in the repository shows what an app changed.
- Bad, because the generated files are copies: an edit there is lost. They hold nothing but the
  machine-specific part, and their source is a template in `home/`.
- Bad, because a file that has to be `private_` (mode 600, e.g. `~/.ssh/config`) cannot be
  linked.

## Pros and Cons of the Options

### Copies with `chezmoi re-add`

- Good, because chezmoi's default; templates and plain files behave the same.
- Bad, because every edit needs a manual step to reach the repository, and a forgotten one is
  overwritten.

### Copies, edited only through `chezmoi edit`

- Good, because the source is always the truth.
- Bad, because apps that write their own settings cannot follow that rule.

## More Information

- chezmoi's symlink mode: https://www.chezmoi.io/reference/configuration-file/variables/
  (`mode`)
