# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 1: Fixing the Sending Process
# Section: 1.4 When the Expiry Exception Is Caught
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); old="            sent += 1\n        except (\n            FirewallAuthorizationTransportError,\n"; new="            sent += 1\n        except FirewallAuthorizationTokenExpired:\n            try:\n                with _connection() as conn:\n                    conn.execute(\"BEGIN IMMEDIATE\")\n                    mark_authorization_expired(\n                        conn,\n                        operation_id=record[\"operation_id\"],\n                        request_digest=record[\"request_digest\"],\n                    )\n                    conn.commit()\n            except (AuthorizationOutboxError, OSError):\n                failed += 1\n        except (\n            FirewallAuthorizationTransportError,\n"; assert s.count(old)==1, "exception anchor mismatch"; p.write_text(s.replace(old,new,1)); print("Added expired-token handling after pre-send check")'
