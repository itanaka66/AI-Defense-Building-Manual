# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 2: Checking and Registering pve's Host Key
# Section: 2.1 Viewing the Fingerprint on the Console
# Run on: pve
# Script 1 of chapter 2 in this part

echo "===== PVE: SSH HOST KEY FINGERPRINTS ====="

echo
echo "--- ED25519 host key ---"
if [ -f /etc/ssh/ssh_host_ed25519_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
else
    echo "ED25519_HOST_KEY=ABSENT"
fi

echo
echo "--- RSA host key ---"
if [ -f /etc/ssh/ssh_host_rsa_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_rsa_key.pub
else
    echo "RSA_HOST_KEY=ABSENT"
fi

echo
echo "--- ECDSA host key ---"
if [ -f /etc/ssh/ssh_host_ecdsa_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_ecdsa_key.pub
else
    echo "ECDSA_HOST_KEY=ABSENT"
fi

echo
echo "PRIVATE_HOST_KEY_DISPLAYED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
