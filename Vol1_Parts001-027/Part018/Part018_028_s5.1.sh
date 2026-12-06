cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python -c 'from app.services.analysis_history import initialize_database; initialize_database(); print("SQLITE_INITIALIZATION: OK")'
