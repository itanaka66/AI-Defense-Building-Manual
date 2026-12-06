# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check for shared pytest settings and fixtures
# Changes: none

find /opt/ai-defense-manager/tests -maxdepth 2 -type f \( -name 'conftest.py' -o -name 'pytest.ini' -o -name 'pyproject.toml' -o -name 'setup.cfg' \) -print
