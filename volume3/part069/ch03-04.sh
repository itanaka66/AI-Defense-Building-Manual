# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 3: Having Wazuh Manager Load the Rules
# Section: 3.1 What a Reload Does
# Run on: VM 220
# Script 4 of chapter 3 in this part

reload)
    DAEMONS=$(echo $DAEMONS | sed 's/wazuh-execd//')
    ...
    restart_service
    ;;
