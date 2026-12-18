#!/bin/bash
# Installs this repo's config on Omarchy without touching Omarchy-managed
# config (hypr, omarchy, alacritty, nvim, ...). Safe to re-run.
#
#   ./install-omarchy.sh --dry-run   show what would happen
#   ./install-omarchy.sh             do it
#
# Anything already in the way is moved to <name>.bak.<timestamp>, never deleted.
set -euo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

run() {
    if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi
}

# link SRC DEST: symlink DEST -> SRC, backing up whatever is at DEST first.
link() {
    local src="$1" dest="$2"
    if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
        echo "ok      $dest (already linked)"
        return
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "backup  $dest -> $dest.bak.$STAMP"
        run mv "$dest" "$dest.bak.$STAMP"
    fi
    echo "link    $dest -> $src"
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
}

if ! command -v pacman >/dev/null 2>&1; then
    echo "This installer is intended for Arch/Omarchy systems with pacman."
    exit 1
fi

# --needed: skips packages that are already installed
run sudo pacman -S --needed fish


# fish: conf.d snippet is sourced alongside any existing config.fish
link "$DIR/.config/fish/config.fish" "$XDG_CONFIG_HOME/fish/conf.d/myconf.fish"
# link each function separately so functions from plugins (fisher etc.) survive
for f in "$DIR"/.config/fish/functions/*.fish; do
    link "$f" "$XDG_CONFIG_HOME/fish/functions/$(basename "$f")"
done

echo
echo "Done. Default shell, Hyprland, alacritty and nvim were left untouched."
