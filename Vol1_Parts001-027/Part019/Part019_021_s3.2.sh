cd /opt/ai-defense-manager && find tests -maxdepth 3 -type f -printf '%p\n' | sort && echo '--- REQUIREMENTS LOCK ---' && cat requirements.lock
