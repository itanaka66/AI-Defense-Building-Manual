# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.2 Tests for the HTTPS Check in the Settings
# Run on: VM 230
# Script 6 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create new tests for the Wazuh relay HTTPS check in Settings
# Changes: only the shadow's tests/test_config.py (new)

cat > /var/tmp/ai-defense-manager-shadow/tests/test_config.py <<'PY'
import unittest

from pydantic import ValidationError

from app.core.config import Settings


class TestWazuhRelayHTTPSConfig(unittest.TestCase):
    def test_https_url_is_accepted(self):
        settings = Settings(
            wazuh_relay_base_url="https://relay.example:8765/"
        )

        self.assertEqual(
            settings.wazuh_relay_base_url.scheme,
            "https",
        )

    def test_http_url_is_rejected(self):
        with self.assertRaises(ValidationError):
            Settings(
                wazuh_relay_base_url="http://relay.example:8765/"
            )


if __name__ == "__main__":
    unittest.main()
PY
