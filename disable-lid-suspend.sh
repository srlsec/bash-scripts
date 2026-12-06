
#!/bin/bash

set -e

CONFIG="/etc/systemd/logind.conf"

echo "======================================"
echo " Ubuntu 24.04 - Disable Lid Suspend"
echo "======================================"

if [[ $EUID -ne 0 ]]; then
    echo "Please run with sudo:"
    echo "sudo bash $0"
    exit 1
fi

# Backup existing configuration
cp "$CONFIG" "${CONFIG}.backup.$(date +%Y%m%d_%H%M%S)"

# Configure lid switch behavior
sed -i \
    -e '/^[#[:space:]]*HandleLidSwitch=/d' \
    -e '/^[#[:space:]]*HandleLidSwitchExternalPower=/d' \
    -e '/^[#[:space:]]*HandleLidSwitchDocked=/d' \
    "$CONFIG"

cat >> "$CONFIG" <<'EOF'

# Disable suspend when laptop lid is closed
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF

echo "[+] Lid close action configured: IGNORE"

# Restart systemd-logind
systemctl restart systemd-logind

echo "[+] systemd-logind restarted"
echo "[+] Configuration completed successfully"
echo "======================================"

