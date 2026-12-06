dpkg-query -W -f='${Status} ${Version}\n' python3.12-venv 2>/dev/null || echo "PACKAGE_NOT_INSTALLED"
