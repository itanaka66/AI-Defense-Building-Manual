# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 3: Putting It into Production
# Section: 3.4 Confirming on the Production API
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check production AI inference with requested_language=ja
# Changes: an analysis history record for the synthetic event may be added to the DB. No defensive action or approval
cd /opt/ai-defense-manager && TOKEN="$(cat /root/ai-defense-client.token)" && curl -sS -w '\nSTATUS: %{http_code}\n' -X POST http://127.0.0.1:8000/api/v1/analysis -H "Authorization: Bearer ${TOKEN}" -H 'Content-Type: application/json' -d '{"requested_language":"ja","events":[{"source":"internal","severity":"high","event_category":"authentication","event_summary":"合成テストイベント。認証失敗が複数回発生したという想定。実際の攻撃ではありません。"}]}'
