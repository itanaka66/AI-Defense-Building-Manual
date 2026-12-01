import re,sys
def build(a,b,hen,intro,out):
    parts=[]
    for n in range(a,b+1):
        s=open(f'vol{n}.md',encoding='utf-8').read()
        fm,body=re.match(r'^---\n(.*?)\n---\n(.*)$',s,re.S).groups()
        sub=re.search(r'^subtitle:\s*"(.*)"',fm,re.M).group(1)
        body=re.sub(r'## スクリプトのダウンロード\n.*?(?=\n## )','',body,count=1,flags=re.S)
        o=[];incode=False
        for l in body.split('\n'):
            if l.startswith('```'): incode=not incode
            if not incode:
                m=re.match(r'^(#{1,6}) (.*)$',l)
                if m: l='#'*min(len(m.group(1))+1,3)+' '+m.group(2)
            o.append(l)
        parts.append(f'# {sub}\n'+'\n'.join(o).strip('\n')+'\n')
    sec=open('hen_section.md',encoding='utf-8').read().replace('## 巻と部の構成\n','## 巻と部の構成\n',1)
    head=f'---\ntitle: "AI自律型サイバー防御システム 構築マニュアル {hen}"\nsubtitle: "合本　第{a}部〜第{b}部"\nauthor: "田中勇"\nlang: ja-JP\n---\n\n# {hen}について\n\n{intro}\n\n## スクリプトのダウンロード\n\n本書で使用したスクリプトは下記からダウンロードできます。\n\nhttps://github.com/itanaka66/AI-Defense-Building-Manual/releases\n\n{sec}\n'
    open(out,'w',encoding='utf-8').write(head+'\n'.join(parts))
build(1,27,'第1巻','''本書は「AI自律型サイバー防御システム 構築マニュアル」の第1巻（第1部〜第27部）を1冊にまとめた合本です。Proxmox の上に Wazuh を中心とした防御基盤を作り、アラートを PostgreSQL に保存する Collector、統合監視、AI Defense Manager、Wazuh Indexer の読み取り専用ユーザー、中継API（Relay）、AI の分析とその保護、運用の点検、Wazuh Indexer の監査ログの保存までを、構築の記録から成功した手順だけを時系列に並べています。

第2巻（第28部〜）では、Wazuh のアラートを PostgreSQL に送る Collector の点検から始めます。''','omnibus.md')
build(28,44,'第2巻','''本書は「AI自律型サイバー防御システム 構築マニュアル」の第2巻（第28部〜第44部）を1冊にまとめた合本です。止まっていた Collector を読み残しを出さずに動かし直して再発を防ぎ、Wazuh のログの切り替えで止まらないようにして、欠けていたイベントを復旧します。続いて、Collector と Wazuh 本体の状態を Prometheus で見張れるようにしてアラートのルールを試し、イベントを保存している PostgreSQL を点検します。さらに、TrueNAS をバックアップの保存先にして、PostgreSQL の論理バックアップ・LXC 109 のバックアップ・ZFS のスナップショットを自動にし、再起動のあとに見つかった障害を直して、復元したデータベースを本番と比べます。

第1巻と同じ環境（Proxmox・VM 220 security-core・LXC 109 PostgreSQL など）を前提にしています。前提となる構成や手順は第1巻を見てください。''','omnibus_chu.md')
build(45,69,'第3巻','''本書は「AI自律型サイバー防御システム 構築マニュアル」の第3巻（第45部〜第69部）を1冊にまとめた合本です。AI Defense Manager（VM 230）を中心に、LLM による脅威の分析を安全に動かすための仕組みを作ります。Wazuh のアラートから LLM に渡す項目を許可リストで絞り、LLM の出力を伏せ字にして承認の判断をサーバーの側に置き、API にトークンによる認証を入れ、エラーの応答とログから情報が漏れないようにします。さらに、ログの改ざんを見つける仕組み（FSS）を作って別のホストで確かめ、Wazuh のローカルのルールの壊れを直します。

第1巻・第2巻と同じ環境（Proxmox・VM 220 security-core・VM 230 ai-defense-manager・VM 101 ollama-gpu・LXC 109 PostgreSQL など）を前提にしています。''','omnibus_ko.md')
build(70,149,'第4巻','''本書は「AI自律型サイバー防御システム 構築マニュアル」の第4巻（第70部〜第149部）を1冊にまとめた合本です。第3巻までに整えた AI Defense Manager の上に、AI 防御のエージェント（ログの分析・脅威の分析・イベントの相関・分析の統括・防御の判断・セキュリティのレポート）を作ります。エージェントは読み取りと分析だけを行い、防御の操作は実行しません。さらに、防御の操作の承認と実行の管理、止まった Wazuh Manager の復旧、依存するサービスの見張りと障害・回復のメールの通知、DB の日次のバックアップを作り、本番から切り離したシャドウの環境で新しいコードを確かめます。シャドウの環境では、実際の LLM を通した分析、模擬の実行アダプターと実行の検証の記録、トークンに持たせた主体の ID による API の認可、実行の API とドライランのサービス・API を作り、本番に入れる前の点検を行い、トランザクションの扱いや通知のワーカーを直し、本番だけにあったテストをシャドウに移し、本番に入れる前の見直しとして、Wazuh の中継の HTTPS の強制、DB の移行のテスト、監査のログへの主体の ID の記録、確かめたソースの本番への反映、本番の DB の移行とサービスの再起動、本番の API での試験、Wazuh の実際のアラートによる確認までを扱い、システムの完成までを収めています。巻末には付録として、完成時点の基本設計書・詳細設計書・パラメータシートを収めています。

第1巻〜第3巻と同じ環境（Proxmox・VM 220 security-core・VM 230 ai-defense-manager・VM 101 ollama-gpu・LXC 109 PostgreSQL など）を前提にしています。''','omnibus_zoku.md')

# --- appendix appended to the Volume 4 omnibus ---
def add_appendix(src,out,title):
    s=open(src,encoding='utf-8').read()
    body=re.match(r'^---\n.*?\n---\n(.*)$',s,re.S).group(1)
    body=re.sub(r'^# (はじめに|Introduction)\n.*?(?=^# )','',body,count=1,flags=re.S|re.M)
    o=[];incode=False
    for l in body.split('\n'):
        if l.startswith('```'): incode=not incode
        if not incode:
            m=re.match(r'^(#{1,6}) (.*)$',l)
            if m: l='#'*min(len(m.group(1))+1,3)+' '+m.group(2)
        o.append(l)
    open(out,'a',encoding='utf-8').write('\n# '+title+'\n'+'\n'.join(o).strip('\n')+'\n')
add_appendix('appendix.md','omnibus_zoku.md','付録　AI Defense Manager 設計書・パラメータシート')
