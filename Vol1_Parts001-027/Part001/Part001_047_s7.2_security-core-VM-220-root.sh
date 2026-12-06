mkdir -p /root/wazuh-install
chmod 700 /root/wazuh-install
cd /root/wazuh-install

curl -fSLO https://packages.wazuh.com/4.14/wazuh-install.sh
chmod 700 wazuh-install.sh

ls -lh wazuh-install.sh
sha256sum wazuh-install.sh
head -n 5 wazuh-install.sh
