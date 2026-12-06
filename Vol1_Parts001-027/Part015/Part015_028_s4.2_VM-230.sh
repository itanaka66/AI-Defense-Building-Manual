sftp -i /root/.ssh/ai-defense-transfer -o IdentitiesOnly=yes -o BatchMode=yes ai-defense-transfer@192.168.0.220 <<'SFTP'
get /incoming/relay-ca.crt /root/relay-ca.crt
get /incoming/relay-api.token /root/relay-api.token
bye
SFTP
