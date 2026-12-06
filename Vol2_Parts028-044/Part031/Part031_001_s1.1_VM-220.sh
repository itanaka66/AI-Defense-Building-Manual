grep -R -n -E 'alerts\.json|/var/ossec/logs/alerts|copytruncate|rotate|compress' /etc/logrotate.conf /etc/logrotate.d /var/ossec/etc 2>/dev/null | head -160
