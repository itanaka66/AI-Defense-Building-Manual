# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 1: A Dedicated Test Key Pair
# Run on: LXC401
# Script 2 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && grep -n '^INSPECT_PRIVATE_KEY_FILE = ' firewall-executor-test && test "$(grep -c '^INSPECT_PRIVATE_KEY_FILE = ' firewall-executor-test)" -eq 1 && cp -a firewall-executor-test firewall-executor-test.pre-test-signing-key && sed -i 's|^INSPECT_PRIVATE_KEY_FILE = "/etc/firewall-executor/inspect-ed25519.pem"$|INSPECT_PRIVATE_KEY_FILE = "/etc/firewall-executor-test/inspect-ed25519.pem"|' firewall-executor-test && grep -n '^INSPECT_PRIVATE_KEY_FILE = ' firewall-executor-test && python3 -m py_compile firewall-executor-test
