# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 2: Checking the Key on Windows
# Section: 2.3 Saving and Converting the Public Key
# Run on: Windows
# Script 6 of chapter 2 in this part

$src="$env:USERPROFILE\.ssh\rsa_private_derived_ssh2.pub"; $dst="$env:USERPROFILE\.ssh\rsa_private_derived.pub"; if (Test-Path $src) { $key=ssh-keygen -i -m RFC4716 -f $src; if ($LASTEXITCODE -eq 0) { [System.IO.File]::WriteAllText($dst,$key+[Environment]::NewLine,[System.Text.Encoding]::ASCII); ssh-keygen -lf $dst } } else { Write-Host "Public key file not found: $src" }
