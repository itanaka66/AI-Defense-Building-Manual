# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 2: Directories and the Run-As User
# Section: 2.1 Directory Layout
# Run on: VM 230 ai-defense-manager (root)
# Script 2 of chapter 2 in this part

install -d -m 0750 /opt/ai-defense-manager/{app/{api,core,agents,schemas,services,policies},config,data,logs,tests}
