# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check that the production approval token file exists and its permissions
# Changes: none (metadata only; the secret value is not shown)
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' /root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
