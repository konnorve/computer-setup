# Computer setup

## macOS

Both profiles install Homebrew, WhatsApp and Miniforge, create [`analysis`](analysis.yaml) if missing, and **reset Dock pins on every run**.

**[Full](all.Brewfile)** includes Codex CLI, GitHub CLI (`gh`) and Tailscale.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/main.sh) && bash -c "$setup"
```

**[Lean](lean.Brewfile)** installs 1Password, Firefox, WhatsApp and Zoom.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/main.sh) && bash -c "$setup" -- lean
```

### After installation

On **lean**, skip steps marked **full**. You can use local analysis as soon as step 3 works.

1. **Unlock 1Password.** Keep a signed-in device or your Emergency Kit handy. Confirm your vaults have synced.

2. **Set up Firefox.** Add [1Password for Firefox](https://addons.mozilla.org/en-US/firefox/addon/1password-x-password-manager/). Make Firefox the default if you want login links to open there. Test autofill by signing in to your email or SSO account.

3. **Open a new Terminal window.** Check Homebrew and Conda. If `brew` is missing, follow Homebrew’s printed `shellenv` instructions.

   ```bash
   brew --version && conda --version
   ```

4. **Connect Tailscale (full).** Allow the system extension and VPN configuration. Sign in with the account you use on your other devices.

   In Tailscale, choose **Settings → CLI integration → Show me how → Install Now**. Skip the separate Homebrew formula. Check that `/usr/local/bin/tailscale` appears first.

   ```bash
   type -a tailscale && tailscale status
   ```

   Try a private service you use. If the Mac needs approval, continue with the other steps and retry after approval.

5. **Sign in to GitHub (full).** Confirm the active account before cloning private repositories. Check your [Git name and email](https://docs.github.com/en/get-started/git-basics/set-up-git) before your first commit.

   ```bash
   gh auth login --web && gh auth status
   ```

6. **Sign in to Codex (full).** Choose your ChatGPT account. This login is independent of GitHub.

   ```bash
   codex login && codex login status
   ```

7. **Check local analysis.** Start JupyterLab from your project folder, then run `import scanpy, xarray, zarr` in a notebook cell.

   ```bash
   conda activate analysis && jupyter lab
   ```

8. **Finish the desktop.** [Test Zoom](https://zoom.us/test) with your camera, microphone and screen sharing. On **full**, grant Rectangle Accessibility access, activate Office and sign in to Spotify.

### Dock

Pinned apps are Finder, Firefox, Calendar, System Settings, Terminal and Spotify (if installed).
Recent apps are hidden. Open apps, folders and Trash still appear.

Apply [only the Dock layout](dock.sh) with Firefox already installed.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/dock.sh) && bash -c "$setup"
```

To hide red badges, open Notifications, select each app and turn off **Badge application icon**.

```bash
open 'x-apple.systempreferences:com.apple.Notifications-Settings.extension'
```

## Ubuntu Desktop

Run [setup](ubuntu.sh) as your regular user in an **Ubuntu Desktop GNOME session** on x86-64 or ARM64. You'll need `sudo`, `curl` and Ubuntu's Universe repository. If needed, install curl with `sudo apt update && sudo apt install curl`.

Both profiles set up 1Password, Firefox, Zoom, Miniforge and a [WhatsApp Web](https://web.whatsapp.com/) launcher. They initialize Bash and Zsh and create the same [analysis environment](analysis.yaml) as macOS if it's missing. Switching to lean leaves existing apps in place.

**ARM64 Chromebooks** can run either command below without Snap, including after an earlier setup stopped at `sudo: snap: command not found`. Setup keeps existing Firefox installs or uses [Mozilla's APT package](https://support.mozilla.org/en-US/kb/manually-install-firefox-linux). It verifies and installs [1Password's ARM64 archive](https://support.1password.com/install-linux/) under `/opt/1Password`. Update this archive manually. Zoom and Spotify (full) use browser shortcuts when native apps are absent. [Spotify playback](https://support.spotify.com/us/article/web-player-help/) requires browser support for protected content.

**Every run resets Dock pins** to Files, Firefox, Calendar, Settings, Terminal and Spotify (if installed). Setup moves the Dock to the bottom, puts window buttons on the left, applies WhiteSur and swaps Ctrl and Super system-wide with keyd. It preserves a custom `/etc/keyd/default.conf` and backs up an existing `~/.config/gtk-4.0` once as `~/.config/gtk-4.0.before-WhiteSur`.

**Full** adds Codex CLI, GitHub CLI, Tailscale, Spotify, Inkscape, Kiwix, ImageMagick, `tree` and `wget`. Ubuntu uses LibreOffice for Office documents and GNOME's built-in window tiling in place of Rectangle.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/ubuntu.sh) && bash -c "$setup"
```

**Lean** installs the shared apps, analysis environment and desktop settings only.

```bash
setup=$(curl -fsSL https://raw.githubusercontent.com/konnorve/computer-setup/main/ubuntu.sh) && bash -c "$setup" -- lean
```

### After installation

1. **Log out and back in.** Check the Dock and keyboard. If the theme is incomplete, enable User Themes and Blur My Shell in Extension Manager. To undo the keyboard swap on a fresh setup, run `sudo systemctl disable --now keyd`.

2. **Unlock 1Password** and add [1Password for Firefox](https://addons.mozilla.org/en-US/firefox/addon/1password-x-password-manager/). Ubuntu's Firefox Snap needs a separate extension sign-in. See [1Password's browser integration guide](https://support.1password.com/connect-1password-browser-app/) for shared unlock. [Test Zoom](https://zoom.us/test).

3. **Check local analysis** in a new terminal. Setup checks that Scanpy, xarray, Zarr and JupyterLab import successfully.

   ```bash
   conda activate analysis && jupyter lab
   ```

4. **Connect Tailscale (full).**

   ```bash
   sudo tailscale up && tailscale status
   ```

5. **Sign in to GitHub (full)** and check the active account before cloning private repositories.

   ```bash
   gh auth login --web && gh auth status
   ```

6. **Sign in to Codex (full)** with your ChatGPT account. Sign in to Spotify separately.

   ```bash
   codex login && codex login status
   ```

## WhatsApp on Windows

Install [WhatsApp](https://apps.microsoft.com/detail/9nksqgp7f2nh) from the Microsoft Store in PowerShell.

```powershell
winget install --id 9NKSQGP7F2NH --source msstore
```

## Windows cleanup

Download the [script](cleanup_old_files.ps1) in PowerShell.

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/konnorve/computer-setup/main/cleanup_old_files.ps1 -OutFile .\cleanup_old_files.ps1
```

**Preview** empty subfolders and files last modified over a year ago
(`.tif`, `.tiff`, `.pos`, `.pos~`, `.json`, `.index`, `.txt`, `.zip`, `.png`, `.jpg`). Replace the example paths.

```powershell
.\cleanup_old_files.ps1 -Directories 'E:\Imaging', 'F:\OldData'
```

**Delete permanently** after reviewing the preview. This rescans the same paths and bypasses the Recycle Bin.

```powershell
.\cleanup_old_files.ps1 -Directories 'E:\Imaging', 'F:\OldData' -Delete
```
