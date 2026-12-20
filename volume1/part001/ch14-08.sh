# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.9 Setting the Manager Address
# Run on: inside LXC 103 (root@lxc-prometheus)
# Script 8 of chapter 14 in this part

cp -a /var/ossec/etc/ossec.conf \
  /var/ossec/etc/ossec.conf.bak.$(date +%Y%m%d-%H%M%S)

sed -i 's/<address>MANAGER_IP<\/address>/<address>192.168.0.220<\/address>/' \
  /var/ossec/etc/ossec.conf

grep -A 5 '<client>' /var/ossec/etc/ossec.conf
