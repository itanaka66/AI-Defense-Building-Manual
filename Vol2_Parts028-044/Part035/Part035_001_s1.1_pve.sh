pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
promtool --version

echo
echo "===== RULE TEST HELP ====="
promtool test rules --help
'
