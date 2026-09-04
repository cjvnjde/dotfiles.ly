# Ly

This module manages the [Ly display manager](https://github.com/fairyglade/ly) configuration and applies the Catppuccin Mocha palette used throughout these dotfiles.

## Setup

Install Ly first. On Arch Linux:

```bash
sudo pacman -S ly gnome-keyring
```

Add `ly` to the root `.modules` file and run the main setup:

```bash
cd ~/dotfiles
bash setup.sh
```

The module asks for root access and creates these links:

- `config.ini` → `/etc/ly/config.ini`
- `startup.sh` → `/etc/ly/startup.sh`
- `pam.conf` → `/etc/pam.d/ly`

If a regular Ly configuration or startup file already exists, setup preserves
it with a `.bak` suffix (or the next available numbered backup). The original
PAM configuration is preserved as `/etc/pam.d/ly.dotfiles-original`.

You can also manage the link directly:

```bash
bash ly/setup.sh enable
bash ly/setup.sh disable
```

Disabling removes only links managed by this module. It restores the original
PAM configuration but does not automatically restore Ly configuration or
startup backups.

## Enable the service

After installing and configuring Ly, enable its systemd service:

```bash
sudo systemctl enable ly@tty2.service
sudo systemctl disable getty@tty2.service
```

Disable any other display manager service before enabling Ly. Reboot, or start the service manually when it is safe to end the current graphical session.

## GNOME Keyring

`pam.conf` uses Ly's standard login stack and enables `pam_gnome_keyring.so`
during authentication, password changes, and session startup. With a
password-based login, PAM passes the login password to GNOME Keyring so it can
unlock the `login` keyring before Hyprland starts.

The Linux account password and `login` keyring password must match. Automatic
login cannot unlock an encrypted keyring because PAM receives no password.
Keep **Save in password manager** selected in the GPG passphrase prompt so
`pinentry-gnome3` can store the passphrase in the unlocked keyring.

## Theme

The normal Linux virtual console does not support 24-bit color. This module therefore sets `full_color = false`, assigns Ly's UI elements to the standard console color slots, and uses `startup.sh` to replace those 16 slots with Catppuccin Mocha colors.

The palette includes:

- base (`#1e1e2e`) for backgrounds
- text (`#cdd6f4`) for primary text
- mauve (`#cba6f7`) for borders
- red (`#f38ba8`) for authentication errors
- matching green, blue, teal, and yellow accents for optional animations

This does not require KMSCON or a different Ly service.
