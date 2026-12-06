echo "===== ALERTS CONFIGURATION ====="
grep -n -A25 -B5 '<alerts>' /var/ossec/etc/ossec.conf

echo
echo "===== ROTATION OPTIONS ====="
grep -nE 'rotate_interval|max_output_size' \
  /var/ossec/etc/ossec.conf
