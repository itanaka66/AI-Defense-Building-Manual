# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before adding the invalid Content-Length tests
# Changes: creates 1 new backup file in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py /var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py.pre-invalid-content-length
