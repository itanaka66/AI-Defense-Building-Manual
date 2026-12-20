# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.6 Creating a Report and Converting It to JSON
# Run on: VM 230
# Script 11 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== SECURITY REPORT TEST FIXTURES ====="
sed -n '1,260p' tests/test_security_report_agent.py
