#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  SUDO=""
else
  SUDO="sudo"
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "ERROR: This script supports Linux hosts only."
  exit 1
fi

if [[ ! -f /etc/os-release ]]; then
  echo "ERROR: /etc/os-release was not found."
  exit 1
fi

source /etc/os-release
if [[ "${ID:-}" != "ubuntu" && "${ID_LIKE:-}" != *"ubuntu"* ]]; then
  echo "ERROR: This script is intended for Ubuntu."
  exit 1
fi

echo "=== Installing Tailscale ==="
${SUDO} apt-get update
${SUDO} apt-get install -y curl

curl -fsSL https://tailscale.com/install.sh | ${SUDO} sh

${SUDO} systemctl enable --now tailscaled

echo "=== Tailscale installed ==="
echo "Run 'sudo tailscale up' to authenticate this host."
