pct exec 109 -- bash -c '
diff -u \
  /usr/local/sbin/postgresql-wazuh-filter.py \
  /tmp/postgresql-wazuh-filter-integrated.py || true
'
