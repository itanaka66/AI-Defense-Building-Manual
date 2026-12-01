import re
def section(path, head):
    s=open(path,encoding='utf-8').read()
    m=re.search(r'^## '+re.escape(head)+r'\n.*?(?=^## |^# )',s,re.M|re.S)
    return m.group(0)
DL=section('en/vol1.md','Downloading the Scripts')
VP=section('en/vol1.md','Volumes and Parts')
def build(a,b,vol,intro,out):
    parts=[]
    for n in range(a,b+1):
        s=open(f'en/vol{n}.md',encoding='utf-8').read()
        fm,body=re.match(r'^---\n(.*?)\n---\n(.*)$',s,re.S).groups()
        sub=re.search(r'^subtitle:\s*"(.*)"',fm,re.M).group(1)
        body=re.sub(r'## Downloading the Scripts\n.*?(?=\n## )','',body,count=1,flags=re.S)
        o=[];incode=False
        for l in body.split('\n'):
            if l.startswith('```'): incode=not incode
            if not incode:
                m=re.match(r'^(#{1,6}) (.*)$',l)
                if m: l='#'*min(len(m.group(1))+1,3)+' '+m.group(2)
            o.append(l)
        parts.append(f'# {sub}\n'+'\n'.join(o).strip('\n')+'\n')
    head=(f'---\ntitle: "AI Autonomous Cyber Defense System | Build Manual | {vol}"\n'
          f'subtitle: "Omnibus Edition: Parts {a}–{b}"\nauthor: "Isamu Tanaka"\nlang: en-US\n---\n\n'
          f'# About {vol}\n\n{intro}\n\n{DL}{VP}\n')
    open(out,'w',encoding='utf-8').write(head+'\n'.join(parts))
build(1,27,'Volume 1','''This book collects Volume 1 (Parts 1–27) of the "AI Autonomous Cyber Defense System Build Manual" in a single omnibus edition. It builds a defense foundation centered on Wazuh on Proxmox, then covers the Collector that saves alerts to PostgreSQL, integrated monitoring, the AI Defense Manager, a read-only Wazuh Indexer user, the relay API (Relay), AI analysis and its protection, operational checks, and saving the Wazuh Indexer audit log, arranging only the steps that succeeded, in chronological order, from the build records.

Volume 2 (Part 28 onward) begins by checking the Collector that sends Wazuh alerts to PostgreSQL.''','en/omnibus.md')
build(28,44,'Volume 2','''This book collects Volume 2 (Parts 28–44) of the "AI Autonomous Cyber Defense System Build Manual" in a single omnibus edition. It restarts the stopped Collector without missing any events and prevents recurrence, keeps it from stopping when Wazuh switches its logs, and recovers the events that were missing. It then makes the state of the Collector and the Wazuh platform observable with Prometheus and tests the alert rules, checks the PostgreSQL that stores the events, makes TrueNAS the backup destination, automates the PostgreSQL logical backup, the LXC 109 backup and ZFS snapshots, fixes failures found after a reboot, and compares the restored databases with production.

It assumes the same environment as Volume 1 (Proxmox, VM 220 security-core, LXC 109 PostgreSQL and so on). For the underlying configuration and procedures, see Volume 1.''','en/omnibus_chu.md')
build(45,69,'Volume 3','''This book collects Volume 3 (Parts 45–69) of the "AI Autonomous Cyber Defense System Build Manual" in a single omnibus edition. Centered on the AI Defense Manager (VM 230), it builds the mechanisms for running LLM analysis safely: narrowing the input passed to the LLM with an allowlist, masking the LLM's output and keeping approval decisions on the server side, integration with the Relay, and token authentication for the API. It then checks error responses and logs, builds tamper detection for logs with FSS (Forward Secure Sealing) and checks it on another host, and repairs Wazuh's local rules.

It assumes the same environment as Volumes 1 and 2 (Proxmox, VM 220 security-core, VM 230 ai-defense-manager, VM 101 ollama-gpu, LXC 109 PostgreSQL and so on).''','en/omnibus_ko.md')
build(70,149,'Volume 4','''This book collects Volume 4 (Parts 70–149) of the "AI Autonomous Cyber Defense System Build Manual" in a single omnibus edition. On top of the AI Defense Manager prepared through Volume 3, it builds AI defense agents (log analysis, threat analysis, event correlation, orchestration, defense decisions, security reports). The agents only read and analyze; they do not execute defensive actions. It also builds approval and execution management for defensive actions, recovers a stopped Wazuh Manager, adds monitoring of dependent services with failure and recovery email notifications and daily DB backups, and checks new code in a shadow environment separated from production. In the shadow environment it goes on to run analysis through a real LLM, build a mock execution adapter with execution verification records, authorize the APIs by principal IDs carried in tokens, build the execution API and a dry-run service and API, review everything before production, fix transaction handling and the notification worker, port the production-only tests to the shadow environment, and, as the review before production, enforce HTTPS for the Wazuh relay, add DB migration tests, and record principal IDs in the audit logs, put the verified source into production, migrate the production DB and restart the service, test on the production API, and confirm with real Wazuh alerts, through to the completion of the system. At the end of the book, an appendix contains the basic design document, detailed design document and parameter sheet as of completion.

It assumes the same environment as Volumes 1 to 3 (Proxmox, VM 220 security-core, VM 230 ai-defense-manager, VM 101 ollama-gpu, LXC 109 PostgreSQL and so on).''','en/omnibus_zoku.md')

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
add_appendix('en/appendix.md','en/omnibus_zoku.md','Appendix: AI Defense Manager Design Documents and Parameter Sheet')
