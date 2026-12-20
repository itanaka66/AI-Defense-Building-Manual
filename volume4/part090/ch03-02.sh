# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.1 Creating the Settings File
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== SERVICE USER ====="
systemctl show ai-defense-manager.service -p User -p Group --no-pager

echo
echo "===== SERVICE UNIT ENVIRONMENT REFERENCES ====="
systemctl cat ai-defense-manager.service | grep -E '^(User|Group|Environment|EnvironmentFile|ExecStart)=' \
  | sed -E 's/(PASSWORD|TOKEN|SECRET)=.*/\1=[HIDDEN]/'
