#!/bin/sh
# Removes the Caltrain Wi-Fi auto-connect worker + NetworkManager dispatcher hook.
# Run as root:   sudo sh uninstall.sh
set -e

rm -f /usr/local/bin/caltrain-wifi
rm -f /etc/NetworkManager/dispatcher.d/90-caltrain-wifi

echo "UNINSTALLED (log left at /var/log/caltrain-wifi.log; remove it manually if you like)"
