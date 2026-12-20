# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 5: Examining the Alert Structure and Creating the Storage Table
# Section: 5.3 Creating the Storage Table
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 5 in this part

pct exec 109 -- runuser -u postgres -- env -u PGHOST -u PGHOSTADDR -u PGPORT -u PGDATABASE -u PGUSER -u PGSSLMODE -u PGSSLROOTCERT psql -X -v ON_ERROR_STOP=1 -d security_workbench <<'SQL'
BEGIN;

CREATE TABLE incident.alert_events (
    event_id         text PRIMARY KEY,
    event_timestamp  timestamptz NOT NULL,
    ingested_at      timestamptz NOT NULL DEFAULT now(),
    rule_id          integer NOT NULL,
    rule_level       smallint NOT NULL CHECK (rule_level BETWEEN 0 AND 16),
    rule_description text,
    agent_id         text,
    agent_name       text,
    manager_name     text,
    decoder_name     text,
    rule_groups      text[] NOT NULL DEFAULT ARRAY[]::text[],
    srcip            inet,
    srcport          integer CHECK (srcport BETWEEN 0 AND 65535),
    mitre            jsonb NOT NULL DEFAULT '{}'::jsonb
                     CHECK (jsonb_typeof(mitre) = 'object')
);

CREATE INDEX idx_alert_events_timestamp
    ON incident.alert_events (event_timestamp DESC);

CREATE INDEX idx_alert_events_level
    ON incident.alert_events (rule_level DESC);

CREATE INDEX idx_alert_events_rule
    ON incident.alert_events (rule_id);

CREATE INDEX idx_alert_events_srcip
    ON incident.alert_events (srcip);

REVOKE ALL ON incident.alert_events FROM PUBLIC;
GRANT INSERT ON incident.alert_events TO wazuh_collector;

COMMIT;

SELECT
    has_table_privilege('wazuh_collector',
                        'incident.alert_events', 'INSERT') AS can_insert,
    has_table_privilege('wazuh_collector',
                        'incident.alert_events', 'SELECT') AS can_select,
    has_table_privilege('wazuh_collector',
                        'incident.alert_events', 'UPDATE') AS can_update,
    has_table_privilege('wazuh_collector',
                        'incident.alert_events', 'DELETE') AS can_delete;
SQL
