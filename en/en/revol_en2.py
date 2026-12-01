import re
def V(n): return 1 if n<=27 else 2 if n<=44 else 3 if n<=69 else 4
R={1:(1,27),2:(28,44),3:(45,69),4:(70,149)}
rd=lambda f: open(f,encoding='utf-8').read()
def wr(f,s): open(f,'w',encoding='utf-8').write(s)
P=lambda n: f'tr/vol{n}.prose.md'
T={n:re.search(r'^subtitle:\s*"Part \d+: (.*)"',rd(P(n)),re.M).group(1) for n in range(1,150)}
SUM={1:'Defense foundation (Wazuh, Collector, PostgreSQL, monitoring), AI Defense Manager, a search user for Wazuh, the relay API (Relay), AI analysis and its protection, checks, enabling and verifying the Wazuh Indexer audit log',
2:'Checking, recovering and preventing recurrence for the Collector, handling log switching and recovering missing events, monitoring with Prometheus and testing the rules, checking PostgreSQL, backups (logical, LXC, ZFS snapshots) and restore testing, the TrueNAS destination, handling failures after a reboot',
3:'Safe input and output for LLM analysis (allowlists, masking, approval policy), integration with the Relay, API token authentication, checking errors and logs, detecting log tampering (FSS), repairing Wazuh local rules',
4:'AI defense agents (log analysis, threat analysis, event correlation, orchestration, defense decisions, reports), approval and execution management, recovering the Wazuh Manager, monitoring with failure and recovery email notifications, daily DB backups, verification in a shadow environment (real LLM, mock execution, execution verification, authorization by principal ID, execution API, dry run, pre-production review, test hardening, recording principal IDs in the audit logs, partial rollout to production)'}
rng=lambda v: f'Parts {R[v][0]}–{R[v][1]} and Appendix' if v==4 else f'Parts {R[v][0]}–{R[v][1]}'
APX='| Appendix | Design documents, parameter sheet and playbook (Appendix A Basic Design Document, B Detailed Design Document, C Parameter Sheet, D False Positive and Mistaken Containment Playbook) |\n'
vp='## Volumes and Parts\n\nBecause the build records are long, this manual is divided into the following four volumes. Part numbers run continuously across volumes.\n\n| Volume | Parts | Main topics |\n|---|---|---|\n'+''.join(f'| Volume {v} | {rng(v)} | {SUM[v]} |\n' for v in range(1,5))
for v in range(1,5):
    a,b=R[v]; vp+=f'\n**Volume {v}**\n\n| Part | Title |\n|---|---|\n'+''.join(f'| Part {n} | {T[n]} |\n' for n in range(a,b+1))+(APX if v==4 else '')
wr('vp5.md',vp)
pt=lambda v: '| Part | Content |\n|---|---|\n'+''.join(f'| Part {n} | {T[n]} |\n' for n in range(R[v][0],R[v][1]+1))+(APX if v==4 else '')
DL='## Downloading the Scripts\n\nThe scripts used in this book can be downloaded from:\n\nhttps://github.com/itanaka66/AI-Defense-Building-Manual/releases\n\n'
AB={2:'Volume 2 starts with this book. In Volume 1 (Parts 1–27), we built a defense foundation centered on Wazuh, AI analysis with the AI Defense Manager and the relay API (Relay), and saving of the Wazuh Indexer audit log. In Volume 2, we restart the stopped Collector without missing any events and prevent recurrence, handle log switching and recover missing events, and monitor with Prometheus and test the alert rules. We then check the PostgreSQL that stores the events, prepare backups (logical, LXC, ZFS snapshots) and their destination (TrueNAS), and confirm that restoring works.\n\n@@T@@\nThis volume assumes the same environment as the procedures in Volume 1 (Proxmox, VM 220 security-core, LXC 109 PostgreSQL and so on). For adapting it to ordinary PCs, see "Building on Ordinary PCs" in Part 1 of Volume 1.\n\n',
3:'Volume 3 starts with this book. In Volume 2 (Parts 28–44), we stabilized and monitored the Collector and completed backup and restore of PostgreSQL. In Volume 3, centered on the AI Defense Manager (VM 230), we build the mechanisms for running LLM analysis safely. We narrow the input passed to the LLM with an allowlist, mask the LLM\'s output and keep approval decisions on the server side, and add token authentication to the API. We then check error responses and logs, build a mechanism for detecting log tampering (FSS) and check it on another host, and fix Wazuh\'s local rules.\n\n@@T@@\nIt assumes the same environment as Volumes 1 and 2 (Proxmox, VM 220 security-core, VM 230 ai-defense-manager, VM 101 ollama-gpu, LXC 109 PostgreSQL and so on).\n\n',
4:'Volume 4 starts with this book. In Volume 3 (Parts 45–69), we put in place the protection of LLM analysis input, output, authentication and logs, and repaired Wazuh\'s local rules. In Volume 4, we build AI defense agents on top of that. The agents only read and analyze; they do not execute defensive actions. We also build approval and execution management for defensive actions, monitoring of dependent services with failure and recovery email notifications, and daily DB backups, and we check the fifth agent (security reports) in a shadow environment separated from production. In the shadow environment we go on to run analysis through a real LLM, build a mock execution adapter with execution verification records, authorize the APIs by principal IDs carried in tokens, build the execution API and a dry-run service and API, review everything before production, fix transaction handling and the notification worker, port the production-only tests to the shadow environment, and, as the review before production, enforce HTTPS for the Wazuh relay, add DB migration tests, and record principal IDs in the audit logs, and then put part of the verified source into production.\n\n@@T@@\nIt assumes the same environment as Volumes 1 to 3 (Proxmox, VM 220 security-core, VM 230 ai-defense-manager, VM 101 ollama-gpu, LXC 109 PostgreSQL and so on).\n\n'}
def cut(s,head):
    m=re.search(r'^## '+re.escape(head)+r'\n.*?(?=^#{1,2} )',s,re.M|re.S)
    return s[:m.start()]+s[m.end():] if m else s
for n in range(1,150):
    s=rd(P(n)); v=V(n)
    s=re.sub(r'^(title: "AI Autonomous Cyber Defense System \| Build Manual \| )Volume \d"',rf'\1Volume {v}"',s,count=1,flags=re.M)
    s,k=re.subn(r'This is Part %d of Volume \d of the "AI Autonomous Cyber Defense System Build Manual"(, and the last part of Volume \d)?'%n,
      f'This is Part {n} of Volume {v} of the "AI Autonomous Cyber Defense System Build Manual"'+(f', and the last part of Volume {v}' if n in (27,44,69) else ''),s,count=1)
    assert k==1 or n==1,n
    if n in (24,31):
        s=re.sub(r'^## About Volume \d\n.*?(?=^#{1,2} )','',s,count=1,flags=re.M|re.S)
        s=cut(s,'Downloading the Scripts'); s=cut(s,'Volumes and Parts')
    if n==1:
        m=re.search(r'^## Volumes and Parts\n.*?(?=^#{1,2} )',s,re.M|re.S); s=s[:m.start()]+vp+'\n'+s[m.end():]
    if n in (28,45,70):
        s=re.sub(r'^## About Volume \d\n.*?(?=^#{1,2} )','',s,count=1,flags=re.M|re.S)
        s=cut(s,'Downloading the Scripts'); s=cut(s,'Volumes and Parts')
        i=s.index('## Notation')
        s=s[:i]+f'## About Volume {v}\n\n'+AB[v].replace('@@T@@',pt(v))+DL+vp+'\n'+s[i:]
    wr(P(n),s)
