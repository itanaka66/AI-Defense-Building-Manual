echo "===== NODE EXPORTER VERSION ====="
/usr/bin/prometheus-node-exporter --version

echo "===== TEXTFILE COLLECTOR OPTION ====="
/usr/bin/prometheus-node-exporter --help 2>&1 | grep -A3 -B2 textfile

echo "===== PROMETHEUS DATA DIRECTORY ====="
find /var/lib/prometheus -maxdepth 3 -printf '%M %u:%g %p\n'
