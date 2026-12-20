# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 2: Investigating Why No Response Came Back
# Section: 2.2 Checking by Calling Ollama Directly
# Run on: VM 230 ai-defense-manager (root)
# Script 11 of chapter 2 in this part

curl -sS --max-time 60 http://192.168.0.180:11434/api/chat -H 'Content-Type: application/json' -d '{"model":"qwen3:8b","stream":false,"think":false,"format":"json","messages":[{"role":"user","content":"Return exactly this JSON object: {\"status\":\"ok\"}"}],"options":{"num_predict":128},"keep_alive":"5m"}'
