#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

sudo apt-get update
sudo apt-get install -y ca-certificates curl gettext git gpg imagemagick inkscape \
  libglib2.0-dev-bin libreoffice make tree wget gnome-shell-extension-manager
sudo apt-get install -y gnome-shell-extension-user-theme || \
  echo "Install User Themes in Extension Manager."

# Swap Super and Ctrl for macOS-style shortcuts.
if ! apt-cache show keyd >/dev/null 2>&1; then
  sudo apt-get install -y software-properties-common
  sudo add-apt-repository -y ppa:keyd-team/ppa
  sudo apt-get update
fi
sudo apt-get install -y keyd
sudo tee /etc/keyd/default.conf >/dev/null <<'KEYD'
[ids]
*

[main]
leftmeta = leftcontrol
leftcontrol = leftmeta
rightmeta = rightcontrol
rightcontrol = rightmeta
KEYD
sudo systemctl enable --now keyd

sudo snap install --classic code
sudo snap install firefox
sudo snap install spotify
sudo snap install notion-desktop
sudo snap install zoom-client

curl -fsSL https://downloads.1password.com/linux/debian/amd64/stable/1password-latest.deb -o "$tmp/1password.deb"
sudo apt-get install -y "$tmp/1password.deb"
curl -fsSL https://tailscale.com/install.sh -o "$tmp/tailscale.sh"
sh "$tmp/tailscale.sh"

# Install themes from disposable clones, leaving any local checkouts alone.
cd "$tmp"
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git
(cd WhiteSur-gtk-theme && ./install.sh --libadwaita)
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git
(cd WhiteSur-icon-theme && ./install.sh)
git clone --depth=1 https://github.com/aunetx/blur-my-shell.git
make -C blur-my-shell user-install

gsettings set org.gnome.desktop.interface gtk-theme WhiteSur-Dark
gsettings set org.gnome.desktop.interface icon-theme WhiteSur-dark
gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com || true
gsettings set org.gnome.shell.extensions.user-theme name WhiteSur-Dark || true
gnome-extensions enable blur-my-shell@aunetx || true

echo "Log out and back in, then run sudo tailscale up."
echo "If needed, enable User Themes and Blur My Shell in Extension Manager."
