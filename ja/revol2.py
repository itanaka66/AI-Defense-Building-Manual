import re
def V(n): return 1 if n<=27 else 2 if n<=44 else 3 if n<=69 else 4
RANGES={1:(1,27),2:(28,44),3:(45,69),4:(70,149)}
def rd(f): return open(f,encoding='utf-8').read()
def wr(f,s): open(f,'w',encoding='utf-8').write(s)
T={}
for n in range(1,150):
    T[n]=re.search(r'^subtitle:\s*"第\d+部　(.*)"',rd(f'vol{n}.md'),re.M).group(1)
SUM={1:'防御基盤（Wazuh・Collector・PostgreSQL・監視）、AI Defense Manager、Wazuh の検索用ユーザー、中継API（Relay）、AI 分析とその保護、点検、Wazuh Indexer の監査ログの有効化と検証',
2:'Collector の点検・復旧・再発防止、ログの切り替えへの対策と欠けたイベントの復旧、Prometheus による監視とルールの試験、PostgreSQL の点検、バックアップ（論理・LXC・ZFS のスナップショット）と復元の試験、TrueNAS の保存先、再起動のあとの障害の対策',
3:'LLM 分析の入力・出力の安全（許可リスト・伏せ字・承認の方針）、Relay との連携、API のトークンによる認証、エラーとログの点検、ログの改ざんの検知（FSS）、Wazuh のローカルのルールの修復',
4:'AI 防御のエージェント（ログの分析・脅威の分析・イベントの相関・分析の統括・防御の判断・レポート）、承認と実行の管理、Wazuh Manager の復旧、見張りと障害・回復のメールの通知、DB の日次のバックアップ、シャドウの環境での検証（実際の LLM・模擬の実行・実行の検証・主体の ID による認可・実行の API・ドライラン・本番に入れる前の点検・テストの強化・監査のログへの主体の ID の記録・本番への一部の反映）'}
def rng(v):
    a,b=RANGES[v]; return f'第{a}部〜' if v==4 else f'第{a}部〜第{b}部'
hen='## 巻と部の構成\n\n本マニュアルは、構築の記録の量が多いため、次の4つの巻に分けています。部の番号は巻をまたいで通し番号です。\n\n| 巻 | 部 | 主な内容 |\n|---|---|---|\n'
hen+=''.join(f'| 第{v}巻 | {rng(v)} | {SUM[v]} |\n' for v in range(1,5))
for v in range(1,5):
    a,b=RANGES[v]
    hen+=f'\n**第{v}巻**\n\n| 部 | 題名 |\n|---|---|\n'+''.join(f'| 第{n}部 | {T[n]} |\n' for n in range(a,b+1))
wr('hen_section.md',hen)
def ptable(v):
    a,b=RANGES[v]; return '| 部 | 内容 |\n|---|---|\n'+''.join(f'| 第{n}部 | {T[n]} |\n' for n in range(a,b+1))
DL='## スクリプトのダウンロード\n\n本書で使用したスクリプトは下記からダウンロードできます。\n\nhttps://github.com/itanaka66/AI-Defense-Building-Manual/releases\n\n'
ABOUT={
2:'本書から「第2巻」です。第1巻（第1部〜第27部）で、Wazuh を中心とした防御基盤、AI Defense Manager・中継API（Relay）による AI の分析、Wazuh Indexer の監査ログの保存までを作りました。第2巻では、止まっていた Collector を読み残しなく動かし直して再発を防ぎ、ログの切り替えへの対策と欠けたイベントの復旧、Prometheus による監視とアラートのルールの試験を行います。さらに、イベントを保存している PostgreSQL を点検し、バックアップ（論理・LXC・ZFS のスナップショット）とその保存先（TrueNAS）を用意して、復元できることを確かめます。\n\n@@T@@\n第1巻の手順と同じ環境（Proxmox・VM 220 security-core・LXC 109 PostgreSQL など）を前提にしています。一般的な PC で構築する場合の読み替えは、第1巻 第1部の「一般的なPCで構築する場合」を見てください。\n\n',
3:'本書から「第3巻」です。第2巻（第28部〜第44部）で、Collector の安定と監視、PostgreSQL のバックアップと復元までを整えました。第3巻では、AI Defense Manager（VM 230）を中心に、LLM による分析を安全に動かすための仕組みを作ります。LLM に渡す入力を許可リストで絞り、LLM の出力を伏せ字にして承認の判断をサーバーの側に置き、API にトークンによる認証を入れます。さらに、エラーの応答とログを点検し、ログの改ざんを見つける仕組み（FSS）を作って別のホストで確かめ、Wazuh のローカルのルールを直します。\n\n@@T@@\n第1巻・第2巻と同じ環境（Proxmox・VM 220 security-core・VM 230 ai-defense-manager・VM 101 ollama-gpu・LXC 109 PostgreSQL など）を前提にしています。\n\n',
4:'本書から「第4巻」です。第3巻（第45部〜第69部）で、LLM による分析の入力・出力・認証・ログの守りと、Wazuh のローカルのルールの修復までを整えました。第4巻では、その上に AI 防御のエージェントを作ります。エージェントは読み取りと分析だけを行い、防御の操作は実行しません。さらに、防御の操作の承認と実行の管理、依存するサービスの見張りと障害・回復のメールの通知、DB の日次のバックアップを作り、5番目のエージェント（セキュリティのレポート）を本番から切り離したシャドウの環境で確かめます。シャドウの環境では続けて、実際の LLM を通した分析、模擬の実行アダプターと実行の検証の記録、トークンに持たせた主体の ID による API の認可、実行の API とドライランのサービス・API を作り、本番に入れる前の点検を行い、トランザクションの扱いや通知のワーカーを直し、本番だけにあったテストをシャドウに移し、本番に入れる前の見直しとして、Wazuh の中継の HTTPS の強制、DB の移行のテスト、監査のログへの主体の ID の記録を行い、確かめたソースの一部を本番に入れます。\n\n@@T@@\n第1巻〜第3巻と同じ環境（Proxmox・VM 220 security-core・VM 230 ai-defense-manager・VM 101 ollama-gpu・LXC 109 PostgreSQL など）を前提にしています。\n\n'}
def cut(s,head):
    # remove section "## head" until next ## or # heading
    m=re.search(r'^## '+re.escape(head)+r'\n.*?(?=^#{1,2} )',s,re.M|re.S)
    return s[:m.start()]+s[m.end():] if m else s
def replace_sec(s,head,new):
    m=re.search(r'^## '+re.escape(head)+r'\n.*?(?=^#{1,2} )',s,re.M|re.S)
    assert m,(head)
    return s[:m.start()]+new+s[m.end():]
for n in range(1,150):
    f=f'vol{n}.md'; s=rd(f); v=V(n)
    s=re.sub(r'^(title: "AI自律型サイバー防御システム 構築マニュアル )第\d巻"',rf'\1第{v}巻"',s,count=1,flags=re.M)
    s=re.sub(r'構築マニュアル」第\d巻の第%d部(で、第\d巻の最後の部)?です'%n, f'構築マニュアル」第{v}巻の第{n}部です',s,count=1)
    if n in (27,44,69):
        s=s.replace(f'第{v}巻の第{n}部です',f'第{v}巻の第{n}部で、第{v}巻の最後の部です',1)
    assert f'第{v}巻の第{n}部' in s, n
    # strip volume sections from non-start parts
    if n in (24,31):
        s=re.sub(r'^## 第\d巻について\n.*?(?=^#{1,2} )','',s,count=1,flags=re.M|re.S)
        s=cut(s,'スクリプトのダウンロード'); s=cut(s,'巻と部の構成')
    if n==1:
        s=replace_sec(s,'巻と部の構成',hen+'\n')
    if n in (28,45,70):
        vv=V(n); about=f'## 第{vv}巻について\n\n'+ABOUT[vv].replace('@@T@@',ptable(vv))
        s=re.sub(r'^## 第\d巻について\n.*?(?=^#{1,2} )','',s,count=1,flags=re.M|re.S)
        s=cut(s,'スクリプトのダウンロード'); s=cut(s,'巻と部の構成')
        i=s.index('## 本書の表記')
        s=s[:i]+about+DL+hen+'\n'+s[i:]
    wr(f,s)
