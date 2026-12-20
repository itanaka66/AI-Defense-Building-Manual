# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 1: What the Isolated Environment Needs
# Section: 1.1 Where Rules Are Loaded From
# Run on: VM 220
# Script 1 of chapter 1 in this part

set -u

echo "===== VM220: ISOLATED RULE VALIDATION PREFLIGHT ====="

echo
echo "--- 1. Wazuh directory layout ---"
for p in \
  /var/ossec \
  /var/ossec/etc \
  /var/ossec/etc/rules \
  /var/ossec/etc/decoders \
  /var/ossec/ruleset \
  /var/ossec/ruleset/rules \
  /var/ossec/ruleset/decoders \
  /var/ossec/bin
do
  if [ -e "$p" ]; then
    stat -c '%F %U:%G %a %n' "$p"
  else
    echo "MISSING: $p"
  fi
done

echo
echo "--- 2. Main configuration ruleset references ---"
grep -nE '<ruleset>|<rule_dir>|<decoder_dir>|<rule_exclude>|<decoder_exclude>' \
  /var/ossec/etc/ossec.conf || true

echo
echo "--- 3. Ruleset size and file counts ---"
du -sh /var/ossec/etc /var/ossec/ruleset 2>/dev/null
find /var/ossec/ruleset/rules -maxdepth 1 -type f | wc -l
find /var/ossec/ruleset/decoders -maxdepth 1 -type f | wc -l

echo
echo "--- 4. Candidate and production file hashes ---"
sha256sum \
  /var/ossec/etc/rules/local_rules.xml \
  /tmp/local_rules.xml.candidate-20261124

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
