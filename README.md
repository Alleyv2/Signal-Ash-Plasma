# Signal Ash

A post-punk winter theme for KDE Plasma 6. Five snowy scenes, animated wallpaper, a matching terminal, and an optional SDDM login screen.

![Signal Ash desktop with Konsole and the scene controller](screenshots/desktop.jpg)

## Install

You need a running **Plasma 6** session on Linux with Qt 6 Multimedia, Qt WebSockets and Plasma5Support. Open Konsole in Plasma. On Arch Linux, install any missing packages first:

```bash
sudo pacman -S --needed git qt6-tools qt6-multimedia-ffmpeg qt6-websockets plasma5support noto-fonts
```

```bash
git clone https://github.com/Alleyv2/Signal-Ash-Plasma.git
cd Signal-Ash-Plasma
./setup.sh
```

You can also use **Code → Download ZIP**, extract it, and run `bash setup.sh` in the extracted folder.

The installer applies the Plasma and application colors, Konsole, Fastfetch, Zsh, GTK styles and account avatar. It prints a backup path. Log out and back in once to refresh the theme. Fastfetch, Zsh and Tela Dark icons are optional.

If Plasma skips the wallpaper or the widget, right-click the desktop, choose **Configure Desktop and Wallpaper → Wallpaper Type → Signal Ash — Living Snow**, then use **Enter Edit Mode → Add Widgets** to add **Signal Ash Controller**. Use the dots to switch scenes.

## SDDM login screen

If your system already uses **SDDM with the Qt 6 greeter**, run `bash setup.sh --sddm-only`. It asks for administrator access. Use `bash setup.sh --with-sddm` to install both parts in one run. If another login theme is still selected, choose **Signal Ash** in System Settings → **Login Screen (SDDM)**.

<table>
  <tr>
    <td width="50%"><img src="screenshots/sddm-01.jpg" alt="SDDM — Winter street"></td>
    <td width="50%"><img src="screenshots/sddm-02.jpg" alt="SDDM — Gallery courtyard"></td>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/sddm-03.jpg" alt="SDDM — Frozen river"></td>
    <td width="50%"><img src="screenshots/sddm-04.jpg" alt="SDDM — Night courtyard"></td>
  </tr>
</table>

## Optional music

The theme works silently after install. Add your own MP3 or get the original tracks from the [music guide](THIRD_PARTY_LICENSES.md).

## Remove

Run `bash uninstall.sh` from Plasma to remove the user theme and return to Breeze Dark. Your backed-up settings are in `~/.local/share/signal-ash/backups/` if you want to restore them. Choose your previous greeter in **Login Screen (SDDM)** to switch the login screen back.
