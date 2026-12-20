# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 2: Journal Settings and Retention
# Section: 2.1 The Current Settings
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: JOURNALD EFFECTIVE CONFIGURATION AUDIT ====="

echo
echo "--- 1. Journald configuration files ---"
find /etc/systemd/journald.conf.d /usr/lib/systemd/journald.conf.d \
  -maxdepth 1 -type f -printf '%p\n' 2>/dev/null | sort

echo
echo "--- 2. Main configuration ---"
sed -n '1,220p' /etc/systemd/journald.conf

echo
echo "--- 3. Drop-in configurations ---"
for f in /etc/systemd/journald.conf.d/*.conf \
         /usr/lib/systemd/journald.conf.d/*.conf; do
  [ -f "$f" ] || continue
  echo "### $f"
  sed -n '1,180p' "$f"
done

echo
echo "--- 4. Compiled defaults ---"
systemd-analyze cat-config systemd/journald.conf

echo
echo "--- 5. Runtime journald properties ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p MemoryCurrent \
  -p TasksCurrent \
  -p FragmentPath

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
