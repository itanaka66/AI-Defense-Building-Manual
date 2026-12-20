# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.2 Creating the Dedicated Service User
# Run on: security-core VM 220 (root)
# Script 2 of chapter 7 in this part

useradd --system \
  --no-create-home \
  --home-dir /nonexistent \
  --shell /usr/sbin/nologin \
  wazuh-collector
