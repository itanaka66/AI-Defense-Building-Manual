# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 2: Deciding the Verification Targets
# Section: 2.2 Sorting by Header
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== VM230: ALL JOURNAL ARCHIVE FSS HEADER CLASSIFICATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

inspect_journal() {
    FILE="$1"
    HEADER="$(journalctl --header --file="$FILE" 2>&1)"
    STATE="$(printf '%s\n' "$HEADER" | awk -F': ' '/^State:/ {print $2; exit}')"
    FLAGS="$(printf '%s\n' "$HEADER" | awk -F': ' '/^Compatible flags:/ {print $2; exit}')"
    TAGS="$(printf '%s\n' "$HEADER" | awk -F': ' '/^Tag objects:/ {print $2; exit}')"

    printf 'FILE=%s\n' "$(basename "$FILE")"
    printf 'STATE=%s\n' "${STATE:-UNKNOWN}"
    printf 'FLAGS=%s\n' "${FLAGS:-UNKNOWN}"
    printf 'TAG_OBJECTS=%s\n' "${TAGS:-UNKNOWN}"
    echo
}

echo
echo "--- 1. Archived system journals ---"
while IFS= read -r -d '' FILE; do
    inspect_journal "$FILE"
done < <(find "$JDIR" -maxdepth 1 -type f -name 'system@*.journal' -print0 | sort -z)

echo "--- 2. Current system journal ---"
inspect_journal "$JDIR/system.journal"

echo "HEADER_CLASSIFICATION_ONLY=YES"
echo "JOURNAL_CONTENT_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
