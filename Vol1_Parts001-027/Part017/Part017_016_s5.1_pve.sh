for id in 220 230; do
  echo "===== VM $id ====="
  qm status "$id"
  qm config "$id" | grep -E '^(onboot|startup):' || echo "onboot/startup not configured"
done
