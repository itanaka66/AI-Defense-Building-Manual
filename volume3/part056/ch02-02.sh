# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 2: Accounts, Credentials and the DB
# Section: 2.2 Protection of Credentials
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== VM230: SERVICE CREDENTIAL PERMISSION AUDIT ====="

echo
echo "--- 1. Service credential configuration ---"
systemctl show ai-defense-manager.service \
    -p LoadCredential \
    -p LoadCredentialEncrypted \
    -p EnvironmentFiles

echo
echo "--- 2. Credential directory metadata ---"
for DIR in \
    /etc/ai-defense-manager \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$DIR" ]; then
        stat -c '%A %a %U:%G %n' "$DIR"
        namei -l "$DIR"
    else
        echo "NOT_FOUND=$DIR"
    fi
done

echo
echo "--- 3. Credential file metadata only ---"
for DIR in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -d "$DIR" ]; then
        find "$DIR" -maxdepth 1 -type f \
            -printf '%M %u:%g %s bytes %f\n'
    fi
done

echo
echo "--- 4. Access checks as service account ---"
for PATH_TO_CHECK in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$PATH_TO_CHECK" ]; then
        runuser -u aidefense -- test -r "$PATH_TO_CHECK"
        echo "AIDEFENSE_READ_ACCESS $PATH_TO_CHECK=$?"
    fi
done

echo
echo "--- 5. Access checks as service identity ---"
for PATH_TO_CHECK in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$PATH_TO_CHECK" ]; then
        runuser -u ai-defense -- test -r "$PATH_TO_CHECK"
        echo "AI_DEFENSE_READ_ACCESS $PATH_TO_CHECK=$?"
    fi
done

echo
echo "--- 6. Service executable and application permissions ---"
namei -l /opt/ai-defense-manager/venv/bin/uvicorn
namei -l /opt/ai-defense-manager/app/services/ai_analysis.py

echo
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
