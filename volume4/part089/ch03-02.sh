# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 3: Fixing Postfix
# Section: 3.2 Fixing Postfix's Start Order
# Run on: Postfix server
# Script 2 of chapter 3 in this part

echo "===== POSTFIX CONFIG CHECK ====="
postfix check 2>&1

echo
echo "===== POSTFIX UNIT ORDERING ====="
systemctl show postfix \
  -p After -p Before -p Wants -p Requires

echo
echo "===== POSTFIX UNIT CONTENT ====="
systemctl cat postfix | head -100

echo
echo "===== NETWORKING UNIT ORDERING ====="
systemctl show networking \
  -p ActiveState -p SubState -p Before -p After -p Wants

echo
echo "===== NETWORK STATUS ====="
systemctl is-active networking
ip -4 -brief address show dev eth0
ip -6 route show default

echo
echo "===== POSTFIX CURRENT STATE ====="
systemctl is-active postfix || true
