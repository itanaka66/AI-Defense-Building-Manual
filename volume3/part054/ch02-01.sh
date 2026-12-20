# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 2: Adding LLM Output Masking and the Approval Policy
# Section: 2.1 Rewriting the Four Files
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: APPLY LLM OUTPUT SANITIZATION AND APPROVAL POLICY ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager")
backup = Path("/var/backups/ai-defense-manager/llm-output-policy-20261123-141801")

files = [
    "app/services/event_sanitizer.py",
    "app/services/ai_analysis.py",
    "app/services/analysis_history.py",
    "app/schemas/analysis_proposal.py",
]

for rel in files:
    if not (root / rel).is_file() or not (backup / rel).is_file():
        raise RuntimeError(f"Source or verified backup missing: {rel}")

changes = {}

# 1. Preserve the existing redaction expressions and add length-specific entry points.
rel = "app/services/event_sanitizer.py"
s = (root / rel).read_text(encoding="utf-8")

old = "def sanitize_event_summary(value: str) -> str:"
new = "def _sanitize_text(value: str, max_length: int) -> str:"
if s.count(old) != 1:
    raise RuntimeError("Sanitizer function definition mismatch")
s = s.replace(old, new)

old = "return value[:512] if value.strip() else \"[REDACTED_EVENT]\""
new = "return value[:max_length] if value.strip() else \"[REDACTED_EVENT]\""
if s.count(old) != 1:
    raise RuntimeError("Sanitizer length limit expression mismatch")
s = s.replace(old, new)

s += '''

def sanitize_event_summary(value: str) -> str:
    """Sanitize event summaries using the established 512-character limit."""
    return _sanitize_text(value, 512)


def sanitize_analysis_text(value: str, max_length: int) -> str:
    """Sanitize untrusted LLM text with a caller-defined field limit."""
    if (
        not isinstance(max_length, int)
        or isinstance(max_length, bool)
        or max_length < 1
    ):
        raise ValueError("max_length must be a positive integer")
    return _sanitize_text(value, max_length)
'''
changes[rel] = s

# 2. Sanitize LLM output and override its approval flag before API return.
rel = "app/services/ai_analysis.py"
s = (root / rel).read_text(encoding="utf-8")

old = "from app.services.event_sanitizer import sanitize_event_summary"
new = (
    "from app.services.event_sanitizer import "
    "sanitize_analysis_text, sanitize_event_summary"
)
if s.count(old) != 1:
    raise RuntimeError("AI analysis sanitizer import mismatch")
s = s.replace(old, new)

old = "        return proposal\n"
new = '''        # Server policy is authoritative; the model cannot waive approval.
        return proposal.model_copy(
            update={
                "summary": sanitize_analysis_text(proposal.summary, 2000),
                "reasoning": sanitize_analysis_text(proposal.reasoning, 4000),
                "requires_human_approval": (
                    proposal.recommended_action.value != "no_action"
                ),
            }
        )
'''
if s.count(old) != 1:
    raise RuntimeError("AI analysis return point mismatch")
s = s.replace(old, new)
changes[rel] = s

# 3. Reapply sanitization and approval policy at the persistence boundary.
rel = "app/services/analysis_history.py"
s = (root / rel).read_text(encoding="utf-8")

old = "from app.services.event_sanitizer import sanitize_event_summary"
new = (
    "from app.services.event_sanitizer import "
    "sanitize_analysis_text, sanitize_event_summary"
)
if s.count(old) != 1:
    raise RuntimeError("Analysis history sanitizer import mismatch")
s = s.replace(old, new)

old = '''    action_requires_approval = (
        proposal.requires_human_approval
        and proposal.recommended_action.value != "no_action"
    )
'''
new = '''    # Never trust the LLM's approval flag when persisting policy state.
    action_requires_approval = proposal.recommended_action.value != "no_action"
    safe_summary = sanitize_analysis_text(proposal.summary, 2000)
    safe_reasoning = sanitize_analysis_text(proposal.reasoning, 4000)
'''
if s.count(old) != 1:
    raise RuntimeError("Analysis history approval policy mismatch")
s = s.replace(old, new)

for old, new in (
    ("                proposal.summary,", "                safe_summary,"),
    ("                proposal.reasoning,", "                safe_reasoning,"),
    (
        "                int(proposal.requires_human_approval),",
        "                int(action_requires_approval),",
    ),
):
    if s.count(old) != 1:
        raise RuntimeError(f"Analysis history SQL value mismatch: {old.strip()}")
    s = s.replace(old, new)

changes[rel] = s

# 4. Document that the model-provided flag is advisory only.
rel = "app/schemas/analysis_proposal.py"
s = (root / rel).read_text(encoding="utf-8")

old = "    requires_human_approval: bool = True\n"
new = '''    requires_human_approval: bool = Field(
        default=True,
        description=(
            "Advisory model field only. Server policy overrides this value: "
            "all actions except no_action require human approval."
        ),
    )
'''
if s.count(old) != 1:
    raise RuntimeError("Proposal schema approval field mismatch")
s = s.replace(old, new)
changes[rel] = s

# Validate all proposed contents before writing any file.
for rel, source in changes.items():
    ast.parse(source, filename=rel)
    print(f"PREWRITE_SYNTAX=PASS FILE={rel}")

# Write only after every replacement and syntax check has passed.
for rel, source in changes.items():
    (root / rel).write_text(source, encoding="utf-8")
    print(f"WRITE=PASS FILE={rel}")

print("ALL_FOUR_FILES_UPDATED=YES")
PY

echo
echo "--- Post-edit syntax compilation ---"
venv/bin/python -m compileall -q \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

echo "COMPILEALL_EXIT=$?"

echo
echo "--- File ownership, modes and hashes ---"
stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s' \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

sha256sum \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
