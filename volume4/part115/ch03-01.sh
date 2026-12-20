# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 3: Preparing a Patch for Production
# Section: 3.1 Creating the Patch
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create an independent patch with only the action_type type check
# Changes: create a new patch file in the shadow work area. No production changes

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > /var/tmp/ai-defense-action-type.patch <<'EOF'
--- a/app/services/execution_gateway.py
+++ b/app/services/execution_gateway.py
@@ -171,7 +171,7 @@
     target_ip = row["target_ip"]
     ttl_seconds = row["ttl_seconds"]
 
-    if action_type not in {"notify", "collect_evidence", "temporary_block_ip"}:
+    if not isinstance(action_type, str) or action_type not in {"notify", "collect_evidence", "temporary_block_ip"}:
         raise ExecutionIntegrityError("Unsupported action type")
 
     if row["requires_human_approval"] != 1:
EOF

cat /var/tmp/ai-defense-action-type.patch
