# NixOS --- Niri (DMS) Branch Handbook

> A practical reference for the Niri + DankMaterialShell (DMS) configuration
> branch: NixOS configuration, rebuilds, desktop setup, packages,
> troubleshooting, hardware, security, Git, SSH, and recovery.
>
> **Branch scope:** This README belongs to `niri(dms)`. Keep `main` as the
> independent GNOME configuration branch. The Niri setup is being prepared
> from this branch; do not assume every desktop component described here is
> already installed or active.
>
> **Screenshots:** This README includes a section to document the
> desktop configuration visually. Add your screenshots in the repository
> (suggested `assets/screenshots/`) and link them below.

------------------------------------------------------------------------

## Contents

-   [My system](#my-system)
-   [Desktop screenshots](#desktop-screenshots)
-   [NixOS everyday workflow](#nixos-everyday-workflow)
-   [Flakes and updates](#flakes-and-updates)
-   [Configuration files](#configuration-files)
-   [Packages and temporary tools](#packages-and-temporary-tools)
-   [Generations, rollback, and
    cleanup](#generations-rollback-and-cleanup)
-   [Boot and kernel](#boot-and-kernel)
-   [Secure Boot](#secure-boot)
-   [TPM2, LUKS, root, and swap](#tpm2-luks-root-and-swap)
-   [Logs and troubleshooting](#logs-and-troubleshooting)
-   [Niri and DankMaterialShell](#niri-and-dankmaterialshell)
-   [GNOME fallback](#gnome-fallback)
-   [Networking and Tailscale](#networking-and-tailscale)
-   [Hardware and performance](#hardware-and-performance)
-   [Bluetooth, audio, and
    peripherals](#bluetooth-audio-and-peripherals)
-   [Services](#services)
-   [Branch workflow: `niri(dms)`](#branch-workflow-niridms)
-   [Git reference](#git-reference)
-   [SSH and private GitHub
    repositories](#ssh-and-private-github-repositories)
-   [Safety notes](#safety-notes)

------------------------------------------------------------------------

## My system

  -----------------------------------------------------------------------
  Item                                Details
  ----------------------------------- -----------------------------------
  Laptop                              ASUS ExpertBook P1403CVA

  OS                                  NixOS

  Architecture                        x86_64

  Desktop                             GNOME

  Configuration                       Flake-based, stored in `/etc/nixos`

  Package approach                    Stable base with selected packages
                                      from unstable

  Boot                                UEFI / systemd-boot (verify actual
                                      configuration before relying on
                                      this)

  Security                            Secure Boot, LUKS encryption, TPM2
                                      unlock

  Networking                          NetworkManager, Tailscale

  Audio                               PipeWire
  -----------------------------------------------------------------------

> **Branch note:** `/etc/nixos` is intended to track `origin/niri(dms)`.
> The running desktop may still be GNOME until the Niri configuration is
> installed and selected. Update this table after the desktop migration.

------------------------------------------------------------------------

## Niri desktop screenshots

### Niri desktop overview

![Desktop overview](assets/screenshots/niri-overview.png)


### Clean Niri desktop

![Clean desktop](assets/screenshots/niri-clean-desktop.png)

*Show the Niri layout, DMS panel/dock, wallpaper, and overall theme.*

### DMS Quick Settings

![Quick Settings](assets/screenshots/dms-quick-settings.png)

*Show DMS Quick Settings, networking, audio, and desktop customizations.*

### DMS application launcher

![Application launcher](assets/screenshots/dms-launcher.png)

*Show the DMS launcher and its search/application workflow.*

### Optional: additional screenshots

Add more images as needed, such as terminal styling, tiling layout,
extension settings, or lock screen:

### Terminal
![Terminal](assets/screenshots/terminal.png)

### Niri tiling
![Niri tiling layout](assets/screenshots/niri-tiling.png)

------------------------------------------------------------------------

## NixOS everyday workflow

### Rebuild and activate

``` bash
cd /etc/nixos
sudo nixos-rebuild switch
```

### Build without activating

``` bash
sudo nixos-rebuild build
```

### Test a configuration temporarily

``` bash
sudo nixos-rebuild test
```

### Make a configuration the next boot default

``` bash
sudo nixos-rebuild boot
```

### Explicitly build/switch a flake configuration

``` bash
sudo nixos-rebuild build --flake /etc/nixos#nixos
sudo nixos-rebuild switch --flake /etc/nixos#nixos
```

### Preview activation changes

``` bash
sudo nixos-rebuild dry-activate
```

### Show detailed evaluation errors

``` bash
sudo nixos-rebuild switch --show-trace
```

### Roll back to the previous system generation

``` bash
sudo nixos-rebuild switch --rollback
```

> **Typical workflow:** edit configuration → `sudo nixos-rebuild build`
> → if successful, `sudo nixos-rebuild switch` → test the system →
> commit the working configuration.

------------------------------------------------------------------------

## Flakes and updates

### Update all locked inputs

``` bash
cd /etc/nixos
sudo nix flake update
```

### Update a particular input

Use the input name that actually exists in `flake.nix`:

``` bash
nix flake lock --update-input nixpkgs
nix flake lock --update-input nixpkgs-unstable
nix flake lock --update-input lanzaboote
```

### Flake metadata

``` bash
nix flake metadata /etc/nixos
```

### Check the flake

``` bash
nix flake check /etc/nixos
```

### Inspect lock file

``` bash
cat /etc/nixos/flake.lock
```

> Updating the lock file changes pinned dependency versions; it does not
> activate the updated system. Rebuild afterward.

------------------------------------------------------------------------

## Configuration files

### Go to the configuration directory

``` bash
cd /etc/nixos
```

### List files

``` bash
ls -lah
```

### Edit common files

``` bash
sudo nano /etc/nixos/flake.nix
sudo nano /etc/nixos/configuration.nix
sudo nano /etc/nixos/package.nix
sudo nano /etc/nixos/niri.nix
sudo nano /etc/nixos/security.nix
```

> File names depend on how the configuration is organized. Edit only
> files that exist in this repository.

### Search across Nix files

``` bash
grep -Rni "SEARCH_TERM" /etc/nixos --include="*.nix"
```

### Parse a Nix file

``` bash
nix-instantiate --parse /etc/nixos/configuration.nix
```

------------------------------------------------------------------------

## Packages and temporary tools

### Search packages

``` bash
nix search nixpkgs PACKAGE
```

### Run a package without permanently installing it

``` bash
nix run nixpkgs#PACKAGE
```

Example:

``` bash
nix run nixpkgs#fastfetch
```

### Enter a temporary environment with a package

``` bash
nix shell nixpkgs#PACKAGE
```

Multiple packages:

``` bash
nix shell nixpkgs#curl nixpkgs#jq nixpkgs#file
```

### Project development shell

From a project directory that defines a dev shell:

``` bash
nix develop
```

Example toolchain shell:

``` bash
nix shell nixpkgs#gcc nixpkgs#gdb nixpkgs#cmake
```

------------------------------------------------------------------------

## Generations, rollback, and cleanup

### List system generations

``` bash
sudo nixos-rebuild list-generations
```

Alternative profile listing:

``` bash
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
```

### List boot entries

``` bash
sudo bootctl list
```

### Garbage collect unreachable store paths

``` bash
sudo nix-collect-garbage
```

### Delete old generations and collect garbage

``` bash
sudo nix-collect-garbage -d
```

### Delete system generations older than a specified age

``` bash
sudo nix-env --delete-generations 7d --profile /nix/var/nix/profiles/system
sudo nix-env --delete-generations 30d --profile /nix/var/nix/profiles/system
```

> Cleanup removes rollback options. Check generations first and avoid
> aggressive cleanup while troubleshooting.

### Optimise/deduplicate the Nix store

``` bash
sudo nix-store --optimise
```

### Verify store contents

``` bash
sudo nix-store --verify --check-contents
```

### Repair store paths (advanced)

``` bash
sudo nix-store --verify --check-contents --repair
```

------------------------------------------------------------------------

## Boot and kernel

### Kernel version

``` bash
uname -r
uname -a
```

### Bootloader status and entries

``` bash
bootctl status
sudo bootctl list
```

### Boot partition space and contents

``` bash
df -h /boot
ls -lah /boot
```

### Boot time

``` bash
systemd-analyze
```

### Slow services during boot

``` bash
systemd-analyze blame
```

### Critical boot chain

``` bash
systemd-analyze critical-chain
```

### Configured kernel version (Flake output)

``` bash
nix eval --raw /etc/nixos#nixosConfigurations.nixos.config.boot.kernelPackages.kernel.version
```

------------------------------------------------------------------------

## Secure Boot

### Check status

``` bash
sudo sbctl status
bootctl status
mokutil --sb-state
```

### List enrolled keys and tracked files

``` bash
sudo sbctl list-keys
sudo sbctl list-files
```

### Verify EFI signatures

``` bash
sudo sbctl verify
```

### Sign tracked EFI files

``` bash
sudo sbctl sign-all
```

> Key enrollment, firmware key resets, and Secure Boot changes can
> affect bootability. Do not run `sbctl enroll-keys`, key resets, or
> wipe commands casually. Make sure recovery access is available first.

------------------------------------------------------------------------

## TPM2, LUKS, root, and swap

**Use device paths/UUIDs from the current install. Do not reuse UUIDs
from an old installation blindly.**

### Identify devices and UUIDs

``` bash
lsblk -f
lsblk -o NAME,PATH,FSTYPE,UUID,PARTUUID,SIZE,MOUNTPOINTS
sudo blkid
```

### Inspect a LUKS device

``` bash
sudo cryptsetup luksDump /dev/DEVICE
```

### Inspect TPM enrollment

``` bash
sudo systemd-cryptenroll /dev/DEVICE
```

### List TPM2 devices

``` bash
systemd-cryptenroll --tpm2-device=list
ls -l /dev/tpm*
```

### Enroll TPM2 bound to PCR 7

``` bash
sudo systemd-cryptenroll \
  --tpm2-device=auto \
  --tpm2-pcrs=7 \
  /dev/DEVICE
```

Repeat for each encrypted volume only after verifying the correct
device.

### Add another LUKS passphrase/key

``` bash
sudo cryptsetup luksAddKey /dev/DEVICE
```

### Inspect LUKS keyslots/tokens

``` bash
sudo cryptsetup luksDump /dev/DEVICE
```

> Keep a known-good recovery passphrase for each encrypted volume. TPM
> enrollment supplements recovery credentials; it does not replace them.
> Never remove a working keyslot unless you have verified another unlock
> method.

------------------------------------------------------------------------

## Logs and troubleshooting

### Current boot journal

``` bash
journalctl -b
```

### Errors from this boot

``` bash
journalctl -b -p err
```

### Warnings and errors

``` bash
journalctl -b -p warning
```

### Recent entries

``` bash
journalctl -b -n 100 --no-pager
```

### Follow logs live

``` bash
journalctl -f
```

### Logs for a service

``` bash
journalctl -b -u SERVICE_NAME
```

Example:

``` bash
journalctl -b -u NetworkManager
journalctl -b -u tailscaled
```

### Search common failure words

``` bash
journalctl -b --no-pager | grep -i -E "failed|error|warning|timeout|denied"
```

### Previous boot logs

``` bash
journalctl -b -1
```

### Kernel messages

``` bash
sudo dmesg -T
sudo dmesg -T --level=err,warn
```

### Failed systemd units

``` bash
systemctl --failed
```

------------------------------------------------------------------------

## Niri and DankMaterialShell

> This section documents the intended desktop stack for this branch. The
> exact module names, package options, and service definitions must match the
> files currently present in `/etc/nixos`; the commands below are inspection
> and diagnostic commands, not installation instructions.

### Check the active desktop session

```bash
echo "$XDG_CURRENT_DESKTOP"
echo "$XDG_SESSION_TYPE"
echo "$XDG_SESSION_DESKTOP"
loginctl show-session "$XDG_SESSION_ID" -p Type -p Desktop -p Name
```

### Niri version and process

```bash
niri --version
pgrep -a niri
```

### Inspect Niri configuration

```bash
find ~/.config/niri -maxdepth 3 -type f -print
```

The main configuration is commonly stored at:

```text
~/.config/niri/config.kdl
```

Check the actual path used by this installation before editing it.

### Validate and reload Niri configuration

```bash
niri validate
niri msg action reload-config
```

If the installed Niri version does not support a command or action shown
above, check its built-in help:

```bash
niri --help
niri msg --help
```

### Inspect Niri outputs and input devices

```bash
niri msg outputs
niri msg devices
```

### Inspect Niri windows and workspaces

```bash
niri msg windows
niri msg workspaces
```

### DankMaterialShell (DMS)

DMS is the desktop shell layer intended to provide the panel, launcher,
quick settings, notifications, and related desktop UI. Keep its configuration
and service management reproducible through the NixOS configuration where
supported; avoid treating manual GUI changes as the source of truth.

Inspect available DMS commands and processes on the installed version:

```bash
command -v dms
dms --help
pgrep -a -i 'dms|quickshell'
```

The exact executable and service names can vary by DMS packaging/version.
Discover the actual units before restarting or enabling anything:

```bash
systemctl --user list-unit-files | grep -i -E 'dms|quickshell'
systemctl --user --failed
```

### Login manager

GDM is retained initially as the login manager and can be used to select
the Niri session. A separate greeter is not required just to run Niri.
Do not replace the login manager until the alternative has been configured
and tested from a recoverable session.

### Niri and DMS logs

```bash
journalctl --user -b --no-pager | grep -i -E 'niri|dms|quickshell'
journalctl -b --no-pager | grep -i -E 'niri|dms|quickshell'
```

### Intel graphics and troubleshooting

Check the active GPU and kernel driver:

```bash
lspci -nnk | grep -A3 -i 'VGA\\|3D\\|Display'
```

For graphics or rendering problems, collect the Niri/DMS logs, GPU driver
details, and session type before changing kernel parameters or graphics
packages. Do not assume that a workaround documented for another compositor
or distribution applies to this NixOS installation.

---

## GNOME fallback

GNOME remains the fallback desktop while the Niri branch is being prepared.
Keep the GNOME configuration available until Niri, DMS, login, networking,
audio, screen locking, and suspend/resume have all been tested.

### GNOME version

```bash
gnome-shell --version
```

### Installed and enabled extensions

```bash
gnome-extensions list
gnome-extensions list --enabled
```

### Extension details

```bash
gnome-extensions info EXTENSION_UUID
```

### Enable/disable extension

```bash
gnome-extensions enable EXTENSION_UUID
gnome-extensions disable EXTENSION_UUID
```

### GSettings/dconf inspection

```bash
gsettings list-schemas
gsettings list-keys SCHEMA
gsettings get SCHEMA KEY
gsettings set SCHEMA KEY VALUE
gsettings reset SCHEMA KEY
dconf dump /
```

### GNOME Shell/extension logs

```bash
journalctl -b --no-pager | grep -i -E "gnome-shell|extension"
```

## Networking and Tailscale

### NetworkManager connections

``` bash
nmcli connection show
nmcli connection show --active
```

### Wi-Fi

``` bash
nmcli radio wifi
nmcli device wifi list
```

### Interfaces and routes

``` bash
ip addr
ip route
```

### DNS

``` bash
resolvectl status
```

### Connectivity checks

``` bash
ping -c 4 1.1.1.1
ping -c 4 google.com
```

### Tailscale

``` bash
tailscale status
tailscale ip -4
tailscale status --json
systemctl status tailscaled
sudo systemctl restart tailscaled
```

------------------------------------------------------------------------

## Hardware and performance

### CPU

``` bash
lscpu
```

### Memory

``` bash
free -h
vmstat 1
```

### PCI devices/drivers

``` bash
lspci -nnk
```

### USB

``` bash
lsusb
```

### Hardware summary

``` bash
sudo lshw -short
```

### Disk/filesystem space

``` bash
df -hT
lsblk -f
```

### Battery

``` bash
upower -i "$(upower -e | grep BAT)"
grep . /sys/class/power_supply/BAT*/{status,capacity,health} 2>/dev/null
```

### CPU frequency information

``` bash
grep -E "MHz|model name" /proc/cpuinfo
```

### Temperatures (if sensors is installed)

``` bash
sensors
```

Temporary install/use:

``` bash
nix shell nixpkgs#lm_sensors -c sensors
```

### SSD/NVMe health (tools may need to be installed)

``` bash
sudo smartctl -a /dev/nvme0
sudo nvme list
```

------------------------------------------------------------------------

## Bluetooth, audio, and peripherals

### Bluetooth

``` bash
bluetoothctl show
bluetoothctl devices
```

### PipeWire audio

``` bash
wpctl status
systemctl --user status pipewire
systemctl --user status wireplumber
```

### Input devices

``` bash
cat /proc/bus/input/devices
ls -l /dev/input/
```

### udev device database

``` bash
udevadm info --export-db
```

### Fingerprint reader

``` bash
fprintd-list "$USER"
systemctl status fprintd
```

------------------------------------------------------------------------

## Services

### Status

``` bash
systemctl status SERVICE
```

### Start/stop/restart

``` bash
sudo systemctl start SERVICE
sudo systemctl stop SERVICE
sudo systemctl restart SERVICE
```

### Enable at boot

``` bash
sudo systemctl enable SERVICE
sudo systemctl enable --now SERVICE
sudo systemctl disable SERVICE
```

### User services

``` bash
systemctl --user status SERVICE
systemctl --user restart SERVICE
```

### Enabled services and failed units

``` bash
systemctl list-unit-files --state=enabled
systemctl --failed
```

------------------------------------------------------------------------

## Branch workflow: `niri(dms)`

This repository uses separate branches for the desktop configurations:

- `main` — the GNOME configuration; leave it unchanged while working on Niri.
- `niri(dms)` — the Niri + DMS configuration branch.

Use the existing `/etc/nixos` working directory. Do not create a second
configuration directory just to switch branches.

### Confirm the current branch and remote

```bash
cd /etc/nixos
git status --short --branch
git branch -vv
git remote -v
```

### Switch to the Niri branch

Only switch after committing or safely stashing any work in progress:

```bash
git switch 'niri(dms)'
```

### Review changes before committing

```bash
git status
git diff
git diff --staged
```

### Commit and push the Niri branch

```bash
git add .
git commit -m "Describe Niri configuration change"
git push -u origin 'niri(dms)'
```

### Confirm that `main` remains untouched

```bash
git branch --show-current
git log --oneline --decorate -5
git status
```

Do not use `git push --force` as a routine fix. If a push is rejected,
inspect the remote and local history before choosing how to reconcile them.

---

## Git reference

### Identity and defaults

``` bash
git config --global user.name "YOUR_NAME"
git config --global user.email "YOUR_EMAIL"
git config --global init.defaultBranch main
git config --global core.editor nano
git config --global --list
```

### Clone repositories

``` bash
git clone REPOSITORY_URL
git clone REPOSITORY_URL /path/to/directory
git clone -b BRANCH REPOSITORY_URL
git clone --depth 1 REPOSITORY_URL
```

### Status, changes, and staging

``` bash
git status
git status --short
git diff
git diff --staged
git add .
git add FILE
```

### Commit and sync

``` bash
git commit -m "Commit message"
git commit -am "Commit tracked-file changes"
git push
git push -u origin main
git pull
git pull --rebase
git fetch
```

### Branches

``` bash
git branch
git branch -a
git switch main
git switch BRANCH
git switch -c NEW_BRANCH
git branch -d BRANCH
git branch -D BRANCH
git branch -m NEW_NAME
```

### Remotes

``` bash
git remote -v
git remote show origin
git remote add origin URL
git remote set-url origin URL
git remote remove origin
```

### History

``` bash
git log --oneline
git log --oneline --graph --decorate -10
```

### Undo/stash

``` bash
git restore FILE
git restore .
git restore --staged FILE
git revert COMMIT
git stash
git stash -u
git stash list
git stash pop
git stash drop
```

> `git restore .` discards unstaged changes. `git reset`, force
> deletion, and `git restore` can lose work---check `git status` first.

------------------------------------------------------------------------

## SSH and private GitHub repositories

### Create a user SSH key

``` bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ssh-keygen -t ed25519 -C "github-nixos" -f ~/.ssh/github_ed25519
```

### SSH config for GitHub (user-level)

Edit `~/.ssh/config`:

``` sshconfig
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/github_ed25519
    IdentitiesOnly yes
    AddKeysToAgent yes
```

Protect permissions:

``` bash
chmod 600 ~/.ssh/config
chmod 600 ~/.ssh/github_ed25519
chmod 644 ~/.ssh/github_ed25519.pub
```

### Display public key (add this to GitHub)

``` bash
cat ~/.ssh/github_ed25519.pub
```

Add it under GitHub → Settings → SSH and GPG keys, or visit:

https://github.com/settings/ssh/new

**Never upload or share the private key** (`github_ed25519`).

### Test SSH authentication

``` bash
ssh -T git@github.com
```

### Optional: make HTTPS GitHub URLs use SSH

``` bash
git config --global url."git@github.com:".insteadOf "https://github.com/"
```

Undo this mapping:

``` bash
git config --global --unset url."git@github.com:".insteadOf
```

### System-wide SSH client config (optional)

Create `/etc/ssh/ssh_config.d/20-github.conf`:

``` sshconfig
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/github_ed25519
    IdentitiesOnly yes
    AddKeysToAgent yes
```

Check the effective config:

``` bash
ssh -G github.com | grep -E 'hostname|user|identityfile|identitiesonly'
```

> SSH connection rules can be system-wide, but private keys should
> normally remain in the individual user's home directory.
> `sudo git clone` may use root's SSH keys rather than your user's key.

------------------------------------------------------------------------

## Safety notes

-   Read `lsblk -f` before any encryption, partition, or TPM operation.
-   Verify the device path before using `cryptsetup`,
    `systemd-cryptenroll`, or formatting tools.
-   Keep recovery passphrases outside the laptop and test them when
    safe.
-   Do not casually change Secure Boot keys or firmware settings.
-   Review generations before garbage collection.
-   Commit known-working configuration changes before major updates.
-   Never commit private SSH keys, recovery keys, passwords, tokens, or
    secret files.
-   For an unexpected failure, collect logs and status output before
    making further changes.

------------------------------------------------------------------------

## Useful official resources

-   [NixOS Manual](https://nixos.org/manual/nixos/stable/)
-   [NixOS Wiki](https://wiki.nixos.org/wiki/NixOS)
-   [NixOS Rebuild](https://wiki.nixos.org/wiki/Nixos-rebuild)
-   [Nix Flakes](https://wiki.nixos.org/wiki/Flakes)
-   [Git Documentation](https://git-scm.com/docs)
-   [GitHub SSH
    Documentation](https://docs.github.com/en/authentication/connecting-to-github-with-ssh)

------------------------------------------------------------------------

*This is the handbook for the `niri(dms)` branch. Update it as the NixOS
configuration, Niri/DMS desktop, hardware, and security setup evolve.
Keep GNOME-specific documentation in sync with the fallback configuration
and keep the `main` branch independent.*
