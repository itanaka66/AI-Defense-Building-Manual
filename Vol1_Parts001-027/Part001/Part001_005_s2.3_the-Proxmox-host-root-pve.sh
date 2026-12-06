for id in 113 114 119 120 121 123 208 209; do
  echo "===== LXC $id ====="
  pct config "$id" 2>/dev/null
done
