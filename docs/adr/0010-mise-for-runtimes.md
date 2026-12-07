---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Node, PHP and Python versions: mise instead of nvm, phpenv and pyenv

## Context and Problem Statement

Node came from nvm, PHP from phpenv (8.2.30, compiled) and Homebrew (`php`, `php@8.1`) at the
same time, Python earlier from pyenv, Ruby from rbenv on one machine. nvm alone cost about 1.6 s
of every shell start (measured 2026-12-01), phpenv about 0.15 s. None of them runs natively on
Windows.

How should language runtimes be installed and switched?

## Decision Drivers

- No start-up cost per shell beyond a few milliseconds.
- One tool on macOS, Linux (including SteamOS, without root) and Windows.
- Projects' existing version files (`.nvmrc`, `.node-version`) keep working.
- Runtimes reachable from GUI apps and IDEs, not only from a terminal.

## Considered Options

- mise for node, PHP, Python and pnpm
- mise for node, PHP and Python from Homebrew
- nvm and phpenv, loaded lazily on first use

## Decision Outcome

Chosen option: "mise for node, PHP, Python and pnpm", the user's choice on 2026-12-01, for one
tool and one configuration for every runtime.

- Each person has a list of global versions in
  [`home/dot_config/mise/`](../../home/dot_config/mise) (`d3strukt0r.toml`, `rubynnn.toml`, changed
  on 2026-12-04 from one shared file, because PHP compiles from source and the people use
  different runtimes). `~/.config/mise/config.toml` is a chezmoi `symlink_` entry pointing at the
  person's list. It is a symlink into the repository, and `mise use -g` writes through it (tested
  2026-12-01), so a change made with mise lands in the repository.
- mise compiles PHP from source through its `vfox-php` plugin, which also installs Composer. Its
  build dependencies are in the Homebrew list ([0011](0011-packages-declared-in-repo.md)). The
  plugin's `COMPOSER_HOME` inside each PHP version is unset, so global packages stay in
  Composer's default home across PHP upgrades.
- pnpm comes from mise directly: Node 25 no longer ships corepack.
- The Steam Deck gets no PHP and no Rust (user's choices, 2026-12-06 and 2026-12-07): SteamOS
  has no C compiler, so PHP would have to be built with libraries from Homebrew for one machine
  that is not used for PHP work, and Rust cannot link without one. A generated file in mise's
  `conf.d` ([template](../../home/dot_config/mise/conf.d/host.toml.tmpl)) disables both there,
  so the person's list stays the same on every machine; the composer packages are installed only
  where mise has Composer.
- Interactive shells run `mise activate zsh` (`.zshrc`); login shells, which GUI apps and IDEs
  read their environment from, put mise's shims on the PATH (`mise activate zsh --shims` in
  `.zprofile`). mise documents this pairing.
- A script runs `mise install` whenever the configuration changes, and then installs the global
  composer and pnpm packages from the package lists.
- On Windows (added 2026-12-05 for Rubynnn's PC), mise comes from winget, a PowerShell script runs
  `mise install`, and the PowerShell profile runs `mise activate pwsh`. Its configuration link
  needs symlinks ([0014](0014-symlinks-on-windows.md)); where chezmoi cannot create them, the link
  and the script are skipped.

### Consequences

- Good, because one tool and one configuration for every runtime and operating system.
- Good, because it installs into the home folder, which SteamOS keeps across updates.
- Bad, because every new PHP version compiles for several minutes and needs its build libraries.
- Bad, because the existing nvm and phpenv installations, Homebrew's `php@8.1` and the manually
  installed `/usr/local/bin/composer` have to be removed by hand once mise works.

## Pros and Cons of the Options

### Homebrew for PHP

- Good, because PHP comes precompiled, and `php` and `php@8.1` were already installed.
- Bad, because runtimes would come from two tools with two ways of picking a version.

### nvm and phpenv, loaded lazily

- Good, because familiar.
- Bad, because the first use in every shell still pays the cost, and Windows needs other tools.

## More Information

- mise: https://mise.jdx.dev/
- mise's shims and `activate`: https://mise.jdx.dev/dev-tools/shims.html
- vfox-php and its build requirements: https://github.com/jdx/vfox-php
