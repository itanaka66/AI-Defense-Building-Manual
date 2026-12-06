curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | gpg --no-default-keyring \
       --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg \
       --import

chmod 644 /usr/share/keyrings/wazuh.gpg
