#!/bin/sh
# Installs the Caltrain Wi-Fi auto-connect worker + NetworkManager dispatcher hook.
# Run as root from the repo directory:   sudo sh install.sh
set -e

SRC="$(cd "$(dirname "$0")" && pwd)"

install -m 0755 -o root -g root "$SRC/caltrain-wifi"    /usr/local/bin/caltrain-wifi
install -m 0755 -o root -g root "$SRC/90-caltrain-wifi" /etc/NetworkManager/dispatcher.d/90-caltrain-wifi

echo "INSTALLED-OK"
echo "  worker:  /usr/local/bin/caltrain-wifi"
echo "  NM hook: /etc/NetworkManager/dispatcher.d/90-caltrain-wifi"
echo
echo "It now runs automatically on Wi-Fi connect. Watch it with:"
echo "  sudo tail -f /var/log/caltrain-wifi.log"
