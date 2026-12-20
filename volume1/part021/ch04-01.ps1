# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 4: Logging In with the Public Key
# Section: 4.1 Exporting the Private Key in OpenSSH Format
# Run on: Windows
# Script 1 of chapter 4 in this part

$key="$env:USERPROFILE\.ssh\rsa_private_openssh"; if (Test-Path $key) { Get-Item $key | Select-Object Name,Length; ssh-keygen -lf $key } else { Write-Host "Private key file does not exist yet: $key" }
