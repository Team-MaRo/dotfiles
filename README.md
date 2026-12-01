# dotfiles

Dotfiles for Team MaRo's machines, managed with [chezmoi](https://www.chezmoi.io/). One repo covers macOS, Windows, Linux (including SteamOS) and throwaway cloud environments. Each machine picks its settings by hostname.

## Install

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

## Day to day

On macOS and Linux most files in `$HOME` are symlinks into this repo: edit them in place and commit. The few generated files (templates, private files like `~/.ssh/config`) are copies; change their source in `home/` and run `chezmoi apply`.

```sh
chezmoi diff      # what would change
chezmoi apply     # write it
chezmoi update    # git pull + apply
chezmoi edit <file> # edit the source of a managed file
```

## Cloud environments

GitHub Codespaces, the Copilot cloud agent, Dev Containers, DevPod and Coder run `install.sh` on their own and get a reduced profile: shell and git config, no secrets, no apps ([ADR 0006](docs/adr/0006-ephemeral-profile.md)).

GitHub's dotfiles setting only lists repositories you own: fork this repository to `<your-user>/dotfiles` and select the fork there ([ADR 0007](docs/adr/0007-org-repo-personal-forks.md)).

## Documentation

- [docs/architecture.md](docs/architecture.md): how the repository works, in arc42's chapters.
- [docs/adr/](docs/adr/README.md): the decisions and why they were made.
