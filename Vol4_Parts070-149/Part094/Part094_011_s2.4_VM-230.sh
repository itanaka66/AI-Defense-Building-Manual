cd /opt/ai-defense-manager

echo "===== PROJECT DIRECTORY ====="
pwd
ls -ld . .. /opt

echo
echo "===== GIT METADATA ====="
for d in \
  /opt/ai-defense-manager/.git \
  /opt/.git \
  /.git \
  /root/ai-defense-manager/.git
do
  if [ -e "$d" ]; then
    ls -ld "$d"
  else
    echo "NOT_FOUND: $d"
  fi
done

echo
echo "===== PROJECT TOP LEVEL ====="
ls -la | head -40

echo
echo "===== GIT CONFIG ====="
git config --global --get-regexp '^(safe|init|user)\.' 2>/dev/null || true
