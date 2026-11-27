#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Run this installer as root." >&2
  exit 1
fi

if ! command -v sddm-greeter-qt6 >/dev/null 2>&1 &&
   ! { command -v sddm-greeter >/dev/null 2>&1 && ldd "$(command -v sddm-greeter)" 2>/dev/null | grep -E 'libQt6(Core|Qml)' >/dev/null; }; then
  echo "Install the Qt 6 build of SDDM before adding the login theme." >&2
  exit 1
fi

src_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
theme_dir=/usr/share/sddm/themes/SignalAsh
config_file=/etc/sddm.conf.d/20-signal-ash.conf
backup_root=/var/lib/sddm/signal-ash-backups

install -d -m 0755 "${backup_root}" "${theme_dir}" /etc/sddm.conf.d
backup_dir="$(mktemp -d "${backup_root}/$(date +%Y%m%d-%H%M%S).XXXXXX")"

if [[ -f /etc/sddm.conf ]]; then
  cp -a /etc/sddm.conf "${backup_dir}/sddm.conf"
fi
if [[ -f "${config_file}" ]]; then
  cp -a "${config_file}" "${backup_dir}/"
fi

cp -a "${src_dir}/sddm/SignalAsh/." "${theme_dir}/"
install -m 0644 "${src_dir}/sddm/20-signal-ash.conf" "${config_file}"
chown -R root:root "${theme_dir}"
find "${theme_dir}" -type d -exec chmod 0755 {} +
find "${theme_dir}" -type f -exec chmod 0644 {} +

echo "Signal Ash SDDM installed. Backup: ${backup_dir}"
