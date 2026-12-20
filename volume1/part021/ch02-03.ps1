# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 2: Checking the Key on Windows
# Section: 2.1 The Key Files
# Run on: Windows
# Script 3 of chapter 2 in this part

$converted = ssh-keygen -i -m RFC4716 -f "$env:USERPROFILE\.ssh\rsa_public"; if ($LASTEXITCODE -eq 0) { [System.IO.File]::WriteAllText("$env:USERPROFILE\.ssh\rsa_public_openssh", $converted + [Environment]::NewLine, [System.Text.Encoding]::ASCII); ssh-keygen -lf "$env:USERPROFILE\.ssh\rsa_public_openssh" }
