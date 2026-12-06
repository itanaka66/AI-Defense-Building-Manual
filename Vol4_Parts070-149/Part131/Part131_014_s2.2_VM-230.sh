# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the exception class of UnicodeDecodeError
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'print(UnicodeDecodeError.__mro__)'
