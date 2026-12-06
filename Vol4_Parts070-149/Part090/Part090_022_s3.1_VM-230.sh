echo "===== SERVICE USER ====="
systemctl show ai-defense-manager.service -p User -p Group --no-pager

echo
echo "===== SERVICE UNIT ENVIRONMENT REFERENCES ====="
systemctl cat ai-defense-manager.service | grep -E '^(User|Group|Environment|EnvironmentFile|ExecStart)=' \
  | sed -E 's/(PASSWORD|TOKEN|SECRET)=.*/\1=[HIDDEN]/'
