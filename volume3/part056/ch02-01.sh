# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 2: Accounts, Credentials and the DB
# Section: 2.1 Local Account Privileges
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: LOCAL ACCOUNT PRIVILEGE AUDIT ====="

echo
echo "--- 1. Interactive account identity ---"
id aidefense
getent passwd aidefense
passwd -S aidefense

echo
echo "--- 2. Service account identity ---"
id ai-defense
getent passwd ai-defense
passwd -S ai-defense

echo
echo "--- 3. Administrative groups ---"
getent group sudo
getent group adm
getent group docker
getent group lxd

echo
echo "--- 4. Sudo privileges for aidefense ---"
sudo -n -l -U aidefense 2>&1

echo
echo "--- 5. Sudoers configuration references ---"
grep -RInE 'aidefense|ai-defense|ALL[[:space:]]*=' \
    /etc/sudoers /etc/sudoers.d \
    2>/dev/null | sed -E 's/(NOPASSWD:|PASSWD:)/[SUDO_TAG]/g'

echo
echo "--- 6. Relevant running processes ---"
ps -eo user,pid,ppid,comm --sort=user \
    | grep -E '^(USER|root|aidefense|ai-defense)'

echo
echo "--- 7. AI Defense service account isolation ---"
systemctl show ai-defense-manager.service \
    -p User -p Group -p SupplementaryGroups \
    -p NoNewPrivileges -p CapabilityBoundingSet \
    -p AmbientCapabilities -p ProtectSystem \
    -p ProtectHome -p PrivateTmp -p PrivateDevices

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "SSH_PRIVATE_KEYS_READ=NO"
