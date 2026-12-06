cp -a /var/ossec/etc/ossec.conf \
  /var/ossec/etc/ossec.conf.bak.$(date +%Y%m%d-%H%M%S)

sed -i 's/<address>MANAGER_IP<\/address>/<address>192.168.0.220<\/address>/' \
  /var/ossec/etc/ossec.conf

grep -A 5 '<client>' /var/ossec/etc/ossec.conf
