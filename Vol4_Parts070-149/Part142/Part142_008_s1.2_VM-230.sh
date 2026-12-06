# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether pytest is installed as an OS package
# Changes: none

dpkg-query -W -f='${Status} ${Version}\n' python3-pytest
