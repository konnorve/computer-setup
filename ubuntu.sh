#!/usr/bin/env bash
set -euo pipefail

profile=${1:-all}
if (( $# > 1 )) || [[ $profile != all && $profile != lean ]]; then
  echo "Usage: ubuntu.sh [all|lean]" >&2
  exit 1
fi
if (( EUID == 0 )) || [[ $(uname -m) != x86_64 || ${XDG_CURRENT_DESKTOP:-} != *GNOME* ||
    -z ${DBUS_SESSION_BUS_ADDRESS:-} ]] || ! grep -qx 'ID=ubuntu' /etc/os-release; then
  echo "Run as your normal user in a GNOME terminal on x86-64 Ubuntu Desktop." >&2
  exit 1
fi

repo=https://raw.githubusercontent.com/konnorve/computer-setup/main
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download() { curl -fsSL --retry 3 "$1" -o "$tmp/$2"; }

# Use the same profiles as the Mac Brewfiles. Both need Calendar for the Dock.
sudo apt-get update
sudo apt-get install -y ca-certificates curl git gnome-calendar snapd zsh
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

if [[ $profile == all ]]; then
  # GitHub's apt repository keeps gh current with GitHub's API.
  if ! grep -Eqs '^(deb |URIs:).*https://cli\.github\.com/packages' \
      /etc/apt/sources.list /etc/apt/sources.list.d/*.{list,sources}; then
    key=/etc/apt/keyrings/githubcli-archive-keyring.gpg
    download https://cli.github.com/packages/githubcli-archive-keyring.gpg gh.gpg
    sudo install -Dm644 "$tmp/gh.gpg" "$key"
    echo "deb [arch=amd64 signed-by=$key] https://cli.github.com/packages stable main" |
      sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    sudo apt-get update
  fi
  sudo apt-get install -y gh imagemagick inkscape kiwix libreoffice tree wget
  if ! snap list spotify >/dev/null 2>&1 && ! command -v spotify >/dev/null; then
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
  download https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh miniforge.sh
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
launcher() {
  local app dir
  for app in "$@"; do
    for dir in "$HOME/.local/share" /usr/local/share /usr/share /var/lib/snapd/desktop; do
      if [[ -f "$dir/applications/$app.desktop" ]]; then
        echo "$app.desktop"
        return
      fi
    done
  done
  return 1
}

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
pin firefox firefox_firefox
pin org.gnome.Calendar
pin org.gnome.Settings gnome-control-center
pin org.gnome.Ptyxis org.gnome.Terminal org.gnome.Console
if spotify=$(launcher spotify spotify_spotify com.spotify.Client); then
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
