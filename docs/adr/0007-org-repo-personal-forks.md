---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# GitHub's dotfiles setting only listing own repositories: organisation repository, personal forks

## Context and Problem Statement

The repository belongs to the `Team-MaRo` organisation, shared by both people. GitHub's
dotfiles setting for Codespaces and the Copilot cloud agent only offers repositories the user
owns personally, so the organisation's repository cannot be selected there.

Where does the repository live, and how do the cloud environments find it?

## Decision Drivers

- Shared ownership by both people.
- GitHub's cloud environments should install the dotfiles automatically.

## Considered Options

- The organisation repository as the source of truth, a personal fork per person for GitHub's
  setting
- The repository under one person's account
- The organisation repository only, without GitHub's cloud environments

## Decision Outcome

Chosen option: "organisation repository, personal forks", recommended by Claude on 2026-12-01
and accepted, because ownership stays shared and the forks need no maintenance: the installer
uses the checkout it runs from, and `chezmoi update` pulls from wherever that checkout points.

### Consequences

- Good, because both people own the source.
- Bad, because a fork that is far behind gives a codespace an old configuration until it is
  synced on GitHub.

## Pros and Cons of the Options

### Under one person's account

- Good, because GitHub's setting finds it without a fork.
- Bad, because the other person depends on that account.

### Organisation only

- Good, because nothing to fork.
- Bad, because codespaces start without the dotfiles.

## More Information

Becomes `accepted` once the forks exist and are selected in GitHub's settings.
