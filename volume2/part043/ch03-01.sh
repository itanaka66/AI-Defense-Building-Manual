# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 3: Mounting After Waiting for TrueNAS
# Section: 3.1 Placing the Wait Script and Service
# Run on: pve
# Script 1 of chapter 3 in this part

BACKUP_DIR="/root/nfs-config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "===== BACKUP EXISTING CONFIGURATION ====="
for f in \
  /etc/systemd/system/mnt-pve-backup.mount \
  /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf \
  /etc/systemd/system/truenas-nfs-ready.service \
  /usr/local/sbin/truenas-nfs-ready.sh
do
  if [ -e "$f" ]; then
    cp -a --parents "$f" "$BACKUP_DIR/"
    echo "BACKED_UP: $f"
  else
    echo "NOT_EXISTED: $f"
  fi
done
echo "BACKUP_DIR=$BACKUP_DIR"

echo
echo "===== INSTALL READINESS SCRIPT ====="
cat > /usr/local/sbin/truenas-nfs-ready.sh <<'EOF'
#!/bin/bash

TRUENAS_IP="192.168.0.254"
VMID="100"
TIMEOUT_SECONDS=900
INTERVAL_SECONDS=5
DEADLINE=$(( $(date +%s) + TIMEOUT_SECONDS ))

echo "Waiting for TrueNAS VM ${VMID} and NFSv3 readiness."

while [ "$(date +%s)" -lt "$DEADLINE" ]; do
    VM_STATUS="$(qm status "$VMID" 2>/dev/null)"

    if [[ "$VM_STATUS" == *"status: running"* ]]; then
        echo "TrueNAS VM ${VMID} is running."

        if timeout 5 rpcinfo -t "$TRUENAS_IP" 100005 3 >/dev/null 2>&1 &&
           timeout 5 rpcinfo -t "$TRUENAS_IP" 100003 3 >/dev/null 2>&1; then
            echo "TrueNAS NFSv3 mountd and NFS RPC are ready."
            exit 0
        fi

        echo "NFSv3 RPC services are not ready yet."
    else
        echo "Waiting for TrueNAS VM ${VMID}: ${VM_STATUS:-status unavailable}"
    fi

    sleep "$INTERVAL_SECONDS"
done

echo "ERROR: TrueNAS/NFSv3 readiness timeout after ${TIMEOUT_SECONDS}s." >&2
exit 1
EOF
chmod 0755 /usr/local/sbin/truenas-nfs-ready.sh

echo
echo "===== INSTALL SYSTEMD READINESS SERVICE ====="
cat > /etc/systemd/system/truenas-nfs-ready.service <<'EOF'
[Unit]
Description=Wait for TrueNAS VM and NFSv3 readiness
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/truenas-nfs-ready.sh
TimeoutStartSec=16min
EOF

echo
echo "===== INSTALL NFS MOUNT DEPENDENCY ====="
mkdir -p /etc/systemd/system/mnt-pve-backup.mount.d
cat > /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf <<'EOF'
[Unit]
Requires=truenas-nfs-ready.service
After=truenas-nfs-ready.service
EOF

echo
echo "===== SCRIPT SYNTAX CHECK ====="
bash -n /usr/local/sbin/truenas-nfs-ready.sh
echo "BASH_SYNTAX_EXIT=$?"

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "===== VERIFY SYSTEMD UNIT FILES ====="
systemd-analyze verify \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount

echo
echo "===== VERIFY MOUNT DEPENDENCIES ====="
systemctl show mnt-pve-backup.mount -p Requires -p After -p Wants
systemctl show truenas-nfs-ready.service -p Type -p TimeoutStartUSec -p ExecStart

echo
echo "===== VERIFY INSTALLED FILES ====="
ls -l \
  /usr/local/sbin/truenas-nfs-ready.sh \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf
