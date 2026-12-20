# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.2 Checking the Contents of security_workbench
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 1 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    '\''security_workbench'\'' AS role,
    has_schema_privilege(
        '\''security_workbench'\'',
        '\''public'\'',
        '\''USAGE'\''
    ) AS public_usage,
    has_schema_privilege(
        '\''security_workbench'\'',
        '\''public'\'',
        '\''CREATE'\''
    ) AS public_create,
    '\''postgres'\'' AS admin_role,
    has_schema_privilege(
        '\''postgres'\'',
        '\''public'\'',
        '\''CREATE'\''
    ) AS postgres_create;
"
'
