# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.5 Adding the Detection Rules
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 5 in this part

qm guest exec 220 -- bash -c '
cat >> /var/ossec/etc/rules/local_rules.xml <<'"'"'EOF'"'"'

<group name="local,postgresql,">

  <rule id="100100" level="0">
    <decoded_as>json</decoded_as>
    <description>PostgreSQL sanitized JSON event base rule</description>
  </rule>

  <rule id="100101" level="8">
    <if_sid>100100</if_sid>
    <field name="event">^POSTGRESQL_AUTH_FAILURE$</field>
    <description>PostgreSQL authentication failure detected</description>
    <group>authentication_failed,postgresql,</group>
  </rule>

  <rule id="100102" level="10">
    <if_sid>100100</if_sid>
    <field name="event">^POSTGRESQL_FATAL$</field>
    <description>PostgreSQL FATAL event detected</description>
    <group>postgresql,fatal,</group>
  </rule>

  <rule id="100103" level="7">
    <if_sid>100100</if_sid>
    <field name="event">^POSTGRESQL_ERROR$</field>
    <description>PostgreSQL ERROR event detected</description>
    <group>postgresql,error,</group>
  </rule>

  <rule id="100104" level="4">
    <if_sid>100100</if_sid>
    <field name="event">^POSTGRESQL_WARNING$</field>
    <description>PostgreSQL WARNING event detected</description>
    <group>postgresql,warning,</group>
  </rule>

  <rule id="100105" level="12">
    <if_sid>100100</if_sid>
    <field name="event">^POSTGRESQL_PANIC$</field>
    <description>PostgreSQL PANIC event detected</description>
    <group>postgresql,critical,</group>
  </rule>

</group>
EOF

echo "===== POSTGRESQL RULES ADDED ====="
tail -n 65 /var/ossec/etc/rules/local_rules.xml
'
