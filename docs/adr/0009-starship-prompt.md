---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# A prompt for zsh, bash and PowerShell: starship instead of powerlevel10k and oh-my-posh

## Context and Problem Statement

zsh used powerlevel10k, PowerShell oh-my-posh: two prompts with two configurations. On
2026-12-01 powerlevel10k's README stated that the project has very limited support, no new
features are in the works and most bugs will go unfixed.

Which prompt should every shell use?

## Decision Drivers

- One configuration for zsh, bash and PowerShell.
- Maintained.
- Fast enough not to undo [0008](0008-zsh-without-framework.md).

## Considered Options

- starship
- powerlevel10k for zsh, oh-my-posh for PowerShell, as before
- oh-my-posh everywhere

## Decision Outcome

Chosen option: "starship", recommended by Claude on 2026-12-01 and accepted.

### Consequences

- Good, because one `starship.toml` serves every shell on every operating system.
- Bad, because there is no equivalent of powerlevel10k's instant prompt; the first prompt waits
  for starship.

## Pros and Cons of the Options

### powerlevel10k and oh-my-posh

- Good, because powerlevel10k's instant prompt is the fastest perceived start.
- Bad, because powerlevel10k is no longer developed, and two prompts need two configurations.

### oh-my-posh everywhere (researched 2026-12-01 for this record)

- Good, because maintained and cross-shell, already used on Windows.
- Bad, because not weighed when the decision was made; a reason against it was not recorded.

## More Information

- starship: https://starship.rs/
- powerlevel10k's support statement: https://github.com/romkatv/powerlevel10k
