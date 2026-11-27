#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
usage() {
  cat <<'EOF'
Signal Ash installer

Usage: ./setup.sh [option]

  No option     Install the Plasma desktop theme as the current user
  --user-only   Same as running with no option
  --with-sddm   Install Plasma and the SDDM login theme
  --sddm-only   Install only the SDDM login theme
  -h, --help    Show this help
EOF
}

install_greeter() {
  if (( EUID == 0 )); then
    bash "${root_dir}/install-sddm.sh"
  elif command -v sudo >/dev/null 2>&1; then
    sudo bash "${root_dir}/install-sddm.sh"
  elif command -v pkexec >/dev/null 2>&1; then
    pkexec /usr/bin/bash "${root_dir}/install-sddm.sh"
  else
    echo "SDDM installation needs pkexec or sudo." >&2
    exit 1
  fi
}

if (( $# > 1 )); then
  usage >&2
  exit 2
fi

case "${1:-}" in
  ""|--user-only)
    bash "${root_dir}/install.sh"
    ;;
  --with-sddm)
    bash "${root_dir}/install.sh"
    install_greeter
    ;;
  --sddm-only)
    install_greeter
    ;;
  -h|--help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

echo
echo "Signal Ash is installed. Log out and back in to refresh the theme."
