# Ly

This module manages the [Ly display manager](https://github.com/fairyglade/ly) configuration and applies the Catppuccin Mocha palette used throughout these dotfiles.

## Setup

Install Ly first. On Arch Linux:

```bash
sudo pacman -S ly
```

Add `ly` to the root `.modules` file and run the main setup:

```bash
cd ~/dotfiles
bash setup.sh
```

The module asks for root access and creates these links:

- `config.ini` → `/etc/ly/config.ini`
- `startup.sh` → `/etc/ly/startup.sh`

If a regular file already exists at either destination, setup preserves it with a `.bak` suffix (or the next available numbered backup).

You can also manage the link directly:

```bash
bash ly/setup.sh enable
bash ly/setup.sh disable
```

Disabling removes only links managed by this module. Backups are not restored automatically.

## Enable the service

After installing and configuring Ly, enable its systemd service:

```bash
sudo systemctl enable ly@tty2.service
sudo systemctl disable getty@tty2.service
```

Disable any other display manager service before enabling Ly. Reboot, or start the service manually when it is safe to end the current graphical session.

## Theme

The normal Linux virtual console does not support 24-bit color. This module therefore sets `full_color = false`, assigns Ly's UI elements to the standard console color slots, and uses `startup.sh` to replace those 16 slots with Catppuccin Mocha colors.

The palette includes:

- base (`#1e1e2e`) for backgrounds
- text (`#cdd6f4`) for primary text
- mauve (`#cba6f7`) for borders
- red (`#f38ba8`) for authentication errors
- matching green, blue, teal, and yellow accents for optional animations

This does not require KMSCON or a different Ly service.
