# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the expected arguments of the recovery service call to six
# Changes: working copy in /var/tmp only

sed -i '94i\            "recovery-operator",' /var/tmp/test_recovery_api_principal.py
