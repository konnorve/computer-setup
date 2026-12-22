#!/usr/bin/env bash
set -euo pipefail

profile=${1:-all}
if (( $# > 1 )) || [[ $profile != all && $profile != lean ]]; then
  echo "Usage: ubuntu.sh [all|lean]" >&2
  exit 1
fi
if (( EUID == 0 )) || [[ ${XDG_CURRENT_DESKTOP:-} != *GNOME* ||
    -z ${DBUS_SESSION_BUS_ADDRESS:-} ]] || ! grep -qx 'ID=ubuntu' /etc/os-release; then
  echo "Run as your normal user from a terminal in Ubuntu Desktop's GNOME session." >&2
  exit 1
fi

arch=$(dpkg --print-architecture)
case "$arch" in
  amd64) cpu=x86_64 ;;
  arm64) cpu=aarch64 ;;
  *) echo "Unsupported Ubuntu architecture: $arch" >&2; exit 1 ;;
esac

repo=https://raw.githubusercontent.com/konnorve/computer-setup/main
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download() { curl -fsSL --retry 3 "$1" -o "$tmp/$2"; }

launcher() {
  local app dir
  for app in "$@"; do
    for dir in "${XDG_DATA_HOME:-$HOME/.local/share}" /usr/local/share /usr/share /var/lib/snapd/desktop \
        "$HOME/.local/share/flatpak/exports/share" /var/lib/flatpak/exports/share; do
      if [[ -f "$dir/applications/$app.desktop" ]]; then
        echo "$app.desktop"
        return
      fi
    done
  done
  return 1
}

# ARM Chromebooks may ship without Snap. Use Mozilla's native package if needed.
web_app() {
  local dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  mkdir -p "$dir"
  if [[ ! -e "$dir/$1-web.desktop" ]]; then
    cat > "$dir/$1-web.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=$2 (Web)
Exec=xdg-open $3
Icon=$1
Categories=Network;
DESKTOP
  fi
}

sudo apt-get update
sudo apt-get install -y ca-certificates curl git gnome-calendar gpg gpg-agent xdg-utils zsh
web_app whatsapp WhatsApp https://web.whatsapp.com/

if [[ $arch == arm64 ]]; then
  if ! launcher firefox firefox_firefox org.mozilla.firefox firefox-esr >/dev/null; then
    if ! grep -Eqs '^(deb |URIs:).*https://packages\.mozilla\.org/apt' \
        /etc/apt/sources.list /etc/apt/sources.list.d/*.{list,sources}; then
      download https://packages.mozilla.org/apt/repo-signing-key.gpg mozilla.asc
      gpg --homedir "$tmp" --batch --import "$tmp/mozilla.asc"
      gpg --homedir "$tmp" --export 35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3 > "$tmp/mozilla.gpg"
      test -s "$tmp/mozilla.gpg"
      sudo install -Dm644 "$tmp/mozilla.gpg" /etc/apt/keyrings/firefox-mozilla.gpg
      sudo tee /etc/apt/sources.list.d/firefox-mozilla.sources >/dev/null <<'MOZILLA'
Types: deb
URIs: https://packages.mozilla.org/apt
Suites: mozilla
Components: main
Signed-By: /etc/apt/keyrings/firefox-mozilla.gpg
MOZILLA
    fi
    # Ubuntu's firefox package is a transitional installer for the Snap.
    sudo tee /etc/apt/preferences.d/firefox-mozilla >/dev/null <<'FIREFOX'
Package: firefox
Pin: origin packages.mozilla.org
Pin-Priority: 1000

Package: firefox
Pin: release o=Ubuntu
Pin-Priority: -1
FIREFOX
    sudo apt-get update
    sudo apt-get install -y firefox
  fi

  if ! command -v 1password >/dev/null; then
    url=https://downloads.1password.com/linux/tar/stable/aarch64/1password-latest.tar.gz
    download "$url" 1password.tar.gz
    download "$url.sig" 1password.sig
    download https://downloads.1password.com/linux/keys/1password.asc 1password.asc
    gpg --homedir "$tmp" --batch --import "$tmp/1password.asc"
    gpg --homedir "$tmp" --batch --assert-signer 3FEF9748469ADBE15DA7CA80AC2D62742012EA22 \
      --verify "$tmp/1password.sig" "$tmp/1password.tar.gz"
    sudo mkdir -p /opt/1Password
    sudo tar --no-same-owner -xf "$tmp/1password.tar.gz" -C /opt/1Password --strip-components=1
    sudo /opt/1Password/after-install.sh
  fi
  if ! launcher Zoom zoom zoom-client_zoom-client us.zoom.Zoom >/dev/null; then
    web_app zoom Zoom https://app.zoom.us/wc
  fi
else
  sudo apt-get install -y snapd
  if ! command -v firefox >/dev/null && ! snap list firefox >/dev/null 2>&1; then
    sudo snap install firefox
  fi
  if ! command -v 1password >/dev/null; then
    download https://downloads.1password.com/linux/debian/amd64/stable/1password-latest.deb 1password.deb
    sudo apt-get install -y "$tmp/1password.deb"
  fi
  if ! command -v zoom >/dev/null && ! snap list zoom-client >/dev/null 2>&1; then
    download https://zoom.us/client/latest/zoom_amd64.deb zoom_amd64.deb
    sudo apt-get install -y libopengl0 "$tmp/zoom_amd64.deb"
  fi
fi

if [[ $profile == all ]]; then
  # GitHub's apt repository keeps gh current with GitHub's API.
  if ! grep -Eqs '^(deb |URIs:).*https://cli\.github\.com/packages' \
      /etc/apt/sources.list /etc/apt/sources.list.d/*.{list,sources}; then
    key=/etc/apt/keyrings/githubcli-archive-keyring.gpg
    download https://cli.github.com/packages/githubcli-archive-keyring.gpg gh.gpg
    sudo install -Dm644 "$tmp/gh.gpg" "$key"
    echo "deb [arch=$arch signed-by=$key] https://cli.github.com/packages stable main" |
      sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    sudo apt-get update
  fi
  sudo apt-get install -y gh imagemagick inkscape kiwix libreoffice tree wget
  if [[ $arch == arm64 ]]; then
    if ! launcher spotify spotify_spotify com.spotify.Client >/dev/null; then
      web_app spotify Spotify https://open.spotify.com/
    fi
  elif ! snap list spotify >/dev/null 2>&1 && ! command -v spotify >/dev/null; then
    sudo snap install spotify
  fi
  if ! command -v tailscale >/dev/null; then
    download https://tailscale.com/install.sh tailscale.sh
    sh "$tmp/tailscale.sh"
  fi
  if ! command -v codex >/dev/null && [[ ! -x "$HOME/.local/bin/codex" ]]; then
    download https://chatgpt.com/codex/install.sh codex.sh
    CODEX_NON_INTERACTIVE=1 sh "$tmp/codex.sh"
  fi
fi

# Share analysis.yaml with macOS. Keep existing environments intact.
miniforge="$HOME/miniforge3"
if [[ ! -x "$miniforge/bin/conda" ]]; then
  download "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-$cpu.sh" miniforge.sh
  bash "$tmp/miniforge.sh" -b -p "$miniforge"
fi
"$miniforge/bin/conda" init zsh bash
analysis="$miniforge/envs/analysis"
if [[ ! -d "$analysis" ]]; then
  download "$repo/analysis.yaml" analysis.yaml
  "$miniforge/bin/mamba" create -y --file "$tmp/analysis.yaml" --prefix "$analysis"
fi
if [[ ! -x "$analysis/bin/python" ]] ||
    ! "$analysis/bin/python" -I -c 'import scanpy, xarray, zarr, jupyterlab'; then
  echo "Check $analysis against analysis.yaml. Setup won't replace an existing environment." >&2
  exit 1
fi

# Resolve desktop IDs before replacing any pins. Ubuntu ships different terminals.
apps=()
pin() {
  local id
  if ! id=$(launcher "$@"); then
    echo "Missing launcher for $1. Dock unchanged." >&2
    exit 1
  fi
  apps+=("'$id'")
}
pin org.gnome.Nautilus
pin firefox firefox_firefox org.mozilla.firefox firefox-esr
pin org.gnome.Calendar
pin org.gnome.Settings gnome-control-center
pin org.gnome.Ptyxis org.gnome.Terminal org.gnome.Console
if spotify=$(launcher spotify spotify_spotify com.spotify.Client spotify-web); then
  apps+=("'$spotify'")
fi
(IFS=,; gsettings set org.gnome.shell favorite-apps "[${apps[*]}]")
dock=org.gnome.shell.extensions.dash-to-dock
if gsettings list-schemas | grep -Fx "$dock" >/dev/null; then
  gsettings set "$dock" dock-position BOTTOM
  gsettings set "$dock" extend-height false
fi
gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'

# Swap Super and Ctrl system-wide, preserving any custom keyd configuration.
if ! apt-cache show keyd >/dev/null 2>&1; then
  sudo apt-get install -y software-properties-common
  sudo add-apt-repository -y ppa:keyd-team/ppa
  sudo apt-get update
fi
sudo apt-get install -y keyd
cat > "$tmp/default.conf" <<'KEYD'
[ids]
*

[main]
leftmeta = leftcontrol
leftcontrol = leftmeta
rightmeta = rightcontrol
rightcontrol = rightmeta
KEYD
if ! sudo test -e /etc/keyd/default.conf; then
  sudo install -Dm644 "$tmp/default.conf" /etc/keyd/default.conf
fi
if sudo cmp -s "$tmp/default.conf" /etc/keyd/default.conf; then
  sudo systemctl enable keyd
  sudo systemctl restart keyd
else
  echo "Kept existing /etc/keyd/default.conf. Check your Ctrl and Super mappings." >&2
fi

# Ubuntu 24.04 bundles User Themes. Newer versions provide a separate package.
user_themes=gnome-shell-extension-user-theme
if ! apt-cache show "$user_themes" >/dev/null 2>&1; then
  user_themes=gnome-shell-extensions
fi
sudo apt-get install -y gettext libglib2.0-dev-bin libxml2-utils make sassc \
  gnome-shell-extension-manager "$user_themes"
cd "$tmp"
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git
if [[ -d "$HOME/.config/gtk-4.0" && ! -e "$HOME/.config/gtk-4.0.before-WhiteSur" ]]; then
  cp -a "$HOME/.config/gtk-4.0" "$HOME/.config/gtk-4.0.before-WhiteSur"
fi
(cd WhiteSur-gtk-theme && ./install.sh --libadwaita)
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git
(cd WhiteSur-icon-theme && ./install.sh)
git clone --depth=1 https://github.com/aunetx/blur-my-shell.git
make -C blur-my-shell user-install

gsettings set org.gnome.desktop.interface gtk-theme WhiteSur-Dark
gsettings set org.gnome.desktop.interface icon-theme WhiteSur-dark
gsettings set org.gnome.shell.extensions.user-theme name WhiteSur-Dark
gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com ||
  echo "Enable User Themes in Extension Manager after signing back in."
gnome-extensions enable blur-my-shell@aunetx ||
  echo "Enable Blur My Shell in Extension Manager after signing back in."

echo "Log out and back in, then run: conda activate analysis"
if [[ $profile == all ]]; then
  echo "Connect with sudo tailscale up, gh auth login --web and codex login."
fi
