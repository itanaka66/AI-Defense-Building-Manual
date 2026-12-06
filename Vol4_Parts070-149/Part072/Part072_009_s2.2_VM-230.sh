ROOT=/opt/ai-defense-manager

echo "===== ACTION HISTORY SCHEMA CONSTRAINTS ====="
nl -ba "$ROOT/app/services/analysis_history.py" | sed -n '1,110p'
echo
echo "===== ACTION AND APPROVAL SCHEMA ====="
nl -ba "$ROOT/app/schemas/action.py" | sed -n '1,120p'
echo
echo "===== HISTORY MODULE END ====="
nl -ba "$ROOT/app/services/analysis_history.py" | sed -n '220,240p'
