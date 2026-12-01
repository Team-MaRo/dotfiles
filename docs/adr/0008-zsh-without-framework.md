---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# A shell start of 3.4 seconds: zsh without a framework, plugins listed for antidote

## Context and Problem Statement

On the work laptop a new zsh took about 3.4 seconds to start (measured 2026-12-01 with
`time zsh -i -c exit` and `zprof`; 3.7 to 4.0 s up to the first drawn prompt). The largest
parts: `compinit` ran twice, once by oh-my-zsh through antigen and once at the end of `.zshrc`,
with a full security audit (about 2.3 s); nvm loading and switching to the stable Node (about
1.6 s); a `composer global config bin-dir` subprocess (0.42 s); `phpenv init` and the `iwf` CLI's
completion (about 0.15 s each). Around 40 oh-my-zsh bundles were loaded; the shell history of
2026-12-01 showed only `pj` from them in regular use.

How should zsh be configured so that it starts fast, stays fast, and the plugins in use are easy
to see and change?

## Decision Drivers

- A prompt that appears without a noticeable wait.
- Every part of start-up visible and attributable: no hidden work in a framework.
- The plugins in use listed in one place, in the order they load (user requirement, 2026-12-01).
- Reuse maintained plugins over own copies of their code.
- A readable configuration over optimisation tricks that save milliseconds (user requirement,
  2026-12-01).

## Considered Options

- No framework, plugins listed for antidote and loaded from its static bundle
- No framework, plugins fetched by chezmoi as externals and sourced by a loop in `.zshrc`
- No framework, plugins declared in a chezmoi data file that generates the download and the load
  order
- oh-my-zsh, trimmed and loaded through a faster manager

## Decision Outcome

Chosen option: "plugins listed for antidote", the user's choice on 2026-12-01 after the chezmoi
externals version was built first and its plugin list turned out to be split between the
externals file and a loop in `.zshrc`.

- [`home/dot_zsh_plugins.txt`](../../home/dot_zsh_plugins.txt) lists the plugins in load order.
  oh-my-zsh plugins that stand alone (`pj`, `sudo`) are loaded from the oh-my-zsh repository
  without the framework.
- `.zshrc` runs `antidote load`, which rebuilds its static bundle only when the list changed and
  otherwise just sources it. antidote is an external in
  [`home/.chezmoiexternal.toml.tmpl`](../../home/.chezmoiexternal.toml.tmpl).
- `compinit` runs once, through the `ez-compinit` plugin: after `fpath` is complete, with
  `compdef` calls queued until then, and with the full audit at most once a day.
- Tools are set up with their documented lines (`eval "$(starship init zsh)"`,
  `eval "$(brew shellenv)"`). The one exception is the `iwf` CLI's completion, about 150 ms to
  generate: chezmoi writes it into the generated `host.zsh` at apply time.
- PATH entries for tools that may be missing are checked with zsh globs; the composer bin
  directory is a known path instead of asking `composer global config` (0.42 s).
- Helpers nobody else provides are autoloaded functions in
  [`home/dot_config/zsh/functions/`](../../home/dot_config/zsh/functions), one file each.
- The startup files stay in `$HOME` (no `ZDOTDIR`): `~/.zshrc` is a symlink into the repository
  ([0004](0004-symlinks-into-the-repo.md)), so lines an installer appends to it show up in
  `git status` instead of going to a file zsh no longer reads.

### Consequences

- Good, because the plugin list reads like the `antigen bundle` lines it replaces.
- Good, because measured on 2026-12-01 in a scratch home folder on the work laptop, plugins
  cloned: 0.17 s up to the first drawn prompt, of which about 0.02 s is the measuring
  pseudo-terminal. A version with hand-rolled caching of every init command measured 0.13 to
  0.17 s and was dropped for readability.
- Bad, because the `iwf` completion only follows an update of the CLI after `chezmoi apply`.
- Bad, because plugins do not update themselves: `antidote update` has to be run.
- Bad, because a newly installed tool's completion appears only once the daily `compinit` audit
  runs, or after deleting `~/.cache/zsh/zcompdump`.
- Bad, because convenience aliases from oh-my-zsh's larger plugins (`git`, `kubectl`, …) are
  gone; a plugin that needs the framework's library cannot be loaded on its own.

### Confirmation

Start-up time is measured up to the first drawn prompt after each change to the shell
configuration, `echo exit | script -q /dev/null zsh -i` under `time`, with `zprof` for the
breakdown; the goal is in [architecture.md, chapter 10](../architecture.md#10-quality-requirements).

## Pros and Cons of the Options

### Plugins as chezmoi externals, sourced by a loop

- Good, because no tool besides chezmoi, and plugins refresh with every `chezmoi apply`.
- Bad, because the list lives in two files: what to download in the externals file, what to load
  and in which order in `.zshrc`.

### Plugins in a chezmoi data file

- Good, because one list, no extra tool.
- Bad, because the generated load file is a copy: the list is edited in the data file and needs a
  `chezmoi apply`, unlike a symlinked list.

### oh-my-zsh, trimmed

- Good, because familiar aliases stay.
- Bad, because the framework's own initialisation and its `compinit` remain.

## More Information

- antidote: https://antidote.sh
- ez-compinit: https://github.com/mattmc3/ez-compinit
- zsh-bench, measurements of plugin managers and configurations: https://github.com/romkatv/zsh-bench
