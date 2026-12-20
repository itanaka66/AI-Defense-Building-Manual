# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.2 Obtaining the Ubuntu Server 24.04.5 LTS ISO
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 4 in this part

cd /var/lib/vz/template/iso

wget https://releases.ubuntu.com/24.04/SHA256SUMS

sha256sum -c --ignore-missing SHA256SUMS
