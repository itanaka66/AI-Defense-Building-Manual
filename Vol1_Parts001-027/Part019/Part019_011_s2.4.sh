cd /opt/ai-defense-manager && find . -maxdepth 3 -type f \( -name 'test_*.py' -o -name '*_test.py' \) -not -path './venv/*' -print | sort
