# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.1 Configuration Files on Disk
# Run on: VM 220
# Script 6 of chapter 3 in this part

grep -nE 'authc:|authentication_backend|http_authenticator|type:|order:|http_enabled|transport_enabled|roles_key|userbase|usersearch|username_attribute|backend' /etc/wazuh-indexer/opensearch-security/config.yml
