# Validate a gateway change with 3,218 requests

The [GitHub Actions job](../../../.github/workflows/gateway-validation.yml) builds the API gateway twice. It replays the same requests against the base commit and your change. proxymock supplies the downstream replies. The check fails if a request has a new or different HTTP status mismatch. The existing [small replay suite](../../../backend/api-gateway/proxymock/README.md) checks response schemas and business rules separately.

## Run the check

Use a disposable clone on macOS or Linux. Install Git, Bash, JDK 17, Python 3.11 or newer, and [proxymock](https://docs.speedscale.com/proxymock/getting-started/quickstart-cli/). Run `proxymock init` once with your Speedscale account. The example was tested with proxymock v2.5.1578. Leave ports 8080 and 4140 free. The Maven wrapper downloads dependencies on the first build.

From the repository root run the check before editing anything.

```bash
./scripts/proxymock/gateway/validate.sh HEAD
```

Both builds should report 3,218 requests. The base has 13 known differences from the recording. The unchanged gateway should have zero new mismatches and exit 0. The script rebuilds both copies and removes temporary replay data when it exits.

## Reproduce the regression

The [user service](../../../backend/user-service/Services/UserService.cs#L109) can put a string in the user ID claim. The [gateway unit test](../../../backend/api-gateway/src/test/java/com/banking/apigateway/filter/AuthenticationFilterTest.java) supplies a number. In [AuthenticationFilter.java](../../../backend/api-gateway/src/main/java/com/banking/apigateway/filter/AuthenticationFilter.java), insert this check immediately before `return chain.filter(withUserIdHeader(exchange, token));` in your disposable clone. Keep the edit uncommitted so HEAD stays the baseline.

```java
Object userId = jwtUtil.getAllClaimsFromToken(token).get("userId");
if (!(userId instanceof Number)) {
    return this.onError(exchange, "Invalid user ID", HttpStatus.UNAUTHORIZED);
}
```

```bash
(cd backend/api-gateway && ./mvnw -q test)
./scripts/proxymock/gateway/validate.sh HEAD
```

The unit tests pass. Replay exits 3. The summary includes these lines.

```text
New mismatches: 2,636
HTTP 200 to 401: 2,162
HTTP 201 to 401: 377
HTTP 404 to 401: 97
Validation failed
```

Change the condition to accept numbers and nonblank strings. Run the same two commands again. Expect zero new mismatches and exit 0.

```java
if (!(userId instanceof Number) && !(userId instanceof String id && !id.isBlank())) {
    return this.onError(exchange, "Invalid user ID", HttpStatus.UNAUTHORIZED);
}
```

Replay checks compatibility with recorded traffic. Add a separate test for a spaces-only ID before shipping this change. The gateway should return 401 without calling the accounts service.

## Add it to CI

1. Start with one service. Capture its inbound requests and outbound HTTP calls together. Select traffic that exercises the behavior you want to preserve. Here, authenticated requests with string IDs cover a case missing from the unit test.
2. Keep a reviewed recording and validator outside the coding agent’s write permissions. The [sample](traffic.csv) and [expander](expand.py) make this example portable. With your own Speedscale snapshot, supply the inbound `localhost` and downstream service directories directly. Configure the [ports, service names and launch flags](../services/api-gateway.env) for your application.
3. Pass the target commit to [validate.sh](validate.sh). For a branch with committed changes, fetch the target branch and use `./scripts/proxymock/gateway/validate.sh origin/master`. The candidate is the working tree’s gateway source and POM. Both use the Maven wrapper from the base. Each build runs in a fresh directory with Redis rate limiting off.
4. The [replay harness](../replay-service.sh) starts the gateway under `proxymock mock --no-passthrough` and directs outbound HTTP to port 4140. The [blueprint](../services/api-gateway.blueprint.json) refreshes the test tokens while preserving the ID type. The base run saves its results. The second run uses `--baseline` and `--fail-on-new-mismatch`. Both use `--ignore-body-changes`.
5. Review your own baseline before enabling the job. Pin the expected request IDs, observed differences and fixture hash for your sample. [check.py](check.py) verifies the two reports and rejects missing requests, an unexpected baseline, passthroughs or a disabled comparison. Review the three known downstream mock misses in this example. Each returns a local 404. An identical 404 is allowed on that request. A new 401 fails.
6. Require the validation job before merging. Send the failed status counts and first affected sample row to your coding agent on exit 3. After a repair, rerun the whole job against the same base. Stop on setup errors or missing evidence. Only exit 0 permits progress. This example ends at the CI verdict. Agent retries and repository merge rules are separate.

The workflow runs on matching pull requests from branches in this repository and by manual dispatch on the default branch. It does not run on pull requests from forks. For your own repository, set the Actions secret `PROXYMOCK_DEV_API_KEY` and the variable `PROXYMOCK_APP_URL` to the hostname for that key, such as `app.speedscale.com`. The default here is `dev.speedscale.com`. Only run trusted code with credentials. For untrusted changes, use an isolated runner and a trusted validation definition. Restrict edits to the workflow, scripts and sample in your repository.

## What the sample contains

Two ten-minute windows from the development banking app supplied 3,218 inbound requests and 1,365 downstream replies. The CSV preserves call order, method, route, response status and matching relationships. Sequential identifiers replace original values. The expander supplies synthetic timestamps, request IDs, tokens and bodies. A test key refreshes the tokens during replay. Use this data for status checks only. Timing, response content and user identity are synthetic.

To test the verdict checks without starting Java, run `python3 scripts/proxymock/gateway/test_check.py`.
