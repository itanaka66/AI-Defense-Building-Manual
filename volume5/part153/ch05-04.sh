# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 5: SSH Settings
# Section: 5.2 SSH Restrictions for the Dedicated Account Only
# Run on: LXC401
# Script 4 of chapter 5 in this part

sed -i '/^    PermitUserEnvironment no$/d' /etc/ssh/sshd_config
