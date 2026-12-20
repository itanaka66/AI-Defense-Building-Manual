# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 10 — Chapter 1: Creating the AI Defense Manager (VM 230)
# Section: 1.2 Creating and Starting the VM
# Run on: Proxmox host pve (root)
# Script 6 of chapter 1 in this part

qm create 230 --name ai-defense-manager --ostype l26 --memory 8192 --cores 4 --cpu host --machine q35 --scsihw virtio-scsi-single --scsi0 local-lvm:100,discard=on,iothread=1 --ide2 local:iso/ubuntu-24.04.5-live-server-amd64.iso,media=cdrom --boot 'order=scsi0;ide2' --net0 virtio,bridge=vmbr0 --agent enabled=1
