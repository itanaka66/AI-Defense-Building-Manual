# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 5: Checking That the SOC Platform Is Running
# Section: 5.3 Wazuh API Response and Certificate
# Run on: security-core VM 220 (root)
# Script 4 of chapter 5 in this part

curl -k -sS \
  -o /dev/null \
  -w 'HTTP status: %{http_code}\nTLS verify result: %{ssl_verify_result}\nConnect time: %{time_connect}s\nTotal time: %{time_total}s\n' \
  https://127.0.0.1:55000/
