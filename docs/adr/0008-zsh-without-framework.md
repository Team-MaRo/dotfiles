---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# A shell start of 3.4 seconds: zsh without a framework, plugins fetched by chezmoi

## Context and Problem Statement

On the work laptop a new zsh took about 3.4 seconds to start (measured 2026-12-01 with
`time zsh -i -c exit` and `zprof`). The largest parts: `compinit` ran twice, once by oh-my-zsh
through antigen and once at the end of `.zshrc`, with a full security audit (about 2.3 s); nvm
loading and switching to the stable Node (about 1.6 s); a `composer global config bin-dir`
subprocess (0.42 s); `phpenv init` and the `iwf` CLI's completion (about 0.15 s each). Around 40
oh-my-zsh bundles were loaded; the shell history of 2026-12-01 showed only `pj` from them in
regular use.

How should zsh be configured so that it starts fast and stays fast?

## Decision Drivers

- A prompt that appears without a noticeable wait.
- Every second of start-up visible and attributable: no hidden work in a framework.
- Few moving parts across machines.

## Considered Options

- No framework: a handful of plugins fetched by chezmoi as externals and sourced directly
- A lean plugin manager (antidote with static bundling)
- oh-my-zsh, trimmed and loaded through a faster manager

## Decision Outcome

Chosen option: "no framework", recommended by Claude on 2026-12-01 and accepted.

- Plugins (autosuggestions, syntax highlighting, history substring search, extra completions) are
  externals in `home/.chezmoiexternal.toml.tmpl`, refreshed periodically by chezmoi.
- `compinit` runs once, with the audit skipped unless the dump is older than a day.
- Output of `tool init` commands is generated at apply time, not on every start.
- Values that never change per machine are written as constants instead of asking a subprocess.
- `pj` becomes a small own function.

### Consequences

- Good, because every line run at start-up is in this repository.
- Bad, because convenience aliases from oh-my-zsh plugins are gone; the ones still wanted are
  written by hand.

### Confirmation

Start-up time is measured with `zsh -i -c exit` and `zprof` after each change to the shell
configuration; the goal is in [architecture.md, chapter 10](../architecture.md#10-quality-requirements).

## Pros and Cons of the Options

### antidote with static bundling (researched 2026-12-01 for this record)

- Good, because plugins are listed in one file and compiled into one script.
- Bad, because one more tool for what four `source` lines do.

### oh-my-zsh, trimmed

- Good, because familiar aliases stay.
- Bad, because the framework's own initialisation and its `compinit` remain.

## More Information

- zsh-bench, measurements of plugin managers and configurations: https://github.com/romkatv/zsh-bench
