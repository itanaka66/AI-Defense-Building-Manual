# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 2: Is FSS Supported?
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: JOURNAL FSS CAPABILITY AND KEY AUDIT ====="

echo
echo "--- 1. Systemd version ---"
systemd --version | head -3

echo
echo "--- 2. Installed journald.conf documentation ---"
if command -v col >/dev/null 2>&1; then
  MANPAGER=cat man journald.conf 2>/dev/null |
    col -b |
    grep -A12 -B4 -E '^[[:space:]]*Seal=|Forward Secure Sealing'
else
  echo "col command unavailable; checking compressed manual"
  zcat /usr/share/man/man5/journald.conf.5.gz 2>/dev/null |
    grep -A12 -B4 -E 'Seal=|Forward Secure Sealing' |
    head -60
fi

echo
echo "--- 3. Seal configuration in all journald config files ---"
grep -RInE '^[[:space:]]*Seal[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  /usr/lib/systemd/journald.conf.d \
  /lib/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 4. Existing FSS-related file metadata ---"
find /var/log /var/lib/systemd /etc/systemd \
  -maxdepth 4 -type f \
  \( -iname '*seal*' -o -iname '*fss*' -o -iname '*journal*key*' \) \
  -printf '%M %u:%g %s %p\n' 2>/dev/null |
  head -60

echo
echo "--- 5. Journal header metadata ---"
journalctl --header --no-pager 2>&1 | head -60

echo
echo "--- 6. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEYS_DISPLAYED=NO"
echo "KEY_CONTENT_READ=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
