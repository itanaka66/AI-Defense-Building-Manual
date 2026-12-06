cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN CLI IMPLEMENTATION ====="
sed -n '1,240p' app/cli/api_tokens.py

echo
echo "===== 2. CLI HELP ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m app.cli.api_tokens --help

echo
echo "===== 3. CLI ENTRYPOINT REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  'app.cli.api_tokens\|api_tokens' . \
  --include='*.service' --include='*.sh' --include='*.md' \
  --include='*.toml' --include='*.cfg' 2>/dev/null | head -60 || true

echo
echo "TOKEN_CLI_INSPECTION_COMPLETE"
