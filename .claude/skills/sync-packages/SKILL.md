---
name: sync-packages
description: Keep this dotfiles repo's package lists (home/.chezmoidata/packages.yaml, the person's mise list, the global composer and pnpm lists) in sync with what is actually installed on the machine. Use it whenever the user says they installed or removed an app, CLI tool, cask, App Store app, runtime or global package, asks to update, sync, clean up or check the package list or Brewfile, wonders what is installed but not listed (or listed but missing), or asks why `brew bundle check` / `brew bundle cleanup` reports something, even if they don't name the file.
---

# Sync the package lists with the machine

The package lists hold intent: what someone wants installed on purpose, grouped by who and which
kind of machine needs it. Package managers resolve dependencies themselves, so a dependency on the
list is noise that hides the real choices. That is the whole point of these lists, so protect it.
The decisions behind this are in `docs/adr/0011-packages-declared-in-repo.md` and
`docs/adr/0010-mise-for-runtimes.md`; read `AGENTS.md` for the repo's conventions before editing.

## Where things live

- `home/.chezmoidata/packages.yaml`: `packages.<os>.<group>` with `taps`, `brews`, `casks`, `mas`
  (name: App Store id) on macOS, `brews`, `casks` and `flatpaks` (app id, or a map with `id`,
  `remote` and `url` for apps outside Flathub) on Linux, `winget` (package ids), `msstore`
  (name: store id), `steam` (name: Steam app id), `pinned` (package ids `winget upgrade` skips)
  and `github` (name: repository and MSI file of its latest release) on Windows, and the global
  lists `packages.composer` and `packages.pnpm`.
- Groups: `common` (every machine of that OS), one per person (`d3strukt0r`, `rubynnn`), `work`, and
  host groups such as `gaming`. A machine gets `common` + its person + `work` when its profile
  says so + the groups in its host map entry. Read the profile with `chezmoi data` (`.person`,
  `.work`, `.groups`); only those groups describe this machine, so a package that sits in another
  group (for example Rubynnn's) is not "missing" here. A package only some of a person's machines
  need goes into a host group, not the person's group.
- `~/.config/homebrew/Brewfile` is generated from the YAML; `HOMEBREW_BUNDLE_FILE` points at it.
  Never edit it, it is overwritten on the next `chezmoi apply`.
- `~/.config/mise/config.toml` is a symlink to the person's list, `home/dot_config/mise/<person>.toml`;
  `mise use -g <tool>@<version>` edits it in place.
- `packages.darwin.notOnIntel` names formulae an Intel Mac gets from their own installers instead
  of Homebrew; they are not missing there.

## Workflow

### 1. Gather what is installed and what is listed

On macOS run these; all of them only read:

```sh
chezmoi data | jq '{person: .person, work: .work}'
brew tap
brew leaves --installed-on-request        # formulae installed on purpose that nothing depends on
brew list --formula --installed-on-request  # also those installed on purpose that something needs
brew list --cask
mas list
brew bundle check --verbose --no-upgrade   # listed but not installed
brew bundle cleanup                        # installed but not listed (dry run; dependencies excluded)
```

`brew bundle cleanup` without `--force` changes nothing. Never add `--force`: uninstalling is the
user's decision, hand them the command instead.

For runtimes and global packages:

```sh
mise ls --global                       # what the config asks for and what is installed
composer global show --direct --name-only
pnpm list --global --depth=0
```

### 2. Sort the differences

- **Installed but not listed.** Candidates for the list. Before proposing a formula, check whether
  it is only there because something else needs it: `brew uses --installed <formula>`. If a listed
  package uses it, it is a dependency and stays off the list. A formula from
  `--installed-on-request` that something also depends on was once installed by hand; ask whether
  it is still wanted for itself (gnupg, curl and bash usually are, libraries usually are not).
- **Listed but not installed.** Either the user wants it installed (`chezmoi apply` will do it), or
  it should leave the list.
- **Libraries on purpose.** A library belongs on the list only when something needs it explicitly,
  like PHP's build dependencies for mise. It then carries a comment saying what for.

### 3. Ask, don't guess

Show one table per direction with the package, its kind (tap, formula, cask, App Store) and a
proposed group and category, then let the user decide each line: which group, keep or drop. The
grouping is a judgement only the user can make (a personal app installed on the work laptop still
belongs to `d3strukt0r`, not `work`).

### 4. Edit the YAML

- Put a package under the category comment it fits in (`# Containers, Kubernetes, infrastructure`
  and so on), keeping the list alphabetical inside the category. Add a category only when none
  fits.
- Use tap-qualified names for formulae from taps (`hashicorp/tap/packer`) and add the tap to the
  group's `taps` list.
- App Store apps go under `mas` as `Name: id`, with the id from `mas list`.
- Never add lock files, version pins or dependencies.

Show the user the `git diff` of `packages.yaml` before going on.

### 5. Apply only after confirmation

When the user confirms, run `chezmoi apply`. It regenerates the Brewfile and runs
`brew bundle --no-upgrade`, so only what is missing gets installed; upgrades run separately through
`brew autoupdate`. For removals, give the user the exact uninstall commands
(`brew uninstall <formula>`, `brew uninstall --cask <cask>`) and let them run them.

For runtimes, change versions with `mise use -g <tool>@<version>` (it writes through the symlink)
and let `chezmoi apply` run `mise install`. Global composer and pnpm packages are added to their
lists in `packages.yaml`; the apply installs them.

### 6. Hand over

Summarise what changed in the lists and what was installed or left for the user to uninstall. Do
not commit; present a Conventional Commits message such as
`chore: add obs and remove postman from the package list`.

## Other operating systems

On Windows, `~/.config/winget/packages.json` is generated from the YAML (never edit it). Compare
with read-only commands: `winget export -o <file in a temp folder>` lists what winget can
reinstall, by source, and `winget list` everything, including apps winget does not know. Leave out
runtimes and libraries that apps pull in (Visual C++ redistributables, .NET runtimes,
WindowsAppRuntime, UI.Xaml, DirectX, VCLibs) and runtimes that come from mise. Uninstalling is
`winget uninstall --id <id> --exact`, a command for the user. The same ask-then-edit flow applies.

On Linux the Brewfile also lists the Flatpak apps, so the macOS commands above work without
`mas`; `brew bundle dump --flatpak --file=-` prints the installed Flatpaks as Brewfile lines,
with their remotes, without writing a file.
`flatpak list --app --columns=application,installation,origin` shows each app's installation:
emulators installed by EmuDeck (user installation) stay off the list, EmuDeck updates them.
Uninstalling is `flatpak uninstall --delete-data <app id>`, a command for the user. Never propose
removing `gcc`, or `glibc` where it is installed, on the Steam Deck (group `steamdeck`): its
Homebrew programs load `libgcc_s` and Homebrew's loader from them, but no formula declares it, so
`brew uses --installed` shows nothing (removing gcc broke starship and mise on the Steam Deck on
2026-12-07). Never propose adding `glibc` where it is missing: Homebrew refuses it where the
system's glibc is newer.
