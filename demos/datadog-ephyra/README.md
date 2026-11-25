# Mocked backends and ephyra property tests

A small proof of concept of how two tools fit together:

- **Speedscale proxymock** captures real traffic and turns it into mock backends, so a service runs and is replayed without its dependencies.
- **Datadog ephyra** is an open-source property-testing library. Here it generates inputs seeded from the recorded traffic and looks for a counterexample.

The service under test is `backend/user-service`. Its Postgres is fully mocked from the recording, and no database runs during the demo.

## Run it

Needs docker, cargo and proxymock (`~/.speedscale/proxymock` or on `PATH`). From the repository root:

```bash
demos/datadog-ephyra/run-demo.sh
```

It runs offline and resets the mock between steps, because Postgres mock responses are served in recorded order.

## What it shows

1. **Capture.** `backend/user-service/proxymock/recorded-datadog-demo/` holds 18 inbound HTTP RRPairs under `localhost/` and the 181 Postgres messages the service sent to its database under `localhost-56432/`. It includes user `maria.lopez`, registered with a 73-byte passphrase, and three successful logins.
2. **Mock backends.** `proxymock mock --in proxymock/recorded-datadog-demo --map 65432=postgres://localhost:56432 --no-passthrough` stands in for Postgres. The service container starts against it and sees 97 of 97 recorded queries answered.
3. **Replay.** `proxymock replay` sends the recorded requests to the mocked service and passes 18 of 18 with `--fail-if "requests.response-match-pct<100"`.
4. **ephyra finds a bug.** `property-tests/tests/login.rs` states one property: a recorded user logs in only with the exact registered password. The generator picks a recorded login, keeps a random prefix of its password and appends up to 8 random characters. ephyra finds that the service accepts passwords that are not the registered one, and shrinks the input to the 72-byte prefix of maria's password.
5. **Back into Speedscale.** The test writes the shrunk case as an inbound RRPair that expects `401`. `proxymock replay` on it fails (recorded 401, observed 200), so the finding becomes a regression test that passes once the bug is fixed.

## Control: does seeding matter?

`run-control.sh` is optional. It runs the same property with 200 tests per run for seeds 1 to 5, against a freshly reset mock each time, with the password either seeded from the recording or generated from scratch (any character, or alphanumeric, up to 100 characters). In the run recorded here the seeded generator found the bug on all 5 seeds (first failure after 9 to 127 logins, shrunk to 72 bytes) and neither unseeded generator found it on any seed. The unseeded result is expected: a random string essentially never shares maria's first 72 bytes, so the recorded password is what makes the bug reachable.

## The bug

`BCrypt.Net` hashes and verifies only the first 72 bytes of a password. Any password sharing those 72 bytes with the registered one logs in (see `Authenticate` in `backend/user-service/Services/UserService.cs`). The demo leaves it unfixed because it is the finding.

## Layout

| Path | Purpose |
|---|---|
| `run-demo.sh` | Starts the mock and service, replays, runs the property test, replays the regression |
| `property-tests/src/lib.rs` | Reads logins from the recording, calls the service, writes the regression RRPair |
| `property-tests/tests/login.rs` | The ephyra property |
| `property-tests/tests/control.rs`, `run-control.sh` | Optional seeded versus unseeded control |
| `backend/user-service/proxymock/recorded-datadog-demo/` | The recording that seeds the mock, the replay and the generator |
| `backend/user-service/proxymock/regressions-ephyra/` | Written by the property test; ignored by git |

## Running the pieces by hand

Run proxymock from `backend/user-service`. Start the mock, then the service container with `DB_HOST=host.docker.internal DB_PORT=65432` (see `run-demo.sh` for the full environment), then:

```bash
SUT_URL=http://localhost:18080 cargo test --manifest-path demos/datadog-ephyra/property-tests/Cargo.toml --test login
```

Restart the mock before each replay or property run. `RECORDING_DIR` overrides the recording the test reads.

## Re-recording

The recording was captured with `proxymock record` in front of the service running against a real Postgres. Replace the directory with a fresh recording, and keep a successful login for a user whose password is at least 73 bytes.
