# Windows: manual steps

What a Windows PC needs beyond the installer: settings and apps that have no command line, no
winget package, or whose setup is bound to an account or licence. Everything else is applied by
chezmoi, through the scripts in [`home/.chezmoiscripts/`](../../home/.chezmoiscripts). UI labels
are quoted as Windows shows them in German, with the English label in parentheses.

## Before the installer

1. **Host map**: on a machine that already has this repository, add the PC's name (`hostname`) as in
   [AGENTS.md, "Adding a machine"](../../AGENTS.md#adding-a-machine), and push it. Without an
   entry, the installer asks for the person but not for package groups, so `gaming` and the like
   are left out.
2. **1Password**: install it (`winget install --id AgileBits.1Password --exact`), sign in, and
   turn on `Einstellungen` > `Entwickler` > `SSH-Agent verwenden` (Settings > Developer > Use the
   SSH agent), and the CLI integration on the same page (Integrate with 1Password CLI): the git
   identity comes from the item "Git" in the person's `Private` vault. The Windows
   service "OpenSSH Authentication Agent" stays disabled; 1Password's agent replaces it.
3. **Developer Mode**: `Einstellungen` > `System` > `Erweitert` > `Für Entwickler` >
   `Entwicklermodus` (Settings > System > Advanced > For developers > Developer Mode): on. Leave
   `Geräteportal` (Device Portal) and `Geräteerkennung` (Device Discovery) off. chezmoi then links
   files from a normal terminal; without it, run every chezmoi command from an elevated one
   ([0014](../adr/0014-symlinks-on-windows.md)).
4. **WSL**: from an elevated terminal, `winget install --id Microsoft.WSL --exact`, then restart.
   In the installer's normal terminal it fails with `0x80073d28` instead of asking for
   administrator rights (https://github.com/microsoft/WSL/issues/41645), and chezmoi then stops at
   the app list on every apply.
5. **git**: `winget install --id Git.Git --exact`, then the installer as in the
   [README](../../README.md), from a new terminal.

## After the installer

1. Open a new terminal, so the PATH from winget (mise, starship) and the PowerShell profile take
   effect, then run `chezmoi apply` a second time. The runtime script renders empty while chezmoi
   cannot find mise, and the terminal that ran the installer did not have it on its PATH yet. The
   same goes for the 1Password CLI: until then git refuses to commit, because it has no identity.
2. Delete an older PowerShell profile that sets a prompt (`Microsoft.PowerShell_profile.ps1` in
   `Dokumente\PowerShell`, e.g. with Oh My Posh): it runs after the profile from this repository
   and overrides starship.
3. **GitHub CLI**: `gh auth login`, and choose SSH for git, so pushes keep going through
   1Password.
4. **GPG key** (D3strukt0r): turn on the 1Password app's CLI integration under `Einstellungen` >
   `Entwickler` (Settings > Developer > Integrate with 1Password CLI), then run `chezmoi apply`
   from a new terminal and approve the request. The import script
   ([`run_after_90-gpg-secret-keys.ps1.tmpl`](../../home/.chezmoiscripts/run_after_90-gpg-secret-keys.ps1.tmpl))
   puts the key into Gpg4win's keyring in `%APPDATA%\gnupg`, where git and Kleopatra find it.

## After pulling changes

- A change to [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) needs `chezmoi init`
  before `chezmoi apply`. Without Developer Mode, run it from an elevated terminal: the template
  stops with an error rather than switch the machine to copies.

## Upgrades

- Apps: `winget upgrade --all`, or their own updaters; there is no schedule as on macOS. It skips
  the `pinned` apps in [`packages.yaml`](../../home/.chezmoidata/packages.yaml).
- Runtimes: `mise upgrade`. mise and starship themselves come from winget.
- **Glorious CORE**: put the new version's link and checksum (`certutil -hashfile <file> SHA256`)
  into
  [`run_onchange_after_95-glorious-core.ps1.tmpl`](../../home/.chezmoiscripts/run_onchange_after_95-glorious-core.ps1.tmpl).
  The link is on https://www.gloriousgaming.com/pages/software.

- **Corsair firmware** (D3strukt0r's desk): iCUE is only installed for this and does not start by
  itself, as OpenRGB controls the lights and only one of them may. In an elevated PowerShell:

  ```powershell
  Stop-Service OpenRGB; Start-Service CorsairService    # then open iCUE and update
  Stop-Service CorsairService -Force; Start-Service OpenRGB    # after exiting iCUE from the tray
  ```

  OpenRGB recognises a device by its firmware version, among other things. If one keeps the wrong
  colours after an update, save the profile again as described below.

## Lighting at D3strukt0r's desk

OpenRGB's service sets the colours when Windows starts; its effects plugin draws the rain from
sign-in on. The mouse and its charging pad are the two `HID VHF Driver` entries: they reach OpenRGB
through a service that comes with G HUB, because it cannot find the pad directly
([#6045](https://gitlab.com/CalcProgrammer1/OpenRGB/-/issues/6045)). Windows' `Dynamische
Beleuchtung` (Dynamic Lighting) uses the same way and has to stay off. Glorious CORE colours the
keyboard. The RAM keeps its power during sleep and would show the last picture, so OpenRGB loads the
profile `Off` before.

G HUB is installed for that service and for changing the mouse's buttons and DPI, but does not
start with Windows. The profile therefore has to be saved in the mouse's onboard memory after every
change; profiles per game do not work without G HUB. If the PC does not go to sleep, see whether
`powercfg /requests` (elevated) lists `lghub_agent.exe`: it can hang while it exits.

After a change in OpenRGB, save it with `Save Profile` as `Orange`, with every device and the
effects plugin ticked. The service keeps its own copy, so take it over into
the repository, without the devices' serial numbers:

```powershell
$text = Get-Content "$env:ProgramFiles\OpenRGB\service_config\profiles\Orange.json" -Raw
foreach ($id in 'VID_0B05&PID_19AF', 'VID_1B1C&PID_0C1A') {
    $serial = (Get-PnpDevice -PresentOnly | Where-Object InstanceId -like "USB\$id\*").InstanceId.Split('\')[-1]
    $text = $text.Replace($serial, "@serial:$id@")
}
Set-Content (chezmoi source-path "$HOME\.config\openrgb\Orange.json") $text -NoNewline
```

## HTC Vive at D3strukt0r's desk

SteamVR switches the base stations through the link box's Bluetooth. Its driver only loads with
Windows' memory integrity off, which
[`run_onchange_after_99-memory-integrity.ps1.tmpl`](../../home/.chezmoiscripts/run_onchange_after_99-memory-integrity.ps1.tmpl)
takes care of. Once, after the restart that needs, in SteamVR's menu under `Geräte` (Devices):

1. `Bluetootheinstellungen` (Bluetooth Settings): `Bluetoothtreiber installieren` (Install Bluetooth
   Driver).
2. `Basisstationeinstellungen` (Base Station Settings) > `Energieverwaltung` (Power Management): turn
   it on and tick both base stations. One is only listed once the headset has seen it.

To turn memory integrity on again, remove the script and use `Windows-Sicherheit` >
`Gerätesicherheit` > `Details zur Kernisolierung` > `Speicherintegrität` (Windows Security > Device
security > Core isolation details > Memory integrity).

## Terminal

- **Font**: chezmoi installs MesloLGS NF, which has starship's icons. Choose it in Windows Terminal:
  `Einstellungen` > `Standardwerte` > `Darstellung` > `Schriftart` (Settings > Defaults >
  Appearance > Font face): `MesloLGS NF`. If it is not in the list, sign out of Windows and in
  again.
- **Default profile**: `Einstellungen` > `Start` > `Standardprofil` (Settings > Startup > Default
  profile): `PowerShell`, not `Windows PowerShell`. Only PowerShell 7 loads the profile from this
  repository.

## Apps

### Every Windows PC

- **git identity**: set in
  [`profile.tmpl`](../../home/dot_config/private_git/profile.tmpl) per person, not in an app or
  with `git config --global`, as tutorials and VS Code suggest. `~/.gitconfig` is a link to the
  shared file in this repository, so a name, email or editor set there would land there for
  everyone.
- **Microsoft 365** (Word, Excel, PowerPoint, Outlook): start Word once and sign in with the
  Microsoft account that has the Family subscription.

### Gaming PCs

- **Battle.net**: winget asks for an `install root` during the installer. Enter
  `C:\Program Files (x86)`; it adds the folder `Blizzard.BattleNet` itself.
- **Steam**: sign in, then run `chezmoi apply`. It opens an install window for each game in the
  `steam` list of [`packages.yaml`](../../home/.chezmoidata/packages.yaml) that is missing;
  confirm it there.

### Rubynnn's PC

- **Claude Code's status line**: mise installs `cc-statusline`, but the Claude settings on Rubynnn's
  machines are not in this repository. Add the `statusLine` block for Windows from the
  [project's README](https://github.com/Team-MaRo/cc-statusline#wire-into-claude-code) to
  `%USERPROFILE%\.claude\settings.json`, and start Claude Code from PowerShell, whose profile puts
  mise's tools on the PATH.
- **Adobe apps** (Photoshop, Illustrator, Premiere Pro, After Effects, Acrobat): install from the
  Creative Cloud app.
- **Armoury Crate**: install with ASUS's tool from
  https://www.asus.com/supportonly/armoury%20crate/helpdesk_download/. winget's package
  only starts that tool and does not recognise the installed app, so every import would start it
  again.
- Neither winget nor the Microsoft Store has these (checked on 2026-12-28); install them from:
  - **AEJuice Pack Manager**:
    https://aejuice.com/support/general/how-to-install-and-activate-purchased-products
  - **BERNINA Creator 9**: https://www.bernina.com/V9 (the purchase comes with a USB stick and a
    product key)
  - **Canon G6050 printer driver**: https://ij.start.canon/G6050
  - **DaVinci Resolve**: https://www.blackmagicdesign.com/products/davinciresolve
  - **FL Studio**: https://www.image-line.com/fl-studio/download
  - **PaintTool SAI**: https://www.systemax.jp/en/sai/
  - **VERO**: https://vero.co
- **Games**: from Steam, Epic Games and the other launchers.
