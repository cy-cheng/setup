#!/bin/bash
# Network dispatcher scripts. Run as root: pkexec bash install.sh
set -euo pipefail
cd "$(dirname "$0")"
install -Dm755 95-eailab-vpn /etc/NetworkManager/dispatcher.d/95-eailab-vpn
echo done
