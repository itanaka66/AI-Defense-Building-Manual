ss -lntp '( sport = :8000 )' && curl --fail --silent --show-error --max-time 5 http://127.0.0.1:8000/health
