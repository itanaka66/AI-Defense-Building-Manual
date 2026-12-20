# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 4: The Structure of an Actual Rotation
# Section: 4.4 Compressed Archives and the Read Position
# Run on: security-core VM 220 (root)
# Script 5 of chapter 4 in this part

echo "=== ROTATED JSON ARCHIVES ==="
find /var/ossec/logs/alerts -type f \
  -name 'ossec-alerts-*.json*' \
  -printf '%i | %s bytes | %u:%g | %m | %p\n' \
  | sort

echo
echo "=== GZIP ARCHIVE VALIDATION ==="
for f in /var/ossec/logs/alerts/*/*/*.json.gz; do
    [ -f "$f" ] || continue
    if gzip -t "$f"; then
        echo "GZIP OK: $f"
    else
        echo "GZIP ERROR: $f"
    fi
done

echo
echo "=== COLLECTOR STATE METADATA ==="
stat -c '%n | owner=%U:%G | mode=%a | size=%s | modify=%y' \
  /var/lib/wazuh-collector/state.json
