echo "===== SMTP SUBMISSION SERVICE ====="
postconf -M | grep -E 'submission|587' || true

echo
echo "===== SASL CONFIGURATION ====="
postconf -h smtpd_sasl_auth_enable
postconf -h smtpd_sasl_type
postconf -h smtpd_sasl_path
postconf -h smtpd_sasl_security_options
postconf -h smtpd_tls_auth_only
postconf -h smtpd_tls_security_level

echo
echo "===== SASL PACKAGES ====="
dpkg -l | grep -E 'libsasl2-modules|dovecot.*sasl|postfix' | awk '{print $1, $2, $3}'
