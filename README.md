# dotfiles

Dotfiles for Team MaRo's machines, managed with [chezmoi](https://www.chezmoi.io/). One repo covers macOS, Windows, Linux (including SteamOS) and throwaway cloud environments. Each machine picks its settings by hostname.

[![License](https://img.shields.io/github/license/Team-MaRo/dotfiles)](LICENSE.txt)
[![Contributor Covenant](https://img.shields.io/badge/Contributor%20Covenant-2.0-4baaaa)][code-of-conduct]

## Install

### Before you start

Install the 1Password app and sign in, then turn on its CLI integration (Settings → Developer → "Integrate with 1Password CLI") and SSH agent (Settings → Developer → "Use the SSH agent"). The installer reads private details such as SSH hosts from 1Password ([ADR 0012](docs/adr/0012-private-details-from-1password.md)); without the `op` command it skips them, and a later `chezmoi apply` adds them.

### Run the installer

Until the `chezmoi` branch is merged into `master`, add `-b chezmoi` to the `git clone` commands below: `master` still has the previous setup. The commands without git only work after the merge.

macOS / Linux:

```sh
git clone https://github.com/Team-MaRo/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

Windows (PowerShell or `cmd`):

```powershell
git clone https://github.com/Team-MaRo/dotfiles.git $HOME\.dotfiles
~\.dotfiles\install.bat
```

Without git, run the installer straight from GitHub:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/Team-MaRo/dotfiles/HEAD/install.sh)"
```

```powershell
irm https://raw.githubusercontent.com/Team-MaRo/dotfiles/HEAD/install.ps1 | iex
```

The installer puts chezmoi into `~/.local/bin` if it isn't installed yet, then applies this checkout. A machine that isn't in the host map ([AGENTS.md, "Adding a machine"](AGENTS.md#adding-a-machine)) gets a few questions in an interactive terminal, and the minimal cloud profile otherwise.

On a Mac, the steps before and after the installer that stay manual (disk format, a second `chezmoi apply`, settings and apps without a command line) are in [docs/runbooks/macos.md](docs/runbooks/macos.md); on Windows (Developer Mode, a second `chezmoi apply`, apps without a winget package) in [docs/runbooks/windows.md](docs/runbooks/windows.md); on Linux and the Steam Deck (signing in to the 1Password CLI, the SSH passphrase, EmuDeck) in [docs/runbooks/linux.md](docs/runbooks/linux.md).

### What to expect

- **The first `chezmoi apply` on a Mac takes a while**: Homebrew installs every listed app, and mise compiles PHP from source, which alone takes several minutes. Later applies only install what changed.
- **The first new shell clones the zsh plugins** (antidote fetches them from GitHub) and takes a few seconds; so does the first shell after a restart, while macOS loads the files from disk.
- **Every new terminal tab after that opens in a fraction of a second.** The measured times, before and after this setup, and the ways to make it faster that were not taken are in [ADR 0008](docs/adr/0008-zsh-without-framework.md); the goal is in [docs/architecture.md, chapter 10](docs/architecture.md#10-quality-requirements).

## Day to day

Most files in `$HOME` are symlinks into this repo (on Windows with Developer Mode, see [docs/runbooks/windows.md](docs/runbooks/windows.md)): edit them in place and commit. The few generated files (from templates, such as `~/.config/git/profile` or `~/.ssh/config.d/hosts`) are copies; change their source in `home/` or the 1Password item they read, then run `chezmoi apply`. `chezmoi diff` and `chezmoi apply` ask 1Password on every run, so the app has to be unlocked.

```sh
chezmoi diff      # what would change
chezmoi apply     # write it
chezmoi update    # git pull + apply
chezmoi edit <file> # edit the source of a managed file
```

Packages are listed in [`home/.chezmoidata/packages.yaml`](home/.chezmoidata/packages.yaml): add one to its group there and run `chezmoi apply`. On macOS and Linux, Homebrew's own commands compare the list with the machine (on Linux including the Flatpak apps):

```sh
brew bundle check --verbose   # listed but not installed
brew bundle cleanup           # installed but not listed (dry run)
```

In Claude Code, the `sync-packages` skill does the comparison and asks which group each new package belongs to ("I installed obs, update the package list").

Runtime versions are in `~/.config/mise/config.toml`, a symlink to your own list in `home/dot_config/mise/`; `mise use -g node@24` changes it in place.

## Cloud environments

GitHub Codespaces, the Copilot cloud agent, Dev Containers, DevPod and Coder run `install.sh` on their own and get a reduced profile: shell and git config, no secrets, no apps ([ADR 0006](docs/adr/0006-ephemeral-profile.md)).

GitHub's dotfiles setting only lists repositories you own: fork this repository to `<your-user>/dotfiles` and select the fork there ([ADR 0007](docs/adr/0007-org-repo-personal-forks.md)).

## Documentation

- [docs/architecture.md](docs/architecture.md): how the repository works, in arc42's chapters.
- [docs/adr/](docs/adr/README.md): the decisions and why they were made.
- [docs/runbooks/](docs/runbooks/): manual steps per operating system ([macOS](docs/runbooks/macos.md), [Windows](docs/runbooks/windows.md), [Linux](docs/runbooks/linux.md)).

## Contributing

Please read [CONTRIBUTING.md][contributing] for details on our code of conduct and the process for submitting pull requests.

This project uses [Conventional Commits](https://www.conventionalcommits.org/).

## Authors

### Special thanks for all the people who had helped this project so far

- **Manuele** - [D3strukt0r](https://github.com/D3strukt0r)

See also the full list of [contributors][gh-contributors] who participated in this project.

### I would like to join this list. How can I help the project?

We're currently looking for contributions for the following:

- [ ] Bug fixes
- [ ] etc...

For more information, please refer to our [CONTRIBUTING.md][contributing] guide.

## License

This project is licensed under the MIT License - see the [LICENSE.txt](LICENSE.txt) file for details.

## Acknowledgments

This project contains no third-party code. The tools it sets up, such as [chezmoi](https://www.chezmoi.io/), [antidote](https://antidote.sh/), [starship](https://starship.rs/) and [mise](https://mise.jdx.dev/), are downloaded during installation.

[gh-contributors]: https://github.com/Team-MaRo/dotfiles/contributors
[contributing]: https://github.com/Team-MaRo/.github/blob/master/CONTRIBUTING.md
[code-of-conduct]: https://github.com/Team-MaRo/.github/blob/master/CODE_OF_CONDUCT.md
