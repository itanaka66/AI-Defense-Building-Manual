# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 1: Creating and Placing the Public Key
# Run on: VM 230
# Script 4 of chapter 1 in this part

printf '%s\n' 'c1nu5utIxnbQcyE6yY/CMvseSfW3C9YDUkqJ+BZK8hY=' > /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && chown root:ai-defense /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && chmod 0644 /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && stat -c '%n owner=%U:%G mode=%a type=%F size=%s' /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && sha256sum /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub
