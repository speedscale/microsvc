import contextlib
import copy
import io
import unittest
from uuid import UUID

import check


class GatewayTest(unittest.TestCase):
    def setUp(self):
        pairs = [
            {"refUuid": key, "recordedStatus": value,
             "observedStatus": check.KNOWN.get(UUID(key).int, value)}
            for key, value in check.expected_requests().items()
        ]
        self.base = {"pairs": pairs, "dependencies": {"hosts": [{"passthroughs": 0}]}}
        self.change = copy.deepcopy(self.base)
        self.change["gate"] = {"enabled": True, "exitCode": 0}
        self.output = io.StringIO()
        self.enterContext(contextlib.redirect_stdout(self.output))

    def test_same_mismatches_in_different_order(self):
        self.change["pairs"].reverse()
        self.assertEqual(check.check(self.base, self.change, 0), 0)

    def test_changed_failure_returns_three(self):
        pair = next(p for p in self.change["pairs"] if p["observedStatus"] == 404 and p["recordedStatus"] == 200)
        pair["observedStatus"] = 401
        self.change["gate"]["exitCode"] = 3
        self.assertEqual(check.check(self.base, self.change, 3), 3)
        self.assertIn("HTTP 404 to 401: 1", self.output.getvalue())

    def test_incomplete_or_duplicate(self):
        self.change["pairs"][0] = self.change["pairs"][1]
        with self.assertRaises(SystemExit):
            check.check(self.base, self.change, 0)
        self.change["pairs"].pop()
        with self.assertRaises(SystemExit):
            check.check(self.base, self.change, 0)

    def test_live_call(self):
        self.change["dependencies"]["hosts"][0]["passthroughs"] = 1
        with self.assertRaises(SystemExit):
            check.check(self.base, self.change, 0)

    def test_disabled_gate(self):
        self.change["gate"]["enabled"] = False
        with self.assertRaises(SystemExit):
            check.check(self.base, self.change, 0)

    def test_changed_baseline_with_same_count(self):
        next(p for p in self.base["pairs"] if p["recordedStatus"] == 500)["observedStatus"] = 401
        with self.assertRaises(SystemExit):
            check.check(self.base, self.change, 0)


if __name__ == "__main__":
    unittest.main()
