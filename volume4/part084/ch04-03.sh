# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 4: Whether the Failures Are Fixed in Place
# Section: 4.2 Storage Records
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== JOURNAL STORAGE FILESYSTEM ====="
findmnt -T /var/log/journal -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== BLOCK DEVICE INFORMATION ====="
lsblk -o NAME,TYPE,FSTYPE,SIZE,RO,MOUNTPOINTS

echo
echo "===== EXT4 KERNEL EVENTS ====="
journalctl -k \
  --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso |
grep -Ei 'EXT4-fs|I/O error|Buffer I/O|blk_update_request|nvme|ata.*error|reset|corrupt|journal abort' |
tail -120

echo
echo "===== FILESYSTEM DIAGNOSTICS COMPLETE ====="
