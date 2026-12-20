# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.1 Checking the Boundaries on the Loading Side
# Run on: security-core VM 220 (root)
# Script 2 of chapter 10 in this part

sed -i \
  -e 's/("inode_string", "123", 456, False)/("inode_string", "123", 456, True)/' \
  -e 's/("offset_string", 123, "456", False)/("offset_string", 123, "456", True)/' \
  /tmp/test_step330_29b.py

python3 /tmp/test_step330_29b.py
