# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 2: Checking the Key on Windows
# Section: 2.1 The Key Files
# Run on: Windows
# Script 1 of chapter 2 in this part

Get-ChildItem "$env:USERPROFILE\.ssh" -Force | Select-Object Name, Length
