# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.2 State Management Tests
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); s=s.replace("self.assertEqual(rows[0][\"token\"], \"stored-signed-token\")", "self.assertEqual(rows[0][\"token\"], self.token)").replace("self.assertEqual(record[\"token\"], \"stored-signed-token\")", "self.assertEqual(record[\"token\"], self.token)").replace("self.assertEqual(rows[0][\"request_digest\"], \"b\" * 64)", "self.assertEqual(rows[0][\"request_digest\"], self.request_digest)"); p.write_text(s)'
