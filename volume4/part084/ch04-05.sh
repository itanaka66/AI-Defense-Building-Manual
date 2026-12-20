# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 4: Whether the Failures Are Fixed in Place
# Section: 4.2 Storage Records
# Run on: VM 230
# Script 5 of chapter 4 in this part

echo "===== SCSI / BLOCK I/O ERROR HISTORY ====="

journalctl -k --no-pager -o short-iso |
grep -Ei \
'scsi.*(error|fail|timeout|reset)|sd[a-z].*(error|fail|timeout|reset)|I/O error|Buffer I/O|blk_update_request|blk_mq|DID_ERROR|DID_TIME_OUT|hostbyte|sense key|medium error|hardware error|rejecting I/O|timing out command|device offline|device not ready' |
tail -200

echo
echo "===== CURRENT SCSI ERROR COUNTERS ====="
printf 'ioerr_cnt='
cat /sys/block/sda/device/ioerr_cnt
printf 'iorequest_cnt='
cat /sys/block/sda/device/iorequest_cnt

echo
echo "===== ERROR HISTORY CHECK COMPLETE ====="
