# Break one dependency behind a Playwright journey

A customer transfers $125 from checking to savings. The transactions service screens every transfer with ComplyAdvantage before it moves money. This overlay runs the banking app in its own namespace, `banking-chaos`, and lets Speedscale answer that provider call. A chaos rule then breaks the answer, and Playwright checks what the customer sees and whether the money moved.

```text
Playwright pod -> frontend -> gateway -> transactions -> fraud, accounts, Postgres, Kafka (live)
                                                      -> ComplyAdvantage (Speedscale responder and chaos rule)
```

The Stripe and PayPal calls that follow a transfer, and the fraud service's own providers, get healthy recorded answers. A network policy keeps the backend pods from reaching any real provider. All data is synthetic.

## Set up

You need a development cluster with the [Speedscale operator](https://docs.speedscale.com/getting-started/installation/install/kubernetes-operator/), plus Bash, jq, kubectl, proxymock and speedctl. The namespace requests about 3 GiB of memory. From the repository root:

```sh
export KUBE_CONTEXT=your-kubernetes-context
export TENANT=your-tenant-name
export SPEEDCTL_CONFIG="$HOME/.speedscale/config.yaml"

kubernetes/overlays/speedscale/responders/provision.sh --demo "$TENANT" "$SPEEDCTL_CONFIG"
for config in kubernetes/overlays/dependency-chaos/configs/*.json; do
  speedctl --config "$SPEEDCTL_CONFIG" put test-config "$config"
done
kubectl --context "$KUBE_CONTEXT" apply -k kubernetes/overlays/dependency-chaos/app
kubectl --context "$KUBE_CONTEXT" -n banking-chaos wait --for=condition=complete job/seed-user-pool --timeout=10m
```

## Run

```sh
kubernetes/overlays/dependency-chaos/run.sh healthy
kubernetes/overlays/dependency-chaos/run.sh http-500
kubernetes/overlays/dependency-chaos/run.sh no-response
kubernetes/overlays/dependency-chaos/run.sh slow-4s
```

Run one at a time, because each run points the same transactions service at a different responder. The script applies one file from `replays/`, waits for the transactions pod to restart, warms it up, and then runs `app/journeys/transfer.spec.ts` in the Playwright pod. Logs, the screenshot, the trace and the video go to `results/<scenario>`.

After you edit a file in `app/journeys`, apply the overlay again and run `kubectl --context "$KUBE_CONTEXT" -n banking-chaos rollout restart deployment/playwright`.

## Remove

```sh
kubectl --context "$KUBE_CONTEXT" delete namespace banking-chaos
```
