echo "===== RELAY ROUTES AND HEALTH FUNCTIONS ====="
grep -nE '(^@app|@.*route|def health|def metrics|health|metrics|prometheus|8765)' \
  /opt/ai-defense-relay/relay.py
