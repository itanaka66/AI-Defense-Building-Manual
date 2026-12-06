cd /opt/ai-defense-manager || exit 1

PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m app.cli.api_tokens issue \
  --name ai-defense-approval-operator \
  --scopes approve \
  --expires-in-days 90 \
  --output /root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
