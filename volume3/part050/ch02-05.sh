# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 2: Fixing VM 230's Address
# Section: 2.4 Creating the Configuration File
# Run on: VM 230
# Script 5 of chapter 2 in this part

echo "===== VM230: STATIC IPv4 CONFIGURATION PREPARATION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/netplan-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo
echo "--- Backup original configuration ---"
cp -a /etc/netplan/50-cloud-init.yaml "$BACKUP_DIR/50-cloud-init.yaml"
sha256sum /etc/netplan/50-cloud-init.yaml "$BACKUP_DIR/50-cloud-init.yaml"

echo
echo "--- Write static IPv4 configuration ---"
cat > /tmp/50-cloud-init.yaml.new <<'YAML'
network:
  version: 2
  ethernets:
    enp6s18:
      dhcp4: false
      dhcp6: false
      accept-ra: true
      addresses:
        - 192.168.0.221/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
        addresses:
          - 192.168.0.1
          - 2404:1a8:7f01:a::3
          - 2404:1a8:7f01:b::3
        search:
          - iptvf.jp
YAML

install -o root -g root -m 600 \
  /tmp/50-cloud-init.yaml.new \
  /etc/netplan/50-cloud-init.yaml

echo
echo "--- New configuration ---"
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Netplan parse validation ---"
netplan get

echo
echo "--- Netplan generation validation ---"
netplan generate
echo "NETPLAN_GENERATE_EXIT=$?"

echo
echo "--- Backup location ---"
echo "$BACKUP_DIR"

echo
echo "NETWORK_APPLIED=NO"
echo "INTERFACE_RESTARTED=NO"
