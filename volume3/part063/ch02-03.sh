# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 2: Checking and Registering pve's Host Key
# Section: 2.3 Registering in known_hosts
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== VM230: REGISTER VERIFIED PVE SSH HOST KEY ====="

EXPECTED="SHA256:fK1KIJ/SzYtX7qbjGn1siW1vV2zIdpv9HdsR28wCFWA"
KNOWN_HOSTS="/root/.ssh/known_hosts"

KEY_LINE="$(ssh-keyscan -T 5 -t ed25519 192.168.0.240 2>/dev/null |
    awk '$2 == "ssh-ed25519" {print; exit}')"

if [ -z "$KEY_LINE" ]; then
    echo "HOST_KEY_FETCH=FAIL"
    exit 1
fi

ACTUAL="$(printf '%s\n' "$KEY_LINE" | ssh-keygen -lf - | awk '{print $2}')"

if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "HOST_KEY_MATCH=FAIL"
    exit 1
fi

install -d -m 700 -o root -g root /root/.ssh
touch "$KNOWN_HOSTS"
chmod 600 "$KNOWN_HOSTS"

if ssh-keygen -F 192.168.0.240 -f "$KNOWN_HOSTS" >/dev/null 2>&1; then
    echo "EXISTING_ENTRY=PRESENT"
else
    printf '%s\n' "$KEY_LINE" >> "$KNOWN_HOSTS"
    echo "HOST_KEY_REGISTERED=YES"
fi

echo
echo "--- Registration verification ---"
ssh-keygen -F 192.168.0.240 -f "$KNOWN_HOSTS" |
    ssh-keygen -lf -

echo
stat -c '%A %a %U:%G %n' /root/.ssh "$KNOWN_HOSTS"

echo
echo "HOST_KEY_CONTENT_DISPLAYED=NO"
echo "SSH_AUTHENTICATION_ATTEMPTED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
