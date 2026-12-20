# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 2: Checking the Expiry in the Sending Process
# Section: 2.3 The Sending Loop
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); old="""    for record in records:
        try:
            response_json = _send_record(record)
            registered_at = datetime.now(timezone.utc).isoformat()

            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                mark_authorization_registered(
                    conn,
                    operation_id=record["operation_id"],
                    request_digest=record["request_digest"],
                    response_json=response_json,
                    registered_at=registered_at,
                )
                conn.commit()

            sent += 1
        except (
            FirewallAuthorizationTransportError,
            AuthorizationOutboxError,
            OSError,
        ):
            failed += 1
"""; new="""    for record in records:
        try:
            token_expires_at = _token_expiry(record["token"])
            if int(time.time()) >= token_expires_at:
                with _connection() as conn:
                    conn.execute("BEGIN IMMEDIATE")
                    mark_authorization_expired(
                        conn,
                        operation_id=record["operation_id"],
                        request_digest=record["request_digest"],
                    )
                    conn.commit()
                continue

            response_json = _send_record(record)
            registered_at = datetime.now(timezone.utc).isoformat()

            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                mark_authorization_registered(
                    conn,
                    operation_id=record["operation_id"],
                    request_digest=record["request_digest"],
                    response_json=response_json,
                    registered_at=registered_at,
                )
                conn.commit()

            sent += 1
        except (
            FirewallAuthorizationTransportError,
            AuthorizationOutboxError,
            OSError,
        ):
            failed += 1
"""; assert old in s, "Expected send loop not found; no changes made"; p.write_text(s.replace(old,new,1))'
