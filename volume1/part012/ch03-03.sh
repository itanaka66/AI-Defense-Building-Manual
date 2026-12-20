# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 3: Improving the AI Analysis Service
# Section: 3.2 Specifying the Output Shape with JSON Schema
# Run on: VM 230 ai-defense-manager (root)
# Script 3 of chapter 3 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c 'import sys,json; sys.path.insert(0,"/opt/ai-defense-manager"); from app.schemas.analysis_proposal import AIAnalysisProposal; s=AIAnalysisProposal.model_json_schema(); print(json.dumps(s,ensure_ascii=False,indent=2))'
