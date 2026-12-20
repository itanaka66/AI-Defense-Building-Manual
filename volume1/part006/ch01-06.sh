# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 1: Guaranteeing No Duplicates
# Section: 1.4 Testing a Duplicate Insert on a Temporary Table
# Run on: LXC 109 postgresql (root)
# Script 6 of chapter 1 in this part

sudo -u postgres psql -X -v ON_ERROR_STOP=1 -P pager=off -d security_workbench <<'SQL'
BEGIN;

CREATE TEMP TABLE collector_duplicate_test (
    event_id text PRIMARY KEY
);

SELECT format(
    'GRANT USAGE ON SCHEMA %I TO wazuh_collector',
    nspname
)
FROM pg_namespace
WHERE oid = pg_my_temp_schema()
\gexec

GRANT INSERT ON collector_duplicate_test TO wazuh_collector;

SET ROLE wazuh_collector;

DO $$
BEGIN
    INSERT INTO collector_duplicate_test (event_id)
    VALUES ('duplicate-test-325');

    BEGIN
        INSERT INTO collector_duplicate_test (event_id)
        VALUES ('duplicate-test-325');

        RAISE EXCEPTION 'FAIL: duplicate was accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS: duplicate rejected with unique_violation';
    END;
END;
$$;

RESET ROLE;

SELECT
    COUNT(*) AS inserted_rows,
    COUNT(DISTINCT event_id) AS unique_event_ids
FROM collector_duplicate_test;

ROLLBACK;
SQL
