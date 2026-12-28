# macOS: manual steps

What a Mac needs beyond the installer: settings and apps that have no command line or whose
setup is bound to an account or licence. Everything else is applied by chezmoi, mostly by the
scripts in [`home/.chezmoiscripts/`](../../home/.chezmoiscripts). UI labels are
quoted as macOS shows them in German, with the English label in parentheses.

## During the macOS installation

- Format the disk as APFS **case-insensitive**. Epic Games, Steam, OneDrive and Adobe Creative
  Cloud do not work on a case-sensitive volume.

## After the installer

1. Open a new terminal (so `~/.zprofile` puts Homebrew and `~/.local/bin` on the PATH), then run
   `chezmoi apply` a second time. Scripts that look a tool up on the PATH render empty in the
   first apply: the terminal that ran the installer did not have Homebrew on its PATH yet.
2. On D3strukt0r's Macs, log out and back in once, so the U.S. keyboard layout appears in the input
   menu.

## After pulling changes

- A change to [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) needs `chezmoi init`
  before `chezmoi apply` (chezmoi prints "config file template has changed"). Without it, the
  templates fail on the key the old config file lacks.

## System settings

- `Systemeinstellungen` > `Tastatur` > `Beim Drücken der fn-Taste` (Press fn key to):
  `Eingabequellen wechseln` (Change Input Source). Not scripted: its `defaults` key is not
  verified against the settings window.
- `Systemeinstellungen` > `Mitteilungen` > `Tipps` > `Mitteilungen erlauben` (Allow
  notifications): off. macOS stores it in a bitmask without a documented key.
- On D3strukt0r's Mac, `Systemeinstellungen` > `Allgemein` > `Time Machine` > `Optionen…`
  (Options): exclude `/Applications`. The button only appears once a backup volume is added
  (`Backup-Volume hinzufügen …`). Homebrew casks and App Store apps come back from the
  package list; apps installed by hand (qBittorrent) are not in the backup and have to be
  downloaded again. Not scripted: `tmutil` needs Full Disk Access for the terminal, which only
  System Settings can grant.
- Grant the permissions macOS asks for at the first start of an app (`Bedienungshilfen`
  (Accessibility), `Eingabeüberwachung` (Input Monitoring)): Rectangle on every Mac, Hammerspoon
  and BetterMouse on D3strukt0r's, Scroll Reverser on Rubynnn's.

## Apps

### Every Mac

- **git identity**: set in
  [`profile.tmpl`](../../home/dot_config/private_git/profile.tmpl) per person, not in an app.
  `~/.gitconfig` is a link to the shared file in this repository, so a name or email set through
  Fork's settings or `git config --global` would land there for everyone.
- **The Unarchiver**: `Einstellungen` > `Änderungsdatum des neu erstellten Ordners` (Modification
  date of created folder): `Änderungsdatum der Archivdatei` (Modification date of the archive).
  Not scripted, because its preference file only exists once a setting was changed: after
  changing it, `defaults read ~/Library/Containers/cx.c3.theunarchiver/Data/Library/Preferences/cx.c3.theunarchiver`
  shows the key and value a script could set.
- **iTerm2**: leave the regular "Default" profile untouched. The "Dotfiles" profile from this
  repository, which a script makes the default, lists only what differs from iTerm2's factory
  profile and takes everything else from "Default".
- **Betterbird**, where it was once installed by hand: quit it and move the app to the trash before
  `chezmoi apply`, since Homebrew does not replace an app it did not install. The mail is in
  `~/Library/Thunderbird` and stays.
- **uBlock Origin**, in every browser: `Dashboard` > `Filter lists` > `Import`, add
  `https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts`.

### D3strukt0r's Macs

- **GitHub CLI**: `gh auth login`. The next `chezmoi apply` gives Composer its token.
- **Firefox**, if installed: run `mkcert -install` again after Firefox's first start; the setup
  script ran before Firefox had a profile to add the local certificate authority to.
- **gh-copilot**: GitHub deprecated the extension; remove it where it is still installed:
  `gh extension remove github/gh-copilot`.
- **GPG secret keys**: the import script
  ([`run_after_90-gpg-secret-keys.sh.tmpl`](../../home/.chezmoiscripts/run_after_90-gpg-secret-keys.sh.tmpl))
  reads them from the 1Password documents it names, once 1Password is signed in. Whether the
  import asks for each key's passphrase is not yet tested.
- **qBittorrent**: Homebrew disabled its cask because the app fails macOS's Gatekeeper check.
  Download it from https://www.qbittorrent.org/download, move it to `/Applications`, then remove
  the quarantine flag: `xattr -dr com.apple.quarantine /Applications/qbittorrent.app`.
- **Epic Games Launcher**: download it from https://store.epicgames.com/download. The new
  launcher lives in `~/Applications`; Homebrew's `epic-games` cask still has the old launcher, which
  replaces itself with the new one and leaves Homebrew with a record of an app that is gone.
- **Battle.net**: Homebrew only downloads the installer. `chezmoi apply` opens it
  ([`run_after_76-battle-net-setup.sh.tmpl`](../../home/.chezmoiscripts/run_after_76-battle-net-setup.sh.tmpl));
  click through it once.
- **Logi Options+**: restart the Mac once after the installation; it only takes effect then.
- **OrbStack**: open the app once to finish its setup.
- **JetBrains Toolbox**: sign in, install PhpStorm and Android Studio from it.
- **NetBird**: sign in from the menu-bar app (single sign-on in the browser).
- **TextSniper**: `Settings` > `Launch at Login`. The App Store app cannot be set from outside.

### Rubynnn's Mac

- **Adobe Acrobat DC**: install from the Creative Cloud app.
- **articy:draft X** has no Homebrew cask or App Store version: download it from
  https://www.articy.com and sign in with its licence.
- **Pika**: `Settings` > `Open at login`.
- **Docker Desktop**: `Settings` > `Advanced` > `Choose how to configure the installation of
  Docker's CLI tools`: `System`. With `User`, Docker Desktop adds its PATH lines to
  `~/.zprofile`, a link into this repository; with `System` its tools are in Homebrew's `bin`
  folder.

## Intel Macs

Homebrew builds nothing new for Intel since Homebrew 7 (September 2026) and is reported to stop
working there around September 2027; what this setup does about it is in
[ADR 0013](../adr/0013-homebrew-on-intel-macs.md).

- **Before the installer**: install the Command Line Tools, `xcode-select --install`. Homebrew's
  installer refuses Intel, so the setup script installs Homebrew by hand and needs `git` for it.
- **Never run a plain `brew upgrade`** or install a formula whose build needs `llvm`, `rust`,
  `node`, `go`, `cmake` or `python`: it compiles for hours. Apps upgrade daily on their own
  (`brew autoupdate`, casks only); `brew upgrade --cask` does the same by hand. Before adding a
  formula to the list, check `brew info <formula>` for an Intel build: without one, it and its
  outdated dependencies are compiled.
- **Runtimes**: `mise upgrade`. **mise** itself: `mise self-update`. **starship**: run its
  installer again, `sh -c "$(curl -fsSL https://starship.rs/install.sh)" -- --yes --bin-dir ~/.local/bin`.
- **When Homebrew stops working on Intel**: the casks keep running and update themselves where
  the app has an updater; mise, starship and the runtimes do not depend on Homebrew. Decide then
  what replaces the daily app upgrades.

## Work Mac

- **npm registry profiles**: if `~/.npmrc` is a regular file (not a link into `~/.npmrcs/`),
  move it first: `mv ~/.npmrc ~/.npmrcs/default && npmrc default`. `npmrc` only does this itself
  when `~/.npmrcs` does not exist yet, and chezmoi creates that folder.
- **FortiClient VPN** (no Homebrew cask): install from
  https://www.fortinet.com/support/product-downloads, approve its system extension in
  `Systemeinstellungen` > `Datenschutz & Sicherheit`, unlock its settings with the lock icon and
  restore them from the backup file "FortiClient".
- **Abraxas F5 VPN client**, only served after login: https://uvek.abx-ras.ch/ > `Login` >
  `Prüfung überspringen` > network icon >
  `Netzwerkzugriffs-Clientkomponenten sind erforderlich…` > `[Herunterladen]`, install, then
  `Klicken Sie hier, wenn die Installation abgeschlossen ist`.
- **3CX**: install the desktop app from the company's 3CX web client, then `Provisionieren` there
  (QR code for the phone app).
- **Atlassian Companion**: install from
  https://confluence.atlassian.com/doc/install-atlassian-companion-992678880.html.
- **Windows App**: import the remote desktops from their `.rdp` files in the backup.
