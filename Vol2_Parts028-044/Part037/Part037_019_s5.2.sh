pct restore 110 local:backup/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst \
  --storage local-lvm \
  --unique 1 \
  --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual \
  --start 0
