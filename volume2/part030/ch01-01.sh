# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 1: What the Hidden Directory Is
# Run on: VM 220
# Script 1 of chapter 1 in this part

find /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd -maxdepth 5 -printf '%y %M %u:%g %s bytes %TY-%Tm-%Td %TH:%TM:%TS %p\n'
