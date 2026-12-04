---
status: accepted
date: 2026-12-04
decision-makers: [D3strukt0r]
---

# Homebrew without Intel builds: casks from Homebrew, runtimes and tools from their vendors

## Context and Problem Statement

Rubynnn's MacBook Pro (2019) is the first Intel Mac on this setup. Since Homebrew 7 (September
2026) Intel Macs are a Tier 3 platform: no new prebuilt formulae, so a formula without an existing
Intel build is compiled from source. On 2026-12-03 a plain `brew upgrade` on that Mac wanted to
compile 41 formulae, because `node` needs `llvm` and `rust` to build: hours. Homebrew's installer
refuses to run on Intel. Reports say Homebrew stops working on Intel Macs around September 2027.

Checked on 2026-12-04: `mas` and `antidote` still have Intel builds; `starship`, `mise`, `uv`,
`node`, `go` and `python` do not. Casks are the vendors' own downloads and are not affected. The
vendors of mise, starship, uv, pnpm, Node, Go and the Python builds mise uses
(python-build-standalone) publish Intel Mac builds.

How do Intel Macs get Homebrew, apps, command-line tools and runtimes without builds that take
hours?

## Decision Drivers

- No formula build that pulls in `llvm`, `rust`, `node`, `go`, `cmake` or `python`.
- Keep Homebrew (user requirement, 2026-12-04).
- No prebuilt packages from third parties, only from Homebrew or the tools' own vendors (user
  requirement, 2026-12-04).
- The same repository, package lists and scripts as on Apple Silicon.

## Considered Options

- Homebrew for casks, runtimes and tools from their vendors' builds, Homebrew installed by hand
- Homebrew as on Apple Silicon, accepting the builds
- MacPorts
- Prebuilt Intel formulae from a third-party source

## Decision Outcome

Chosen option: "Homebrew for casks, runtimes and tools from their vendors' builds", the user's
choice on 2026-12-04. Claude recommended the details (the `notOnIntel` list, `--only` for the
upgrade job, a mise list per person) on 2026-12-04; the user accepted them.

- Runtimes come from mise ([0010](0010-mise-for-runtimes.md)), which downloads the vendors'
  builds. Each person's list sets what that person needs. Rubynnn's list forbids compiling Python
  (`python.compile = false`).
- On Intel Macs, mise and starship come from their own installers into `~/.local/bin`
  ([script 10](../../home/.chezmoiscripts/run_after_10-install-starship.sh.tmpl),
  [script 29](../../home/.chezmoiscripts/run_after_29-install-mise.sh.tmpl)). They are
  in `packages.darwin.notOnIntel` in
  [`packages.yaml`](../../home/.chezmoidata/packages.yaml), which the
  [Brewfile](../../home/dot_config/homebrew/Brewfile.tmpl) leaves out there. uv comes from mise
  for both people.
- The daily upgrade job upgrades only the Brewfile's casks on Intel (`brew autoupdate --only`,
  [script 25](../../home/.chezmoiscripts/run_onchange_after_25-brew-autoupdate.sh.tmpl)).
  Formulae are never upgraded there automatically.
- Homebrew is installed by hand on Intel
  ([script 10](../../home/.chezmoiscripts/run_once_before_10-install-homebrew.sh.tmpl)), with
  steps tested on an Intel MacBook on 2026-12-03.
- Templates read Homebrew's prefix from `homebrewPrefix` in the profile instead of writing
  `/opt/homebrew`.

### Consequences

- Good, because an Intel Mac is set up by the same installer, without builds that take hours.
- Good, because apps keep upgrading every day, as on Apple Silicon.
- Bad, because formulae on Intel stay at the version installed; a newly listed formula, and any
  outdated dependency of it, is compiled.
- Bad, because small formulae and their dependencies still compile at installation, for a few
  minutes (`git`, `pinentry-mac` with `gettext`, `libgpg-error`, `pcre2`). Only the long builds
  (`llvm`, `rust`, `node`, `go`, `cmake`, `python`) are kept off Intel, by taking the runtimes
  from mise.
- Bad, because starship has no self-update: upgrading it on Intel means running its installer
  again. mise upgrades itself with `mise self-update`.
- Bad, because this ends with Homebrew's Intel support. To be revisited when Homebrew stops
  working on Intel Macs or the last Intel Mac is replaced.

## Pros and Cons of the Options

### Homebrew as on Apple Silicon

- Good, because nothing differs between the chips.
- Bad, because every upgrade compiles for hours.

### MacPorts

- Good, because it supports Intel Macs.
- Bad, because a second package manager with its own lists; not planned (user, 2026-12-04).

### Prebuilt formulae from a third party

- Good, because no builds and Homebrew's commands stay the same.
- Bad, because binaries from someone other than Homebrew or the vendor (user, 2026-12-04).

## More Information

- The manual steps on an Intel Mac: [docs/runbooks/macos.md](../runbooks/macos.md#intel-macs).
- Homebrew's support tiers: https://docs.brew.sh/Support-Tiers
- brew-autoupdate's options: https://github.com/DomT4/homebrew-autoupdate
