echo "===== VM230: API CLIENT TOKEN ISSUE ====="

aidm-api-token issue \
  --name ai-defense-client \
  --scopes read,analyze \
  --expires-in-days 30 \
  --output /root/ai-defense-client.token

echo
echo "===== TOKEN FILE PERMISSION CHECK ====="
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s PATH=%n' /root/ai-defense-client.token

echo
echo "===== TOKEN VALUE DISPLAY ====="
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "TOKEN_VALUE_LOGGED=NO"
