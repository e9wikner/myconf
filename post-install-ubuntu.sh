#!/bin/bash
# Idempotent setup steps: safe to rerun at any time (also called by install-ubuntu.sh).
set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Nerd Font used by alacritty
mkdir -p $HOME/.local/share/fonts
curl -Lo /tmp/CascadiaCode.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/CascadiaCode.zip
unzip -oq /tmp/CascadiaCode.zip -d $HOME/.local/share/fonts/CascadiaCode
rm /tmp/CascadiaCode.zip
fc-cache -f

# tree-sitter CLI (AstroNvim)
sudo npm install -g tree-sitter-cli

# GNOME keyboard shortcuts
"$DIR/ubuntu-shortcuts.sh"

# Reapply the shortcuts at every graphical login
mkdir -p "$HOME/.config/systemd/user"
cat > "$HOME/.config/systemd/user/gnome-shortcuts.service" <<EOF
[Unit]
Description=Apply GNOME keyboard shortcuts
After=graphical-session.target
PartOf=graphical-session.target

[Service]
Type=oneshot
ExecStart=$DIR/ubuntu-shortcuts.sh

[Install]
WantedBy=graphical-session.target
EOF
systemctl --user daemon-reload
systemctl --user enable gnome-shortcuts.service
