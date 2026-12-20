# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== PROJECT STRUCTURE ====="
find app tests -maxdepth 3 -type f \
  \( -name '*.py' -o -name '*.sql' \) 2>/dev/null | sort

echo
echo "===== AGENT RELATED FILES ====="
find app -type f -name '*.py' \
  | grep -Ei 'agent|analysis|report|incident|threat|policy' \
  | sort

echo
echo "===== EXISTING AGENT CLASSES ====="
grep -RInE 'class .*Agent|class .*Report|SecurityReport|report_generator' \
  app tests --include='*.py' 2>/dev/null | head -100

echo
echo "===== API ROUTES ====="
grep -RInE '@router\\.(get|post|put)|@app\\.(get|post|put)' \
  app/api app --include='*.py' 2>/dev/null | head -100

echo
echo "===== REPORT RELATED TESTS ====="
find tests -type f -name 'test_*.py' 2>/dev/null \
  | grep -Ei 'agent|report|analysis|incident|threat' \
  | sort

echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service
