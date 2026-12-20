# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 1: Checking the Current State
# Section: 1.2 Existing DBs and DB Code
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && grep -RInE 'sqlalchemy|sqlite3|create_engine|AsyncSession|sessionmaker|DATABASE_URL|postgres' app requirements.lock --exclude='*.pyc' | head -n 100
