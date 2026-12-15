"""Build public, synthetic outbound RRPairs for the banking clients."""

import base64
import json
import sys
import uuid
from http import HTTPStatus
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

VERSION = "banking-synthetic-v1"
QUESTION = "How can I save?"
EMAIL = "harper.clark.001@northbridge.example"


def completion(provider, url, model):
    return (
        url,
        {
            "model": model,
            "max_tokens": 1024,
            "messages": [
                {"role": "system", "content": "Banking assistant"},
                {"role": "user", "content": QUESTION},
            ],
        },
        {"choices": [{"message": {"role": "assistant", "content": f"Demo {provider}: Set a savings goal."}}]},
    )


# URL, request (None for GET), response, optional status.
FIXTURES = {
    "accounts": [
        ("sandbox.plaid.com/sandbox/public_token/create",
         {"institution_id": "ins_109508", "initial_products": ["transactions"]}, {"public_token": "demo-public"}),
        ("sandbox.plaid.com/item/public_token/exchange", {"public_token": "demo-public"}, {"access_token": "demo-access"}),
        ("sandbox.plaid.com/accounts/balance/get", {"access_token": "demo-access"},
         {"accounts": [{"account_id": "demo", "balances": {"available": 100, "iso_currency_code": "USD"}}]}),
        ("openexchangerates.org/api/latest.json?app_id=demo_app_id&base=USD", None, {"base": "USD", "rates": {"EUR": 0.9}}),
        ("api.ratings.moodys.com/research/v1/ratings?identifier=test", None, {"ratings": [{"rating": "A1"}]}),
    ],
    "transactions": [
        ("api.stripe.com/v1/payment_intents", "amount=10&currency=usd&payment_method_types[]=card",
         {"id": "pi_demo", "status": "succeeded"}),
        ("api-m.sandbox.paypal.com/v2/checkout/orders",
         {"intent": "CAPTURE", "purchase_units": [{"amount": {"currency_code": "USD", "value": "10.00"}}]},
         {"id": "demo-order", "status": "CREATED"}, 201),
        ("api.complyadvantage.com/searches", {"search_term": "Transfer 1 to 2", "search_type": "individual", "fuzziness": 0.6},
         {"content": {"data": {"total_matches": 0, "risk_level": "low"}}}),
    ],
    "fraud": [
        ("api.stripe.com/v1/radar/value_list_items", "value=1&value_list=rsl_fraud_demo", {"id": "rsli_demo"}),
        ("api.sift.com/v205/events", {"$api_key": "dummy-disabled", "$type": "$transaction", "$amount": 10000000,
         "$user_id": "1", "$currency_code": "USD", "$transaction_id": "demo", "$mcc": "transfer"}, {"status": 0}),
        ("minfraud.maxmind.com/minfraud/v2.0/score",
         {"device": {"ip_address": "198.51.100.1"}, "event": {"transaction_id": "demo"}}, {"risk_score": 0.01}),
    ],
    "notification": [
        ("api.sendgrid.com/v3/mail/send", {"personalizations": [{"to": [{"email": "customer@example.com"}]}],
         "from": {"email": "alerts@example.com"}, "subject": "Demo", "content": [{"type": "text/plain", "value": "Demo"}]},
         "", 202),
        ("api.twilio.com/2010-04-01/Accounts/ACdummydummydummydummydummydummy00/Messages.json",
         "Body=Demo&From=%2B15550100100&To=%2B15550100101", {"sid": "SMdemo", "status": "queued"}, 201),
        ("hooks.slack.com/services/SET/VIA/SECRET", {"text": "Demo", "channel": "#transaction-alerts",
         "username": "apex-banking-bot"}, "ok"),
    ],
    "user": [
        ("sandbox.socure.com/api/3.0/EmailAuthScore", {"modules": ["emailrisk"], "email": EMAIL}, {"status": "success"}),
        ("netverify.com/api/v4/initiate", {"customerInternalReference": "apex-user-1", "userReference": EMAIL},
         {"transactionReference": "demo"}),
        (f"haveibeenpwned.com/api/v3/breachedaccount/{EMAIL}", None, []),
    ],
    "ai": [
        ("api.anthropic.com/v1/messages", {"model": "claude-sonnet-4-20250514", "max_tokens": 1024,
         "system": "Banking assistant", "messages": [{"role": "user", "content": QUESTION}]},
         {"content": [{"type": "text", "text": "Demo anthropic: Track spending."}]}),
        ("generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=dummy-disabled",
         {"system_instruction": {"parts": [{"text": "Banking assistant"}]},
          "contents": [{"role": "user", "parts": [{"text": QUESTION}]}]},
         {"candidates": [{"content": {"parts": [{"text": "Demo gemini: Plan a budget."}]}}]}),
        completion("openai", "api.openai.com/v1/chat/completions", "gpt-4o-mini"),
        completion("xai", "api.x.ai/v1/chat/completions", "grok-3-mini"),
        completion("openrouter", "openrouter.ai/api/v1/chat/completions", "mistralai/mistral-small-3.2-24b-instruct"),
    ],
}


def encoded(data):
    return base64.b64encode(data).decode()


def payload(value, text_type):
    if value is None:
        return {}
    if not isinstance(value, str):
        value = json.dumps(value, separators=(",", ":"))
        text_type = "application/json"
    return {
        "contentType": text_type,
        "headers": {"Content-Type": [text_type]},
        "bodyBase64": encoded(value.encode()),
    }


def rrpair(service, index, url, request, response, status=200):
    addr = urlsplit("https://" + url)
    method = "GET" if request is None else "POST"
    req = dict(
        payload(request, "application/x-www-form-urlencoded"),
        method=method,
        version="1.1",
        host=addr.netloc,
        url=addr.path,
        uri=url[len(addr.netloc) :],
        queryParams=parse_qs(addr.query),
    )
    res = dict(payload(response, "text/plain"), statusCode=status, statusMessage=HTTPStatus(status).phrase)
    return {
        "uuid": encoded(uuid.uuid5(uuid.NAMESPACE_URL, f"{VERSION}/{service}/{url}").bytes),
        "msgType": "rrpair",
        "ts": f"2026-01-01T00:00:{index:02d}Z",
        "duration": 10,
        "netinfo": {"upstream": {"hostname": addr.hostname, "port": 443}},
        "tags": {"proxyLocation": "out", "service": service},
        "resource": service,
        "direction": "OUT",
        "service": service,
        "namespace": "banking-app",
        "isTls": True,
        "l7protocol": "https",
        "network_address": addr.netloc + ":443",
        "command": method,
        "location": addr.path,
        "status": str(status),
        "http": {"req": req, "res": res},
    }


def matching(name):
    # Each dynamic endpoint has one response regardless of user, amount or prompt.
    if name == "accounts":
        return []
    chains = [
        {
            "extractor": {"type": "empty"},
            "transforms": [{"type": "delete_sig", "config": {"key": "http:requestBodyJSON"}}],
        }
    ]
    if name == "user":
        chains.append(
            {
                "filters": {
                    "filters": [
                        {
                            "include": True,
                            "operator": "REGEX",
                            "detectedLocation": "^/api/v3/breachedaccount/[^/]+$",
                        }
                    ]
                },
                "extractor": {"type": "http_url", "config": {"index": "3"}},
                "transforms": [{"type": "constant", "config": {"new": "demo"}}],
            }
        )
    return chains


def build(directory):
    for name, calls in FIXTURES.items():
        service = "banking-" + name
        raw = "".join(
            json.dumps(rrpair(service, i, *call), sort_keys=True) + "\n" for i, call in enumerate(calls)
        )
        chains = matching(name)
        snapshot = str(uuid.uuid5(uuid.NAMESPACE_URL, raw + json.dumps(chains, sort_keys=True)))
        if directory:
            target = directory / "snapshots" / snapshot
            target.mkdir(parents=True)
            (target / "raw.jsonl").write_text(raw)
            target.with_suffix(".json").write_text(
                json.dumps(
                    {
                        "id": snapshot,
                        "status": "Complete",
                        "tokenizerConfig": {"responder": chains},
                        "meta": {"name": f"{VERSION}-{name}", "services": [service]},
                    }
                )
            )
        print(f"""---
apiVersion: speedscale.com/v1
kind: TrafficReplay
metadata:
  namespace: banking-app
  name: replay-{service}
spec:
  snapshotID: {snapshot}
  testConfigID: {VERSION}""")


if __name__ == "__main__":
    build(Path(sys.argv[1]) if len(sys.argv) > 1 else None)
