# Speedscale responder mocks

The banking overlay uses six Speedscale `TrafficReplay` resources to serve third-party calls from mock snapshots. The responders return a 404 when a request has no match.

Coverage (≈20 third-party APIs across 6 services):

| Service | Snapshot | Third-party calls |
|---|---|---|
| accounts | `banking-accounts-mocks` | Plaid (create→exchange→balance), OpenExchangeRates, Moody's |
| transactions | `banking-transactions-mocks` | Stripe PaymentIntents, PayPal, ComplyAdvantage |
| fraud | `banking-fraud-mocks` | Sift, Stripe Radar, MaxMind minFraud |
| notification | `banking-notification-mocks` | SendGrid, Twilio, Slack |
| user | `banking-user-mocks` | Socure, Jumio, HaveIBeenPwned |
| ai | `banking-ai-mocks` | Anthropic, OpenAI, Gemini, xAI, OpenRouter |

## Provision your tenant

Install the Speedscale operator in your cluster. Configure `speedctl` for the same tenant as the operator. The six snapshot IDs in this directory and the `banking-mock-fail-closed` test config must resolve in that tenant before you apply the overlay.

From the repository root, use `--check` to verify an existing setup. Pass your tenant name and the path to its `speedctl` config file. Add the config context as the final argument if you use a context other than the active one.

```sh
kubernetes/overlays/speedscale/responders/provision.sh --check YOUR_TENANT ~/.speedscale/config.yaml
```

If any snapshot is missing, request the `banking-responder-snapshots.tar.gz` bundle from Speedscale. The bundle contains the snapshot metadata and traffic needed for import. Extract it and pass the extracted folder to `provision.sh`. The script checks the tenant, uploads missing assets, and waits for the six snapshots to finish analysis. It uses `speedctl` and `jq`.

```sh
tar -xzf banking-responder-snapshots.tar.gz
kubernetes/overlays/speedscale/responders/provision.sh ./banking-responder-snapshots YOUR_TENANT ~/.speedscale/config.yaml
```

If only the test config is missing, upload the JSON file in this directory with [`speedctl put test-config`](https://docs.speedscale.com/concepts/test_config/#how-can-i-integrate-test-configs-with-my-gitops-workflow). Keep `cluster.sidecarTlsOut` absent for this overlay so the operator can use the responder init container alongside eBPF capture.

## Apply

```sh
kubectl apply -k kubernetes/overlays/speedscale/
kubectl -n banking-app get trafficreplay
```

The operator creates a responder for each workload. The `speedscale-initproxy-responder` init container routes outbound calls to that responder. If you applied the overlay before provisioning and a replay remains failed, recreate the failed `TrafficReplay` through the deployment tool after the assets are ready.
