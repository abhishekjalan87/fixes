#!/usr/bin/env bash
# setup-grafana-apt.sh
# Adds/refreshes Grafana APT repo keyring & list on Debian/Ubuntu.

set -euo pipefail

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script supports Debian/Ubuntu (apt) systems only." >&2
  exit 1
fi

KEYRING="/usr/share/keyrings/grafana.gpg"
LIST="/etc/apt/sources.list.d/grafana.list"

# Ensure sudo is cached (prompts once if needed)
sudo -v

# Refresh keyring
sudo rm -f "$KEYRING"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee "$KEYRING" >/dev/null
else
  wget -qO- https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee "$KEYRING" >/dev/null
fi
sudo chmod 644 "$KEYRING"

# Repo list
echo "deb [signed-by=$KEYRING] https://apt.grafana.com stable main" | sudo tee "$LIST" >/dev/null

echo "✅ Grafana APT source configured."
echo "Next: sudo apt-get update && sudo apt-get install grafana"
