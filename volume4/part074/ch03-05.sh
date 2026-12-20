# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 3: Finding and Deleting the Leftover PID Files
# Section: 3.4 Deleting the Seven PID Files
# Run on: VM 220
# Script 5 of chapter 3 in this part

set -eu

DIR=/var/ossec/var/run

FILES="
wazuh-apid_auth-1588.pid
wazuh-apid_auth-1589.pid
wazuh-apid_events-1595.pid
wazuh-apid_exec-1592.pid
wazuh-authd-1633.pid
wazuh-db-1649.pid
wazuh-db-1665.pid
"

echo "===== 1. PRE-DELETE VALIDATION ====="
for name in $FILES; do
    f="$DIR/$name"
    if [ ! -f "$f" ]; then
        echo "ABORT: expected file missing: $name"
        exit 1
    fi
done

echo "ALL_7_TARGETS_PRESENT"

echo
echo "===== 2. DELETE APPROVED PID FILES ONLY ====="
for name in $FILES; do
    rm -- "$DIR/$name"
    echo "DELETED: $name"
done

echo
echo "===== 3. VERIFY DELETION ====="
for name in $FILES; do
    if [ -e "$DIR/$name" ]; then
        echo "ERROR: STILL_EXISTS: $name"
        exit 1
    else
        echo "ABSENT: $name"
    fi
done

echo
echo "===== 4. VERIFY INDEXER PROCESS STILL EXISTS ====="
for pid in 1633 1649; do
    if [ -d "/proc/$pid" ]; then
        ps -p "$pid" -o pid=,stat=,comm=
    else
        echo "WARNING: PID $pid no longer exists"
    fi
done

echo
echo "===== CLEANUP COMPLETE ====="
