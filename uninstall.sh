#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
  echo "Run the Plasma uninstaller as your regular user." >&2
  exit 1
fi

src_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
  const containers = desktops().concat(panels());
  for (const container of containers) {
    if (container.wallpaperPlugin === "com.signalash.snow")
      container.wallpaperPlugin = "org.kde.image";
    for (const id of container.widgetIds) {
      const widget = container.widgetById(id);
      if (widget && widget.type === "com.signalash.controller")
        widget.remove();
    }
  }
' >/dev/null; then
  echo "Open Konsole in a running KDE Plasma session and try again." >&2
  exit 1
fi

rm -rf -- \
  "${HOME}/.local/share/plasma/look-and-feel/com.signalash.desktop" \
  "${HOME}/.local/share/plasma/desktoptheme/SignalAsh" \
  "${HOME}/.local/share/plasma/wallpapers/com.signalash.snow" \
  "${HOME}/.local/share/plasma/plasmoids/com.signalash.controller" \
  "${HOME}/.local/share/wallpapers/SignalAsh"
rm -f -- "${HOME}/.local/share/color-schemes/SignalAsh.colors"
rm -f -- \
  "${HOME}/.local/share/konsole/SignalAsh.profile" \
  "${HOME}/.local/share/konsole/SignalAsh.colorscheme" \
  "${HOME}/.config/signal-ash/terminal.zsh" \
  "${HOME}/.local/bin/signal-ash-control"

if [[ -f "${HOME}/.zshrc" ]]; then
  sed -i '/signal-ash\/terminal\.zsh/d' "${HOME}/.zshrc"
fi

for pair in \
  "${HOME}/.config/fastfetch/config.jsonc|${src_dir}/terminal/fastfetch/config.jsonc" \
  "${HOME}/.config/gtk-3.0/gtk.css|${src_dir}/apps/gtk-3.0/gtk.css" \
  "${HOME}/.config/gtk-4.0/gtk.css|${src_dir}/apps/gtk-4.0/gtk.css"; do
  installed="${pair%%|*}"
  packaged="${pair#*|}"
  if [[ -f "${installed}" && -f "${packaged}" ]] && cmp -s "${installed}" "${packaged}"; then
    rm -f -- "${installed}"
  fi
done

if [[ "$(kreadconfig6 --file konsolerc --group 'Desktop Entry' --key DefaultProfile 2>/dev/null || true)" == "SignalAsh.profile" ]]; then
  kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile FALLBACK/
fi

plasma-apply-lookandfeel --apply org.kde.breezedark.desktop || true
plasma-apply-colorscheme BreezeDark || true
plasma-apply-desktoptheme breeze-dark || true

kwriteconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-theme-name Breeze-Dark
kwriteconfig6 --file gtk-4.0/settings.ini --group Settings --key gtk-theme-name Breeze-Dark

echo "Signal Ash removed. Existing backups remain in ~/.local/share/signal-ash/backups/."
