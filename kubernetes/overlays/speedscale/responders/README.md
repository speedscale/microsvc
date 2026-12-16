# Banking responder setup

For a new tenant, run `make speedscale-demo` from the repository root. It imports six snapshots from the [22 synthetic RRPair Markdown files](../../speedscale-demo/fixtures/), applies [the demo overlay](../../speedscale-demo/kustomization.yaml) with `kubectl apply -k`, and tests the deployed application. All provider credentials in the overlay are dummy values. Leave them in place.

## Prepare a clean cluster

Use a disposable cluster with a default storage class for the 3 GiB Postgres volume. The overlay creates the `banking-app` and `observability` namespaces and cluster-wide monitoring roles. Keep it separate from other installs. No Istio installation is required. Use a network plugin that enforces Kubernetes NetworkPolicy if you need a network-level block on public egress from the six workloads.

Install Bash, Make, shasum, jq, kubectl with Kustomize 5, [proxymock](https://docs.speedscale.com/proxymock/getting-started/quickstart-cli/) and [speedctl](https://docs.speedscale.com/getting-started/installation/install/cli/). Initialize speedctl with your Speedscale API key. Both commands use the same config file. Use an account that can create test configs and push and analyze snapshots.

Install the [Speedscale operator](https://docs.speedscale.com/getting-started/installation/install/kubernetes-operator/) with eBPF enabled and the same tenant credentials. For example, with Helm and your key in `SPEEDSCALE_API_KEY`, choose a unique cluster name and a Kubernetes context.

```sh
export KUBE_CONTEXT=your-kubernetes-context
helm repo add speedscale https://speedscale.github.io/operator-helm/
helm repo update speedscale
printf '%s' "$SPEEDSCALE_API_KEY" | helm install speedscale speedscale/speedscale-operator \
  --kube-context "$KUBE_CONTEXT" --namespace speedscale --create-namespace \
  --set clusterName=your-banking-cluster --set ebpf.enabled=true \
  --set-file apiKey=/dev/stdin --wait --timeout 10m
```

## Provision, deploy and test

Set `TENANT` to the expected tenant name. Use the config path from `speedctl version`. Set `SPEEDCTL_CONTEXT` if you need a different Speedscale context in that file.

```sh
export TENANT=your-tenant-name
export SPEEDCTL_CONFIG="$HOME/.speedscale/config.yaml"
make speedscale-demo
```

The script checks the tenant name before writing. It creates missing assets, waits for analysis and checks the mock counts, hosts and matching rules. A mismatch stops the deployment. The `banking-synthetic-v1` config uses responder-only mode with passthrough disabled. It omits `cluster.sidecarTlsOut` so responder routing works alongside eBPF.

Allow several minutes for the first run. The [application test](../../../testing/banking-demo.sh) waits for all six TrafficReplays and checks that each workload has the responder init container. It checks all 22 synthetic HTTPS responses and a 404 for an unknown route. Through the frontend it registers a test user, transfers $10 between two accounts, checks both balances, confirms that the notification service consumed the transfer event and verifies five synthetic chat replies. Each run adds a new test user and two accounts.

| Workload | Mocked calls |
|---|---|
| banking-accounts | Plaid token creation, exchange and balance, Open Exchange Rates, Moody's |
| banking-transactions | Stripe PaymentIntents, PayPal orders, ComplyAdvantage screening |
| banking-fraud | Sift, Stripe Radar, MaxMind minFraud |
| banking-notification | SendGrid, Twilio, Slack |
| banking-user | Socure, Jumio, Have I Been Pwned |
| banking-ai | Anthropic, OpenAI, Gemini, xAI, OpenRouter |

The demo creates the Kafka topic before the notification service joins its consumer group. MongoDB listens on the pod network so the notification service can store events. On clusters that enforce NetworkPolicy, only notification pods can connect to MongoDB.

The simulator and seed job start paused to prevent requests before routing is ready. After the test passes, you can enable background traffic and open the frontend at http://localhost:3000.

```sh
kubectl --context "$KUBE_CONTEXT" -n banking-app patch job seed-user-pool --type=merge -p '{"spec":{"suspend":false}}'
kubectl --context "$KUBE_CONTEXT" -n banking-app scale deployment/banking-sim --replicas=1
kubectl --context "$KUBE_CONTEXT" -n banking-app port-forward service/banking-frontend 3000:80
```

## Check an installation

To check assets without writing, inspect the cluster, or repeat the application test separately, run the corresponding command.

```sh
kubernetes/overlays/speedscale/responders/provision.sh --check-demo "$TENANT" "$SPEEDCTL_CONFIG" "${SPEEDCTL_CONTEXT:-}"
kubectl --context "$KUBE_CONTEXT" -n banking-app get trafficreplay,pods
kubectl --context "$KUBE_CONTEXT" -n banking-app describe trafficreplay
kubernetes/testing/banking-demo.sh "$KUBE_CONTEXT"
```

For `NotFound`, confirm that the operator and speedctl use the same tenant. If a TrafficReplay has already failed, fix the cause and recreate the failed replay through your deployment tool. Reapplying the demo pauses the simulator and seed job. Removing the disposable cluster leaves the tenant assets available for reuse.

## Update the fixtures

Each [service directory](../../speedscale-demo/fixtures/) contains one Markdown file per outbound call. For example, edit [the Plaid balance response](../../speedscale-demo/fixtures/accounts/plaid-balance.md) to change the balance. Use invented data only. Keep the internal section intact.

The JSON file beside each directory contains the snapshot name and matching rules. The mocks match host, method, path and query. They ignore dynamic JSON request bodies outside accounts and normalize the email segment of the breach lookup. Each endpoint returns one fixed response.

The provisioner runs `proxymock files convert` on temporary copies of the Markdown and uses `speedctl push snapshot` to upload each service's traffic and rules together. The application test reads the same Markdown. Both commands remove their temporary files on exit.

When you change a Markdown file or matching rule, update the affected snapshot ID and test in a clean environment. Commit the new IDs with the fixtures. CI checks the IDs against the files.

```sh
demo=kubernetes/overlays/speedscale-demo
"$demo/snapshot-ids.sh" > "$demo/snapshots.yaml"
make speedscale-demo
```

## Existing installations

Keep using `make speedscale-deploy` or `kubectl apply -k kubernetes/overlays/speedscale/` for an existing installation with the original snapshot IDs and `banking-mock-fail-closed`. Use `provision.sh --check` with the same tenant and config arguments to verify those assets. The original bundle-directory argument remains available for restoring an existing bundle.
