echo "===== TEST CT 110 ====="
pct status 110

echo "===== PRODUCTION CT 109 ====="
pct status 109

echo "===== BACKUP FILES ====="
pvesm list local --content backup
