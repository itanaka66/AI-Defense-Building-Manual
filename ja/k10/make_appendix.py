import re,openpyxl,sys,json
D='/home/claude/k10/app/'
XL='/mnt/user-data/uploads/26a70e85-AI_Defense_Manager_E38391E383A9E383A1E383BCE382BFE382B7E383BCE38388_v1.0.xlsx'
lang=sys.argv[1] if len(sys.argv)>1 else 'ja'
def doc(path):
    s=open(path,encoding='utf-8').read().replace('\\|','|')
    L=s.split('\n')
    body=[];
    for l in L:
        m=re.match(r'^(#{1,5}) (.*)$',l)
        if m: l='#'*(len(m.group(1))+1)+' '+m.group(2)
        body.append(l)
    s='\n'.join(body)
    # header block (first 3 paragraphs: bold title, subtitle, version line)
    paras=s.strip().split('\n\n')
    title=paras[0].strip('*'); sub=paras[1]; ver=paras[2]
    rest='\n\n'.join(paras[3:])
    rest=re.sub(r'\*\*([^*|]+)\*\*',r'\1',rest)  # bold header cells
    return title,sub,ver,rest
def sheet_md(tr=None):
    wb=openpyxl.load_workbook(XL,data_only=True); out=[]
    for ws in wb:
        rows=[['' if c is None else str(c).replace('\n',' ').replace('|','／') for c in r] for r in ws.iter_rows(values_only=True) if any(c is not None for c in r)]
        if tr: rows=[[tr.get(c,c) for c in r] for r in rows]
        name=tr.get(ws.title,ws.title) if tr else ws.title
        out.append(f'## {name}\n\n'+'| '+' | '.join(rows[0])+' |\n|'+'---|'*len(rows[0])+'\n'+''.join('| '+' | '.join(r)+' |\n' for r in rows[1:]))
    return '\n'.join(out)
if lang=='ja':
    parts=[]
    for lab,f in (('付録A','kihon.md'),('付録B','shosai.md')):
        t,sub,ver,rest=doc(D+f)
        parts.append(f'# {lab}　{t}\n\n{sub}\n\n{ver}\n\n{rest}\n')
    parts.append('# 付録C　AI Defense Manager パラメータシート\n\n'+sheet_md())
    head='''---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "付録　AI Defense Manager 設計書・パラメータシート"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の付録です。第149部までの構築を終えた時点（2026-12-01）の AI Defense Manager について、構築の記録をもとにまとめた次の3つの文書を収めています。

| 付録 | 文書 | 内容 |
|---|---|---|
| 付録A | 基本設計書 | 目的・適用範囲、設計方針、全体構成、ネットワーク、機能構成、セキュリティと自律化の方針、運用、初期の受入れの結果、制約 |
| 付録B | 詳細設計書 | 処理のアーキテクチャ、実行環境、API、認証と主体の ID、イベントのモデルと AI の分析、相関とポリシー、承認と実行、独立の検証と復旧、DB、監視・通知・バックアップ、試験の記録、変更の管理 |
| 付録C | パラメータシート | パラメータの一覧、API の権限、DB の表、試験と受入れ |

文書の中の「要確認」は、実機での確認や運用の決定がまだ必要な値です。構成を変えたときは、実機の値を優先してください。

'''
    open('/home/claude/appendix.md','w',encoding='utf-8').write(head+'\n'.join(parts))
else:
    tr=json.load(open('/home/claude/k10/app/param_en.json',encoding='utf-8'))
    open('/home/claude/k10/app/param_en.md','w',encoding='utf-8').write(sheet_md(tr))
if lang=='en':
    src=open('/home/claude/k10/app/appendix_en_src.md',encoding='utf-8').read()
    open('/home/claude/en/appendix.md','w',encoding='utf-8').write(src.replace('@@PARAM@@',open('/home/claude/k10/app/param_en.md',encoding='utf-8').read()))
