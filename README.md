# dotfiles

Dotfiles for Team MaRo's machines, managed with [chezmoi](https://www.chezmoi.io/). One repo covers macOS, Windows, Linux (including SteamOS) and throwaway cloud environments. Each machine picks its settings by hostname.

## Install

### Before you start

Install the 1Password app and sign in, then turn on its CLI integration (Settings → Developer → "Integrate with 1Password CLI") and SSH agent (Settings → Developer → "Use the SSH agent"). The installer reads private details such as SSH hosts from 1Password ([ADR 0012](docs/adr/0012-private-details-from-1password.md)); without the `op` command it skips them, and a later `chezmoi apply` adds them.

### Run the installer

macOS / Linux:

```sh
git clone https://github.com/Team-MaRo/dotfiles.git ~/Projects/dotfiles
~/Projects/dotfiles/install.sh
```

Windows (PowerShell or `cmd`):

```powershell
git clone https://github.com/Team-MaRo/dotfiles.git $HOME\Projects\dotfiles
~\Projects\dotfiles\install.bat
```

Without git, run the installer straight from GitHub:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/Team-MaRo/dotfiles/HEAD/install.sh)"
```

```powershell
irm https://raw.githubusercontent.com/Team-MaRo/dotfiles/HEAD/install.ps1 | iex
```

The installer puts chezmoi into `~/.local/bin` if it isn't installed yet, then applies this checkout. A machine that isn't in the host map ([AGENTS.md, "Adding a machine"](AGENTS.md#adding-a-machine)) gets a few questions in an interactive terminal, and the minimal cloud profile otherwise.

On a Mac, the steps before and after the installer that stay manual (disk format, a second `chezmoi apply`, settings and apps without a command line) are in [docs/runbooks/macos.md](docs/runbooks/macos.md).

### What to expect

- **The first `chezmoi apply` on a Mac takes a while**: Homebrew installs every listed app, and mise compiles PHP from source, which alone takes several minutes. Later applies only install what changed.
- **The first new shell clones the zsh plugins** (antidote fetches them from GitHub) and takes a few seconds; so does the first shell after a restart, while macOS loads the files from disk.
- **Every new terminal tab after that opens in a fraction of a second.** The measured times, before and after this setup, and the ways to make it faster that were not taken are in [ADR 0008](docs/adr/0008-zsh-without-framework.md); the goal is in [docs/architecture.md, chapter 10](docs/architecture.md#10-quality-requirements).

## Day to day

On macOS and Linux most files in `$HOME` are symlinks into this repo: edit them in place and commit. The few generated files (from templates, such as `~/.config/git/profile` or `~/.ssh/config.d/hosts`) are copies; change their source in `home/` or the 1Password item they read, then run `chezmoi apply`. `chezmoi diff` and `chezmoi apply` ask 1Password on every run, so the app has to be unlocked.

```sh
chezmoi diff      # what would change
chezmoi apply     # write it
chezmoi update    # git pull + apply
chezmoi edit <file> # edit the source of a managed file
```

Packages are listed in [`home/.chezmoidata/packages.yaml`](home/.chezmoidata/packages.yaml): add one to its group there and run `chezmoi apply`. On macOS, Homebrew's own commands compare the list with the machine:

```sh
brew bundle check --verbose   # listed but not installed
brew bundle cleanup           # installed but not listed (dry run)
```

In Claude Code, the `sync-packages` skill does the comparison and asks which group each new package belongs to ("I installed obs, update the package list").

Runtime versions are in `~/.config/mise/config.toml` (a symlink into this repo); `mise use -g node@24` changes it in place.

## Cloud environments

GitHub Codespaces, the Copilot cloud agent, Dev Containers, DevPod and Coder run `install.sh` on their own and get a reduced profile: shell and git config, no secrets, no apps ([ADR 0006](docs/adr/0006-ephemeral-profile.md)).

GitHub's dotfiles setting only lists repositories you own: fork this repository to `<your-user>/dotfiles` and select the fork there ([ADR 0007](docs/adr/0007-org-repo-personal-forks.md)).

## Documentation

- [docs/architecture.md](docs/architecture.md): how the repository works, in arc42's chapters.
- [docs/adr/](docs/adr/README.md): the decisions and why they were made.
- [docs/runbooks/](docs/runbooks/macos.md): manual steps per operating system.
