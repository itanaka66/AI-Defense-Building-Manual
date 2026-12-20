# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.1 Service and Application
# Run on: VM 230
# Script 2 of chapter 1 in this part

sudo -i

ROOT=/opt/ai-defense-manager

echo "===== VM230: ROOT-LEVEL APPLICATION SOURCE INVENTORY ====="

echo
echo "--- 1. Application directories ---"
find "$ROOT/app" "$ROOT/tests" -maxdepth 4 -type d -print | sort

echo
echo "--- 2. Python source files ---"
find "$ROOT/app" "$ROOT/tests" -maxdepth 5 -type f \
  \( -name '*.py' -o -name 'pyproject.toml' \) \
  -printf '%p\n' | sort

echo
echo "--- 3. Application source file metadata ---"
find "$ROOT/app" -maxdepth 4 -type f -name '*.py' \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "--- 4. Test file metadata ---"
find "$ROOT/tests" -maxdepth 4 -type f \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "--- 5. Dependency lock metadata ---"
stat -c '%A %U:%G %s bytes %n' "$ROOT/requirements.lock"

echo
echo "SOURCE_CONTENT_READ=NO"
echo "CONFIG_AND_DATABASE_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
