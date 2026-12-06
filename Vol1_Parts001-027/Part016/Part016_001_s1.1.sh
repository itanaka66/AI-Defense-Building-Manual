find /opt/ai-defense-manager -maxdepth 3 -type f ! -path '*/venv/*' ! -path '*/__pycache__/*' ! -name '*.pyc' -printf '%P\n' | sort | head -n 100
