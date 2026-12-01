#!/bin/bash
# usage: en/pack_en.sh DIR
cd /home/claude && D=$1 && rm -rf $D && mkdir $D && cd $D && P="AI-Cyber-Defense-Build-Manual"
for n in $(seq 1 149); do v=Volume1; [ $n -ge 28 ] && v=Volume2; [ $n -ge 45 ] && v=Volume3; [ $n -ge 70 ] && v=Volume4; nn=$(printf %02d $n)
 cp ../en/out/vol${n}_A4.docx "${P}_${v}_Part${nn}_Word_A4.docx"
 cp ../en/out/vol${n}_KDP_6x9.docx "${P}_${v}_Part${nn}_KDP_Paperback_6x9.docx"
 cp ../en/out/vol${n}_Kindle.epub "${P}_${v}_Part${nn}_Kindle.epub"; done
for t in "omnibus Volume1 Parts01-27" "omnibus_chu Volume2 Parts28-44" "omnibus_ko Volume3 Parts45-69" "omnibus_zoku Volume4 Parts70-149"; do set -- $t
 cp ../en/out/$1_A4.docx "${P}_$2_Omnibus_$3_Word_A4.docx"; cp ../en/out/$1_KDP_6x9.docx "${P}_$2_Omnibus_$3_KDP_Paperback_6x9.docx"; cp ../en/out/$1_Kindle.epub "${P}_$2_Omnibus_$3_Kindle.epub"; done
cp ../en/out/appendix_A4.docx "${P}_Volume4_Appendix_Design_Documents_and_Parameter_Sheet_Word_A4.docx"; cp ../en/out/appendix_KDP_6x9.docx "${P}_Volume4_Appendix_Design_Documents_and_Parameter_Sheet_KDP_Paperback_6x9.docx"; cp ../en/out/appendix_Kindle.epub "${P}_Volume4_Appendix_Design_Documents_and_Parameter_Sheet_Kindle.epub"
zip -q "${P}_English_All_Outputs_Parts01-149.zip" *.docx *.epub
cd .. && zip -q $D/英語版_作業一式_原稿と変換スクリプト.zip en/*.md en/*.py en/*.sh en/comments.json en/tr/*.md en/ja/* build.sh build_docx.js fix_toc.py epub.css
