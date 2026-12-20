# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 2: Checking the Key on Windows
# Section: 2.1 The Key Files
# Run on: Windows
# Script 2 of chapter 2 in this part

Get-Content "$env:USERPROFILE\.ssh\rsa_public" -TotalCount 1
