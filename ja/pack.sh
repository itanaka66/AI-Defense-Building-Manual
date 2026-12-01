#!/bin/bash
# usage: pack.sh DIR
cd /home/claude && D=$1 && rm -rf $D && mkdir $D && cd $D && P="AI防御構築マニュアル"
for n in $(seq 1 149); do h=第1巻; [ $n -ge 28 ] && h=第2巻; [ $n -ge 45 ] && h=第3巻; [ $n -ge 70 ] && h=第4巻
 cp ../out/vol${n}_A4.docx "${P}_${h}_第${n}部_Word_A4.docx"
 cp ../out/vol${n}_KDP_6x9.docx "${P}_${h}_第${n}部_KDPペーパーバック_6x9.docx"
 cp ../out/vol${n}_Kindle.epub "${P}_${h}_第${n}部_Kindle.epub"; done
for t in "omnibus 第1巻 第1部〜第27部" "omnibus_chu 第2巻 第28部〜第44部" "omnibus_ko 第3巻 第45部〜第69部" "omnibus_zoku 第4巻 第70部〜第149部"; do set -- $t
 cp ../out/$1_A4.docx "${P}_$2_合本_$3_Word_A4.docx"; cp ../out/$1_KDP_6x9.docx "${P}_$2_合本_$3_KDPペーパーバック_6x9.docx"; cp ../out/$1_Kindle.epub "${P}_$2_合本_$3_Kindle.epub"; done
cp ../out/ops_A4.docx AI防御システム_運用マニュアル_Word_A4.docx; cp ../out/ops_KDP_6x9.docx AI防御システム_運用マニュアル_KDPペーパーバック_6x9.docx; cp ../out/ops_Kindle.epub AI防御システム_運用マニュアル_Kindle.epub
cp ../out/appendix_A4.docx "${P}_第4巻_付録_設計書・パラメータシート_Word_A4.docx"; cp ../out/appendix_KDP_6x9.docx "${P}_第4巻_付録_設計書・パラメータシート_KDPペーパーバック_6x9.docx"; cp ../out/appendix_Kindle.epub "${P}_第4巻_付録_設計書・パラメータシート_Kindle.epub"
cp ../不足情報メモ.md .
zip -q "AI防御マニュアル_全出力_第1巻・第2巻・第3巻・第4巻_第1部〜第149部.zip" *.docx *.epub 不足情報メモ.md
cd .. && zip -q $D/マニュアル作業一式_原稿と変換スクリプト.zip vol*.md ops_tpl.md ops.md omnibus.md omnibus_chu.md omnibus_ko.md omnibus_zoku.md hen_section.md make_omnibus.py build.sh build_all.sh build_docx.js opsblk.py fix_toc.py hashes.py epub.css HANDOFF.md 不足情報メモ.md pack.sh build_ko.sh build_zoku.sh kohen/notes.md kohen/hashes.txt kohen/check.py k2/notes.md k2/hashes.txt k2/check2.py k2/expand.py k2/dig.py k2/vol*.tpl k2/cd.py k3/hashes.txt k3/check2.py k3/expand.py k3/dig.py k3/tpl/*.tpl k3/cd.py k4/hashes.txt k4/check2.py k4/expand.py k4/dig.py k4/tpl/*.tpl k5/hashes.txt k5/check2.py k5/expand.py k5/dig.py k5/ins.py k5/tpl/*.tpl k6/hashes.txt k6/check2.py k6/expand.py k6/dig.py k6/ins.py k6/tpl/*.tpl k7/hashes.txt k7/check2.py k7/expand.py k7/dig.py k7/ins.py k7/tpl/*.tpl k8/hashes.txt k8/check2.py k8/expand.py k8/dig.py k8/ins.py k8/tpl/*.tpl k9/hashes.txt k9/check2.py k9/expand.py k9/dig.py k9/ins.py k9/tpl/*.tpl k10/hashes.txt k10/check2.py k10/expand.py k10/dig.py k10/ins.py k10/tpl/*.tpl k10/make_appendix.py k10/app/param_en.json appendix.md ops_resolve.py revol2.py
