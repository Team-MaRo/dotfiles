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
completion (about 0.15 s each).

Around 40 oh-my-zsh plugins were loaded. Reading their code on 2026-12-01 showed that several
did nothing (nvm and keychain plugins, an ssh-agent that ssh ignored in favour of 1Password,
history-substring-search with no keys bound), that antigen discarded every completion a plugin
registered with `compdef`, and that oh-my-zsh's `ls -G` alias hid the group column of GNU `ls`.
The user types commands in full and uses no aliases; the shell history of 2026-12-01 showed only
`pj` from the plugins in regular use.

How should zsh be configured so that it starts fast, and the plugins in use are easy to see and
change?

## Decision Drivers

- New terminal tabs that open without a noticeable wait.
- The plugins in use listed in one place, in the order they load (user requirement, 2026-12-01).
- What a plugin already does is not rewritten by hand (user requirement, 2026-12-01).
- A readable configuration over optimisation tricks that save milliseconds (user requirement,
  2026-12-01).
- No aliases: plugins are kept for behaviour, completion and functions (user requirement,
  2026-12-01).

## Considered Options

- No framework, plugins listed for antidote, with oh-my-zsh's library through `use-omz`
- No framework, plugins listed for antidote, without oh-my-zsh's library: base settings written
  by hand in `.zshrc`
- No framework, plugins fetched by chezmoi as externals and sourced by a loop in `.zshrc`
- No framework, plugins declared in a chezmoi data file that generates the download and the load
  order
- oh-my-zsh as before, loaded through a faster manager

## Decision Outcome

Chosen option: "antidote with oh-my-zsh's library through `use-omz`", the user's choice on
2026-12-01. Two versions were built first: plugins as chezmoi externals (the list ended up split
between the externals file and `.zshrc`), then antidote without oh-my-zsh's library (its base
settings were rewritten by hand).

- [`home/dot_zsh_plugins.txt`](../../home/dot_zsh_plugins.txt) lists every plugin in load order,
  each with what it is there for. It is the place to look before writing a function, key binding
  or completion in `.zshrc`.
- `getantidote/use-omz` provides what oh-my-zsh plugins expect from the framework (cache
  directory, helpers, `compdef` deferred until `compinit`), and runs `compinit` once `fpath` is
  complete. oh-my-zsh's library (`path:lib`) brings the base settings the old setup had: Up/Down
  prefix history search, key bindings, terminal titles, history and completion options.
- Plugins whose only content is aliases are not loaded. Plugins that bring completion or
  functions are, and their aliases come along.
- `.zshrc` runs `antidote load`, which rebuilds its static bundle only when the list changed.
  antidote is an external in
  [`home/.chezmoiexternal.toml.tmpl`](../../home/.chezmoiexternal.toml.tmpl).
- `.zshrc` holds only what no plugin provides: the PATH, history size, own functions, `ls` with
  colours for GNU `ls`, and the tools' documented setup lines (`eval "$(starship init zsh)"`,
  `eval "$(mise activate zsh)"`).
- The `iwf` CLI's completion, about 150 ms to generate, is written by chezmoi into the generated
  `host.zsh` at apply time.
- The startup files stay in `$HOME` (no `ZDOTDIR`): `~/.zshrc` is a symlink into the repository
  ([0004](0004-symlinks-into-the-repo.md)), so lines an installer appends to it show up in
  `git status` instead of going to a file zsh no longer reads.

### Consequences

- Good, because the plugin list reads like the `antigen bundle` lines it replaces, and says what
  each plugin is for.
- Good, because plugin completions work: `pj`, `npm`, `git-flow` and others completed for the
  first time in the test on 2026-12-01.
- Good, because a new tab took 0.30 to 0.39 s up to the first drawn prompt instead of 3.7 to 4.0 s
  (scratch home folder on the work laptop, 2026-12-01, of which about 0.02 s is the measuring
  pseudo-terminal).
- Bad, because the minimal version without oh-my-zsh's library measured 0.17 s; the library and
  `use-omz` cost the difference, accepted by the user for not rewriting what plugins do. Ways to
  win time back are listed under "Optimisations not taken".
- Bad, because plugins do not update themselves: `antidote update` has to be run.
- Bad, because the `iwf` completion only follows an update of the CLI after `chezmoi apply`.

### Confirmation

Start-up time is measured up to the first drawn prompt after each change to the shell
configuration, `echo exit | script -q /dev/null zsh -i` under `time`, with `zprof` for the
breakdown; the goal is in [architecture.md, chapter 10](../architecture.md#10-quality-requirements).

## Pros and Cons of the Options

### antidote without oh-my-zsh's library

- Good, because it measured 0.17 s.
- Bad, because the library's key bindings, options and completion styles are rewritten by hand.

### Plugins as chezmoi externals, sourced by a loop

- Good, because no tool besides chezmoi, and plugins refresh with every `chezmoi apply`.
- Bad, because the list lives in two files: what to download in the externals file, what to load
  and in which order in `.zshrc`.

### Plugins in a chezmoi data file

- Good, because one list, no extra tool.
- Bad, because the generated load file is a copy: the list is edited in the data file and needs a
  `chezmoi apply`, unlike a symlinked list.

### oh-my-zsh as before

- Good, because nothing changes.
- Bad, because it is what took 3.4 s, with plugins that did nothing.

## More Information

### Optimisations not taken

Known ways to make a new tab faster, kept here so they are not rediscovered or built without
being asked for. Savings were measured on the work laptop on 2026-12-01 unless marked as an
estimate; a new idea is added to this list first.

| Optimisation | Saving | Why not taken |
|---|---|---|
| Set `ANTIDOTE_HOME` and `export ZSH=$ANTIDOTE_HOME/github.com/ohmyzsh/ohmyzsh`, so `use-omz` skips its `$(antidote path ohmyzsh/ohmyzsh)` subshell | about 50 ms | Declined by the user on 2026-12-01 |
| Load only the oh-my-zsh library files in use (`path:lib/key-bindings.zsh` and so on, a pattern `use-omz` documents) instead of `path:lib` | about 12 ms: the unused files `vcs_info`, `cli`, `async_prompt`, `git`, `diagnostics`, `spectrum`, `bzr`, `nvm`, `correction`, `prompt_info_functions` measured that together | A longer list for little gain |
| Drop oh-my-zsh's library and `use-omz`, write the base settings in `.zshrc` | 0.17 s instead of 0.30 to 0.39 s per tab | Rewrites what the library does |
| `kind:defer` for zsh-autosuggestions and zsh-syntax-highlighting in the plugin list (antidote loads them through zsh-defer after the first prompt) | estimate: up to 20 ms (loading them measured about 7 to 12 ms each) | Not tried; deferred plugins can miss the first keystrokes |
| `mise activate --shims` (or shims on the PATH) instead of `mise activate zsh` | about 16 ms per start and per prompt (mise's hook) | To be decided with mise's setup in the packages phase |
| Set `LS_COLORS` before the library loads, so `theme-and-appearance.zsh` does not run `dircolors -b` on every start | estimate: a few ms of that file's 13 ms | Not tried |
| `zstyle ':antidote:static' zcompile yes`, compiling the bundle | not measured | Not tried |
| Cache the output of every `tool init` command and regenerate it when the tool's binary changes | measured 0.13 to 0.17 s against 0.17 s in the version without the library | Removed for readability on 2026-12-01 |
| Starship: disable `git_status`, the largest per-prompt cost inside a repository (about 24 ms) | about 24 ms per prompt in a repository | The git status is wanted in the prompt |

### Links

- antidote: https://antidote.sh
- use-omz: https://github.com/getantidote/use-omz
- zsh-bench, measurements of plugin managers and configurations: https://github.com/romkatv/zsh-bench
