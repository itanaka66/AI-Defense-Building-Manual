# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 2: Why the Collector Could Not Read After the Switch
# Section: 2.3 The Process That Creates the Files
# Run on: VM 220
# Script 4 of chapter 2 in this part

ps -eo pid,ppid,user,group,comm,args | grep -E '[w]azuh-monitord|[w]azuh-analysisd'
