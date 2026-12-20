# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 4: Validating Input Before SSH
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); s=s.replace("import time\n", "import time\nfrom uuid import UUID\n", 1); old="""    if (
        not isinstance(operation_id, str)
        or not isinstance(request_digest, str)
        or not isinstance(stored_jti, str)
        or not isinstance(token, str)
        or not token
    ):
        raise FirewallAuthorizationTransportError(
            "Stored unknown authorization record is invalid"
        )

    token_jti = _token_jti(token)
"""; new="""    if (
        not isinstance(operation_id, str)
        or not isinstance(request_digest, str)
        or not isinstance(stored_jti, str)
        or not isinstance(token, str)
        or not token
    ):
        raise FirewallAuthorizationTransportError(
            "Stored unknown authorization record is invalid"
        )

    try:
        if str(UUID(operation_id)) != operation_id:
            raise ValueError
    except (ValueError, TypeError, AttributeError) as exc:
        raise FirewallAuthorizationTransportError(
            "Stored unknown authorization operation ID is invalid"
        ) from exc

    if re.fullmatch(r"[0-9a-f]{64}", request_digest) is None:
        raise FirewallAuthorizationTransportError(
            "Stored unknown authorization request digest is invalid"
        )

    if re.fullmatch(r"[0-9a-f]{64}", stored_jti) is None:
        raise FirewallAuthorizationTransportError(
            "Stored unknown authorization JTI is invalid"
        )

    token_jti = _token_jti(token)
"""; assert s.count(old)==1; p.write_text(s.replace(old,new,1)); t=Path("tests/test_firewall_authorization_transport.py"); s=t.read_text(); anchor="""    @patch.object(transport.subprocess, "run")
    def test_rejects_token_and_outbox_jti_mismatch_without_ssh(self, run):
"""; insert="""    @patch.object(transport.subprocess, "run")
    def test_rejects_noncanonical_operation_id_without_ssh(self, run):
        self.record["operation_id"] = "not-a-uuid"
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)
        run.assert_not_called()

    @patch.object(transport.subprocess, "run")
    def test_rejects_invalid_digest_without_ssh(self, run):
        self.record["request_digest"] = "A" * 64
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)
        run.assert_not_called()

    @patch.object(transport.subprocess, "run")
    def test_rejects_invalid_stored_jti_without_ssh(self, run):
        self.record["jti"] = "invalid"
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)
        run.assert_not_called()

"""; assert s.count(anchor)==1; t.write_text(s.replace(anchor,insert+anchor,1)); print("UPDATED: strict UUID, digest and stored-JTI validation added before lookup SSH; three rejection tests added")'
