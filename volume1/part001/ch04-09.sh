# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.5 Creating the VM
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 4 in this part

qm create 220 \
  --name security-core \
  --machine q35 \
  --bios ovmf \
  --ostype l26 \
  --cpu host \
  --sockets 1 \
  --cores 8 \
  --memory 16384 \
  --balloon 0 \
  --scsihw virtio-scsi-single \
  --net0 virtio,bridge=vmbr0 \
  --net1 virtio,bridge=vmbr1 \
  --agent enabled=1 \
  --onboot 1
