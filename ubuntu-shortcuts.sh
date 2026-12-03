#!/bin/bash
# Frees Super+1..9 from the Ubuntu Dock and sets workspace/launcher shortcuts.
# Uses dconf directly: gsettings in snap terminals (e.g. alacritty) reads wrong values.
set -e

DOCK=/org/gnome/shell/extensions/dash-to-dock
WM=/org/gnome/desktop/wm/keybindings
MK=/org/gnome/settings-daemon/plugins/media-keys

# Stop the dock and GNOME Shell from grabbing Super+N
dconf write $DOCK/hot-keys false
for k in app-hotkey shift-app-hotkey ctrl-app-hotkey; do
    for i in $(seq 1 10); do dconf write $DOCK/$k-$i "@as []"; done
done
for i in $(seq 1 9); do
    dconf write /org/gnome/shell/keybindings/switch-to-application-$i "@as []"
done

# Workspaces: Super+N switches, Shift+Super+N moves the window
dconf write /org/gnome/mutter/dynamic-workspaces false
dconf write /org/gnome/desktop/wm/preferences/num-workspaces 4
for i in 1 2 3 4; do
    dconf write $WM/switch-to-workspace-$i "['<Super>$i']"
    dconf write $WM/move-to-workspace-$i "['<Shift><Super>$i']"
done
dconf write $WM/switch-to-workspace-left "['<Super>bracketleft']"
dconf write $WM/switch-to-workspace-right "['<Super>bracketright']"
dconf write $WM/move-to-workspace-left "['<Shift><Super>bracketleft']"
dconf write $WM/move-to-workspace-right "['<Shift><Super>bracketright']"
dconf write $WM/close "['<Super>w']"

# Launchers: browser, email, files, search, calculator
dconf write $MK/www "['<Shift><Super>Return']"
dconf write $MK/email "['<Shift><Super>e']"
dconf write $MK/home "['<Shift><Super>h']"
dconf write $MK/search "['<Shift><Super>s']"
dconf write $MK/calculator "['<Shift><Super>c']"
dconf write $MK/terminal "@as []"

# Alacritty on Super+Enter
C=$MK/custom-keybindings/custom0
dconf write $MK/custom-keybindings "['$C/']"
dconf write $C/name "'Launch Alacritty'"
dconf write $C/command "'alacritty'"
dconf write $C/binding "'<Super>Return'"

echo "Shortcuts applied. Log out and back in if they still misbehave."
