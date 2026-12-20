# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 1: Test for a Signing Commit Failure
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest -v tests.test_firewall_authorization_signer.TestFirewallAuthorizationSignerAtomicCommit
