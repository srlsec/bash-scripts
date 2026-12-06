
#!/bin/bash

# AMD Radeon (AMDGPU) Driver Manager
# For Zorin OS 18 / Ubuntu 24.04

set -e

CONFIG="/etc/modprobe.d/blacklist-amdgpu.conf"
BACKUP="/etc/modprobe.d/blacklist-amdgpu.conf.backup"

if [[ $EUID -ne 0 ]]; then
    echo "Please run with sudo."
    exit 1
fi

disable_amdgpu() {
    echo "=================================="
    echo " AMD Radeon Driver Disable"
    echo "=================================="

    echo "WARNING: Disabling AMDGPU may cause a black screen."
    echo "Do not continue if AMD is your only graphics adapter."
    read -r -p "Type YES to continue: " confirm

    if [[ "$confirm" != "YES" ]]; then
        echo "Operation cancelled."
        exit 0
    fi

    if [[ -f "$CONFIG" ]]; then
        echo "Configuration already exists: $CONFIG"
        exit 1
    fi

    if [[ -f "$BACKUP" ]]; then
        echo "Backup already exists. Resolve it before continuing."
        exit 1
    fi

    cat > "$CONFIG" <<'EOF'
blacklist amdgpu
install amdgpu /bin/false
EOF

    echo "Updating initramfs..."
    update-initramfs -u -k all

    echo
    echo "AMD Radeon amdgpu driver blacklisted."
    echo "Restart your computer to apply."
}

restore_amdgpu() {
    echo "Restoring AMDGPU driver..."

    if [[ -f "$CONFIG" ]]; then
        rm -f "$CONFIG"
    fi

    if [[ -f "$BACKUP" ]]; then
        mv "$BACKUP" "$CONFIG"
    fi

    update-initramfs -u -k all

    echo "AMDGPU blacklist removed/restored."
    echo "Restart your computer."
}

case "${1:-}" in
    disable)
        disable_amdgpu
        ;;
    restore)
        restore_amdgpu
        ;;
    status)
        if [[ -f "$CONFIG" ]]; then
            echo "AMDGPU blacklist configuration exists:"
            cat "$CONFIG"
        else
            echo "No AMDGPU blacklist configuration found."
        fi
        ;;
    *)
        echo "Usage: $0 {disable|restore|status}"
        exit 1
        ;;
esac

