# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.3 IPv6
# Run on: PVE host
# Script 8 of chapter 3 in this part

pct exec 401 -- curl -g -6 -sk -o /dev/null -w 'IPv6 HTTPS HTTP %{http_code}\n' --connect-timeout 5 'https://[2404:7a80:1f27:9900:be24:11ff:fe37:5bf4]/'
