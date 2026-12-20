# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 5: Looking at the Running JVM
# Section: 5.1 Startup Time
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

ps -eo pid,lstart,etime,args | grep '[o]rg.opensearch.bootstrap.OpenSearch'
