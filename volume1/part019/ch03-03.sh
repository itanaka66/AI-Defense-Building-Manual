# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.2 Available Libraries
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && find tests -maxdepth 3 -type f -printf '%p\n' | sort && echo '--- REQUIREMENTS LOCK ---' && cat requirements.lock
