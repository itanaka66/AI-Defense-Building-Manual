echo "===== HOST TIMEZONE ====="
timedatectl show -p Timezone -p LocalRTC -p NTPSynchronized

echo
echo "===== DAILY 03:00 SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 03:00:00'
