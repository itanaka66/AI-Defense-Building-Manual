$key="$env:USERPROFILE\.ssh\rsa_private_openssh"; if (Test-Path $key) { Get-Item $key | Select-Object Name,Length; ssh-keygen -lf $key } else { Write-Host "秘密鍵ファイルがまだありません: $key" }
