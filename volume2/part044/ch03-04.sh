# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 3: Comparing with Production
# Section: 3.4 Schema Definitions
# Run on: pve
# Script 4 of chapter 3 in this part

for DB in agent_db agent_memory aiagent aipmo cerebrum easywrider movie nfaipmo novel orchivio postgres security_workbench tester vector_db winfilemgr writer writers; do
    echo
    echo "===== DATABASE: $DB ====="

    for CT in 109 310; do
        echo -n "CT${CT}: "

        pct exec "$CT" -- runuser -u postgres -- \
            pg_dump --schema-only --dbname="$DB" 2>/dev/null |
            sed '/^\\restrict /d; /^\\unrestrict /d' |
            sha256sum
    done
done
