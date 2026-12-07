# Architecture decision records

One record per decision that is significant beyond one file. Each says what was decided, what
else was weighed, and why - so the reason survives the conversation it came from, and nobody has
to rediscover why the obvious alternative was not taken.

A decision gets a record when it meets at least one of these:

- it changes how other parts of the repository are built or behave;
- it is costly or slow to reverse (every machine to migrate, every file to move);
- it sets a principle or convention that other decisions follow.

What is not a record goes next to the file it concerns: a comment beside a non-obvious setting,
or a line in [AGENTS.md, "Conventions"](../../AGENTS.md#conventions) for a working rule.

## Rules

- **One file per decision**, `NNNN-<slug>.md`, numbered in order. A number is never reused.
- **Status** in the front matter:
  - `proposed` - decided or planned, not built. It becomes `accepted` once built, or is updated
    while still `proposed` if building changes the design.
  - `accepted` - decided and in effect.
  - `rejected`, `deprecated` - kept for the reasoning.
  - `superseded by [NNNN](NNNN-<slug>.md)` - a reversed decision gets a new record; the old one
    stays, with this status, and is not rewritten.
- **`decision-makers`** is always filled with git usernames, also when it is one person.
- **Reasons are the decision-makers' own.** Alternatives found later are marked as researched
  then, and a recommendation that was accepted names who made it - a reader must be able to tell
  a reason from hindsight. A field nobody recorded says "not recorded".
- **No value that can change.** A version, a path list, a package list lives in the file that
  applies it, and the record links that file. What cannot change may stay: the date of a
  decision, a measurement with its date, a quote.
- **No relative time.** "Today", "now", "for now", "yet", "soon" mean nothing a year later. A
  state is dated ("on 2026-12-01"), a temporary choice names its end condition.
- **Nothing private**: this repository is public. Secrets, addresses and account identifiers
  stay out of the records.

## Template

[MADR 4](https://adr.github.io/madr/)'s full template without `consulted` and `informed`.
"Confirmation" only where something enforces the decision (a check, a test, the installer
refusing to run).

```markdown
---
status: proposed
date: YYYY-MM-DD
decision-makers: [D3strukt0r]
---

# Short title of the solved problem and the solution

## Context and Problem Statement

## Decision Drivers

## Considered Options

## Decision Outcome

Chosen option: "...", because ...

### Consequences

- Good, because ...
- Bad, because ...

### Confirmation

## Pros and Cons of the Options

### Option

- Good, because ...
- Bad, because ...

## More Information
```

## Index

`proposed` records are marked; every other record is `accepted`.

**Principles and conventions**

- [0001](0001-documentation-arc42-and-madr.md) Where documentation goes: arc42 overview and MADR records
- [0002](0002-chezmoi.md) Managing dotfiles across macOS, Windows, Linux and cloud environments: chezmoi instead of dotbot
- [0003](0003-one-repo-profile-by-hostname.md) Machines of two people in one repository: one source, a profile chosen by hostname
- [0004](0004-symlinks-into-the-repo.md) Edits in the home folder getting lost: symlinks into the repository, templates only for generated parts

- [0012](0012-private-details-from-1password.md) Private details in a public repository: rendered from 1Password at apply time (proposed)

**Bootstrap and environments**

- [0005](0005-bootstrap-from-repo-root.md) One command per machine: installers in the repository root, chezmoi source in `home/`
- [0006](0006-ephemeral-profile.md) Cloud environments without a terminal or password manager: an ephemeral profile
- [0007](0007-org-repo-personal-forks.md) GitHub's dotfiles setting only listing own repositories: organisation repository, personal forks (proposed)
- [0013](0013-homebrew-on-intel-macs.md) Homebrew without Intel builds: casks from Homebrew, runtimes and tools from their vendors
- [0014](0014-symlinks-on-windows.md) Symlinks on Windows: Developer Mode, detected when chezmoi's config is written (proposed)
- [0015](0015-steamos-without-root.md) A Linux desktop without root that resets with updates: SteamOS's zsh, Homebrew and Flatpak, OpenSSH's agent (proposed)

**Shell and tools** (all proposed)

- [0008](0008-zsh-without-framework.md) A shell start of 3.4 seconds: zsh without a framework, plugins listed for antidote
- [0009](0009-starship-prompt.md) A prompt for zsh, bash and PowerShell: starship instead of powerlevel10k and oh-my-posh
- [0010](0010-mise-for-runtimes.md) Node, PHP and Python versions: mise instead of nvm, phpenv and pyenv
- [0011](0011-packages-declared-in-repo.md) Installing apps on a new machine: package lists in the repository, applied by chezmoi
