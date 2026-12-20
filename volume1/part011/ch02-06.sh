# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 2: Directories and the Run-As User
# Section: 2.2 A Dedicated Run-As User
# Run on: VM 230 ai-defense-manager (root)
# Script 6 of chapter 2 in this part

useradd --system --user-group --home-dir /opt/ai-defense-manager --no-create-home --shell /usr/sbin/nologin ai-defense
