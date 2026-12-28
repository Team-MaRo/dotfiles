---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Installing apps on a new machine: package lists in the repository, applied by chezmoi

## Context and Problem Statement

The dotbot setup this repository had until December 2026 kept a `Brewfile` per Mac, winget
exports and hand-written `winget install` lists per Windows machine, and a flatpak list for the
Steam Deck. Some were run by an installer, many by hand from README steps; one Windows list was a
copy of another person's. The Brewfiles came from `brew bundle dump`, which writes every
installed formula, dependencies included, and their lock files were committed too. On
2026-12-01 the work laptop's Brewfile had drifted: about 30 installed apps were missing from it,
and it listed tools no longer installed.

Should the installer also install apps, from which lists, and how do they stay accurate?

## Decision Drivers

- A new machine set up by one command.
- Only what is wanted on purpose is listed; dependencies are the package manager's job (user
  requirement, 2026-12-01).
- Lists grouped the way the machines differ (shared, per person, work), which no export command
  produces.
- Drift between the list and a machine visible with a native command.
- Nothing installed in cloud environments ([0006](0006-ephemeral-profile.md)).

## Considered Options

- One YAML data file with every group, rendered by chezmoi into each package manager's own input
- A native file per group (Brewfiles, winget exports, flatpak lists), run by a script
- Configuration and the command-line tools the dotfiles need only
- Configuration only

## Decision Outcome

Chosen option: "one YAML data file", the user's choice on 2026-12-01, because exports cannot be
split into the wanted groups anyway, and one file covers every operating system.

- [`home/.chezmoidata/packages.yaml`](../../home/.chezmoidata/packages.yaml) holds the lists per
  operating system and group. A machine gets `common`, its person's group, on work machines
  `work`, on the Steam Deck `steamdeck`, and the groups its entry in the host map names
  (`groups`, e.g. a gaming PC's games), added on 2026-12-05 for apps that only some of a person's
  machines need. A host group missing for the machine's operating system stops the apply (a typo
  is never an empty group); `common`, the person's group, `work` and `steamdeck` may be missing.
- The lists started from what was installed on request on 2026-12-01 (`brew leaves
  --installed-on-request`, the installed casks and App Store apps), not from an export. Libraries
  appear only where something needs them on purpose, marked as such (PHP's build dependencies,
  [0010](0010-mise-for-runtimes.md)).
- On macOS chezmoi renders the groups into `~/.config/homebrew/Brewfile`
  ([template](../../home/dot_config/homebrew/Brewfile.tmpl)), and a script runs `brew bundle`
  whenever its content changes, installing only what is missing (`--no-upgrade`). No lock file is
  written.
- Upgrades run on a schedule, not when the list happens to change: `brew autoupdate` (tap
  `domt4/autoupdate`) upgrades Homebrew's packages once a day and at login through launchd
  (user's choice, 2026-12-01). Apps that update themselves are left to their own updater. Runtimes
  from mise are upgraded by hand with `mise upgrade`, because a new PHP version compiles for
  minutes ([0010](0010-mise-for-runtimes.md)). `HOMEBREW_BUNDLE_FILE` points at it, so
  `brew bundle check --verbose` shows what is listed but missing, and `brew bundle cleanup` what
  is installed but not listed (dependencies of listed packages excluded).
- On Windows, winget only (user's choice, 2026-12-05): chezmoi renders the groups into
  `~/.config/winget/packages.json`
  ([template](../../home/dot_config/winget/packages.json.tmpl)) in `winget export`'s format, and a
  script runs `winget import --no-upgrade` whenever its content changes. Microsoft Store apps are
  listed by their store id (`msstore`), Steam games by their app id (`steam`, added 2026-12-28):
  a script opens Steam's install window for the missing ones. Upgrades are `winget upgrade` or
  the apps' own updaters; there is no schedule as on macOS. A script pins the apps that
  `winget upgrade --all` has to leave alone (`pinned`, added 2026-12-28). An app that is not in
  winget is installed from its latest GitHub release (`github`, added 2026-12-28).
- On Linux (added 2026-12-06 for the Steam Deck), Homebrew for command-line tools and fonts,
  Flatpak for apps, both in the same Brewfile: `brew bundle` installs `flatpak` entries on Linux,
  system-wide, from Flathub unless an entry names its remote. The script runs only where Homebrew
  is already installed; there is no root to install it on SteamOS. Upgrades are `brew upgrade` and
  `flatpak update` by hand; `brew autoupdate` uses launchd and stays on macOS. Emulators on the
  Steam Deck are left to EmuDeck, which installs and updates them itself (user's choice,
  2026-12-06).
- Steps no package manager can do (system settings, drivers, hardware) are written down in
  `docs/`.

### Consequences

- Good, because a new machine needs the installer and the documented manual steps only.
- Good, because the lists show intent, not a dump of the machine.
- Bad, because an app installed by hand is missing from the list until someone adds it;
  `brew bundle cleanup` shows it.

## Pros and Cons of the Options

### A native file per group

- Good, because `brew bundle add` and similar commands work on the files directly.
- Bad, because winget's and flatpak's formats differ, so the groups exist three times.

### Command-line tools only

- Good, because the installer stays fast and harmless.
- Bad, because desktop apps are installed by hand on every machine.

### Configuration only

- Good, because the simplest.
- Bad, because the shell config refers to tools nobody installed.

## More Information

- chezmoi's pattern for declarative packages:
  https://www.chezmoi.io/user-guide/advanced/install-packages-declaratively/
- `brew bundle`: https://docs.brew.sh/Brew-Bundle-and-Brewfile
