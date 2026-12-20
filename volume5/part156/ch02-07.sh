# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 156 — Chapter 2: Building the Module
# Section: 2.5 Returning the Actual Block Expiry
# Run on: LXC401
# Script 7 of chapter 2 in this part

sed -i 's/    return payload/    result = dict(payload)\n    result["effective_expires_at"] = min(block_expiry, current + ttl)\n    return result/' /usr/local/libexec/firewall_authorization.py
