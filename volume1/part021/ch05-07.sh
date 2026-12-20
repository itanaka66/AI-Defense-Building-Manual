# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.3 The Configuration File
# Run on: VM 230
# Script 7 of chapter 5 in this part

chown root:root /etc/ssh/sshd_config.d/00-local-hardening.conf && chmod 600 /etc/ssh/sshd_config.d/00-local-hardening.conf && stat -c 'Owner=%U:%G Mode=%a' /etc/ssh/sshd_config.d/00-local-hardening.conf && sshd -t && echo "SSHD_CONFIG_SYNTAX_OK"
