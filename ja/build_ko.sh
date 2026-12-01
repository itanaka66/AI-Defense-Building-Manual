#!/bin/bash
cd /home/claude
for f in vol40 vol41 vol42 vol43 vol44 vol39 vol31 vol1 vol24 ops omnibus_ko omnibus_chu omnibus; do
  ./build.sh $f.md out/${f}_A4 a4 > logs_$f.a4 2>&1 || echo "FAIL $f a4"
  ./build.sh $f.md out/${f}_KDP_6x9 kdp > logs_$f.kdp 2>&1 || echo "FAIL $f kdp"
  sl=1; case $f in omnibus*) sl=2;; esac
  pandoc $f.md -o out/${f}_Kindle.epub --toc --toc-depth=2 --split-level=$sl --css epub.css -f markdown-smart 2>/dev/null || echo "FAIL $f epub"
  echo "DONE $f $(date +%T)"
done
echo ALLDONE
