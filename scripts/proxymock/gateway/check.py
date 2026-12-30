"""Check that a complete, isolated replay backs the candidate verdict."""

import csv
import json
import sys
from collections import Counter
from pathlib import Path
from uuid import UUID

# Data row numbers and reviewed status codes on the base build.
KNOWN = {
    1079: 200, 1118: 200, 1799: 404, 2286: 201, 2376: 404, 2453: 200, 2523: 200,
    3441: 200, 3567: 201, 3723: 200, 4338: 200, 4580: 404, 4582: 404,
}


def expected_requests():
    with Path(__file__).with_name("traffic.csv").open() as file:
        rows = enumerate(csv.DictReader(file), 1)
        return {str(UUID(int=i)): int(r["status"]) for i, r in rows if r["direction"] == "IN"}


def statuses(report, expected):
    pairs = report["pairs"]
    recorded = {p["refUuid"]: p["recordedStatus"] for p in pairs}
    if len(pairs) != 3218 or len(recorded) != 3218 or recorded != expected:
        sys.exit("Missing, duplicated or unexpected requests")
    codes = {p["refUuid"]: p["observedStatus"] for p in pairs}
    if any(not 100 <= code <= 599 for code in codes.values()):
        sys.exit("Missing HTTP response")
    hosts = report["dependencies"]["hosts"]
    if not hosts or any(h["passthroughs"] for h in hosts):
        sys.exit("Expected mocked dependencies only")
    return codes


def check(base, candidate, rc):
    expected = expected_requests()
    before = statuses(base, expected)
    after = statuses(candidate, expected)
    known = {UUID(k).int: v for k, v in before.items() if v != expected[k]}
    if known != KNOWN:
        sys.exit(f"Unexpected base differences by sample row. Review the base run: {known}")
    gate = candidate["gate"]
    if not gate["enabled"] or rc not in (0, 3) or gate["exitCode"] != rc:
        sys.exit("Missing or inconsistent replay verdict")
    changes = Counter((old, after[k]) for k, old in before.items() if old != after[k])
    new = sum(code != expected[k] and code != before[k] for k, code in after.items())
    if bool(new) != (rc == 3):
        sys.exit("Status comparison disagrees with the replay verdict")
    print(f"Requests per build: {len(before):,}")
    print(f"Known differences on base: {len(known)}")
    print(f"New mismatches: {new:,}")
    if new:
        key = next(k for k, v in after.items() if v != expected[k] and v != before[k])
        print(f"First new failure at sample row {UUID(key).int}: HTTP {before[key]} to {after[key]}")
    for (old, code), count in sorted(changes.items()):
        print(f"HTTP {old} to {code}: {count:,}")
    print("Validation failed" if rc else "Validation passed")
    return rc


if __name__ == "__main__":
    def load(path):
        return json.loads((Path(path) / "replay-verdict.json").read_text())

    sys.exit(check(load(sys.argv[1]), load(sys.argv[2]), int(sys.argv[3])))
