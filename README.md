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

The module asks for root access and links `config.ini` to `/etc/ly/config.ini`. If a regular file already exists there, setup preserves it as `/etc/ly/config.ini.bak` (or the next available numbered backup).

You can also manage the link directly:

```bash
bash ly/setup.sh enable
bash ly/setup.sh disable
```

Disabling removes `/etc/ly/config.ini` only when it is a symlink to this module's config. Backups are not restored automatically.

## Enable the service

After installing and configuring Ly, enable its systemd service:

```bash
sudo systemctl enable ly.service
```

Disable any other display manager service before enabling Ly. Reboot, or start the service manually when it is safe to end the current graphical session.

## Theme

The UI uses Catppuccin Mocha colors, including:

- base (`#1e1e2e`) for backgrounds
- text (`#cdd6f4`) for primary text
- mauve (`#cba6f7`) for borders
- red (`#f38ba8`) for authentication errors
- matching green, blue, peach, and yellow accents for optional animations
