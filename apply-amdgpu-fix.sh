#!/usr/bin/env bash
set -euo pipefail

if (( EUID != 0 )); then
    echo 'Run with sudo.' >&2
    exit 1
fi

GRUB=/etc/default/grub
[[ -f "$GRUB" ]]
if [[ $(grep -c '^GRUB_CMDLINE_LINUX_DEFAULT=' "$GRUB" || true) != 1 ]]; then
    echo 'Expected exactly one GRUB_CMDLINE_LINUX_DEFAULT line.' >&2
    exit 1
fi
backup=$(mktemp /etc/default/grub.before-amdgpu.XXXXXX)
cp -p -- "$GRUB" "$backup"
sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet amdgpu.runpm=0"/' "$GRUB"
if ! update-grub; then
    cp -p -- "$backup" "$GRUB"
    echo 'GRUB update failed; original settings restored. Check update-grub before rebooting.' >&2
    exit 1
fi
echo "Fix applied. Backup: $backup"
echo 'Restart manually using: sudo reboot'
