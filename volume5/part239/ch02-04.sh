# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 239 — Chapter 2: Fixing the Executor
# Run on: LXC401
# Script 4 of chapter 2 in this part

cd /usr/local/libexec/firewall-executor-test && sudo env PYTHONPATH=/usr/local/libexec:/usr/local/libexec/firewall-executor-test /usr/bin/python3 -m unittest -v test_executor_production_inspect.TestProductionExecutorInspect.test_snapshot_membership_true_with_no_expiry_is_rejected test_executor_production_inspect.TestProductionExecutorInspect.test_snapshot_membership_false_with_positive_expiry_is_rejected test_executor_production_inspect.TestProductionExecutorInspect.test_zero_seconds_is_not_active_membership
