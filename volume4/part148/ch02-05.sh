# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 2: Fixing and Confirming in the Shadow
# Section: 2.2 Confirming with Real Inference
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: real-inference test of Japanese output from Qwen3
# Changes: none (Ollama inference only; no effect on the production DB or defense functions)
cd /var/tmp/ai-defense-manager-shadow && PYTHONPATH=/var/tmp/ai-defense-manager-shadow:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /opt/ai-defense-manager/venv/bin/python -c 'import asyncio; from app.schemas.analysis import AIAnalysisRequest; from app.schemas.security_event import SecurityEvent; from app.services.ai_analysis import analyze_events; r=AIAnalysisRequest(requested_language="ja",events=[SecurityEvent(source="internal",severity="high",event_category="authentication",event_summary="合成テストイベント。認証失敗が複数回発生したという想定。実際の攻撃ではありません。")]); p=asyncio.run(analyze_events(r)); print("summary:",p.summary); print("reasoning:",p.reasoning); print("recommended_action:",p.recommended_action.value); print("confidence:",p.confidence)'
