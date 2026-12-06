getent passwd ai-defense-transfer || echo "TRANSFER_USER_REMOVED"; getent group ai-defense-transfer || echo "TRANSFER_GROUP_REMOVED"; ls -ld /srv/ai-defense-transfer 2>&1
