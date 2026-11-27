#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
  echo "Run the Plasma installer from Konsole as your regular user." >&2
  exit 1
fi

for command_name in kwriteconfig6 kbuildsycoca6 qdbus6; do
  if ! command -v "${command_name}" >/dev/null 2>&1; then
    echo "Missing ${command_name}. See the KDE Plasma 6 requirements in README.md." >&2
    exit 1
  fi
done

if ! qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1; then
  echo "Open Konsole in a running KDE Plasma session and try again." >&2
  exit 1
fi

src_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
backup_root="${HOME}/.local/share/signal-ash/backups"
mkdir -p "${backup_root}"
backup_dir="$(mktemp -d "${backup_root}/$(date +%Y%m%d-%H%M%S).XXXXXX")"

mkdir -p "${HOME}/.local/share/plasma/look-and-feel" \
  "${HOME}/.local/share/plasma/desktoptheme" \
  "${HOME}/.local/share/plasma/wallpapers" \
  "${HOME}/.local/share/plasma/plasmoids" \
  "${HOME}/.local/share/color-schemes" \
  "${HOME}/.local/share/wallpapers" \
  "${HOME}/.local/share/konsole" \
  "${HOME}/.config/fastfetch" \
  "${HOME}/.config/signal-ash" \
  "${HOME}/.config/gtk-3.0" \
  "${HOME}/.config/gtk-4.0" \
  "${HOME}/.local/bin"

for file in kdeglobals plasmarc kwinrc kcminputrc ksplashrc kscreenlockerrc plasma-org.kde.plasma.desktop-appletsrc konsolerc; do
  if [[ -f "${HOME}/.config/${file}" ]]; then
    cp -a "${HOME}/.config/${file}" "${backup_dir}/${file}"
  fi
done

for file in \
  "${HOME}/.local/share/konsole/SignalAsh.profile" \
  "${HOME}/.local/share/konsole/SignalAsh.colorscheme" \
  "${HOME}/.config/fastfetch/config.jsonc" \
  "${HOME}/.config/signal-ash/terminal.zsh" \
  "${HOME}/.config/gtk-3.0/settings.ini" \
  "${HOME}/.config/gtk-3.0/gtk.css" \
  "${HOME}/.config/gtk-4.0/settings.ini" \
  "${HOME}/.config/gtk-4.0/gtk.css" \
  "${HOME}/.face" \
  "${HOME}/.face.icon" \
  "${HOME}/.zshrc"; do
  if [[ -f "${file}" ]]; then
    safe_name="${file#${HOME}/}"
    safe_name="${safe_name//\//__}"
    cp -a "${file}" "${backup_dir}/${safe_name}"
  fi
done

cp -a "${src_dir}/look-and-feel/com.signalash.desktop" "${HOME}/.local/share/plasma/look-and-feel/"
cp -a "${src_dir}/desktoptheme/SignalAsh" "${HOME}/.local/share/plasma/desktoptheme/"
cp -a "${src_dir}/wallpaper-plugin/com.signalash.snow" "${HOME}/.local/share/plasma/wallpapers/"
cp -a "${src_dir}/plasmoid/com.signalash.controller" "${HOME}/.local/share/plasma/plasmoids/"
cp -a "${src_dir}/color-schemes/SignalAsh.colors" "${HOME}/.local/share/color-schemes/"
cp -a "${src_dir}/wallpapers/SignalAsh" "${HOME}/.local/share/wallpapers/"
cp -a "${src_dir}/terminal/konsole/SignalAsh.profile" "${HOME}/.local/share/konsole/"
cp -a "${src_dir}/terminal/konsole/SignalAsh.colorscheme" "${HOME}/.local/share/konsole/"
cp -a "${src_dir}/terminal/fastfetch/config.jsonc" "${HOME}/.config/fastfetch/config.jsonc"
cp -a "${src_dir}/terminal/zsh/terminal.zsh" "${HOME}/.config/signal-ash/terminal.zsh"
cp -a "${src_dir}/apps/gtk-3.0/gtk.css" "${HOME}/.config/gtk-3.0/gtk.css"
cp -a "${src_dir}/apps/gtk-4.0/gtk.css" "${HOME}/.config/gtk-4.0/gtk.css"
cp -a "${src_dir}/assets/avatar/signal-ash-avatar.png" "${HOME}/.face"
cp -a "${src_dir}/assets/avatar/signal-ash-avatar.png" "${HOME}/.face.icon"
cp -a "${src_dir}/scripts/signal-ash-control" "${HOME}/.local/bin/signal-ash-control"
chmod 0755 "${HOME}/.local/bin/signal-ash-control"

plasma-apply-lookandfeel --apply com.signalash.desktop || true
plasma-apply-colorscheme SignalAsh || true
plasma-apply-desktoptheme SignalAsh || true

icon_theme=breeze-dark
for icon_dir in "${HOME}/.local/share/icons" "${HOME}/.icons" /usr/local/share/icons /usr/share/icons; do
  if [[ -f "${icon_dir}/Tela-dark/index.theme" ]]; then
    icon_theme=Tela-dark
    break
  fi
done

kwriteconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage com.signalash.desktop
kwriteconfig6 --file kdeglobals --group General --key ColorScheme SignalAsh
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
kwriteconfig6 --file kdeglobals --group Icons --key Theme "${icon_theme}"
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile SignalAsh.profile
kwriteconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-application-prefer-dark-theme true
kwriteconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-theme-name Breeze-Dark
kwriteconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-icon-theme-name "${icon_theme}"
kwriteconfig6 --file gtk-4.0/settings.ini --group Settings --key gtk-application-prefer-dark-theme true
kwriteconfig6 --file gtk-4.0/settings.ini --group Settings --key gtk-theme-name Breeze-Dark
kwriteconfig6 --file gtk-4.0/settings.ini --group Settings --key gtk-icon-theme-name "${icon_theme}"
kwriteconfig6 --file plasmarc --group Theme --key name SignalAsh
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme breeze_cursors
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Tiny
kwriteconfig6 --file ksplashrc --group KSplash --key Theme com.signalash.desktop
kbuildsycoca6 >/dev/null 2>&1 || true
if ! qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
  const widgetType = "com.signalash.controller";
  const desktopList = desktopsForActivity(currentActivity());
  let hasController = false;
  for (const desktop of desktopList) {
    desktop.wallpaperPlugin = "com.signalash.snow";
    for (const id of desktop.widgetIds) {
      const widget = desktop.widgetById(id);
      if (widget && widget.type === widgetType)
        hasController = true;
    }
  }
  const primary = desktopForScreen(0) || desktopList[0];
  if (primary && !hasController)
    primary.addWidget(widgetType);
' >/dev/null; then
  echo "Select Signal Ash — Living Snow and add Signal Ash Controller manually (see README.md)."
fi

touch "${HOME}/.zshrc"
if ! grep -Fq 'source "$HOME/.config/signal-ash/terminal.zsh"' "${HOME}/.zshrc"; then
  printf '\n[[ -r "$HOME/.config/signal-ash/terminal.zsh" ]] && source "$HOME/.config/signal-ash/terminal.zsh"\n' >> "${HOME}/.zshrc"
fi

echo "Signal Ash installed. Backup: ${backup_dir}"
