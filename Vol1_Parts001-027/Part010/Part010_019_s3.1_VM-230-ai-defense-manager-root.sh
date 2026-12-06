if [ -f /var/run/reboot-required ]; then cat /var/run/reboot-required; else echo "REBOOT_NOT_REQUIRED"; fi
