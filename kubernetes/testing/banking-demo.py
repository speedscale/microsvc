"""Run inside banking-ai after verifying routing for all six deployments."""

import base64
import gzip
import http.client
import json
import socket
import ssl
import sys
import time
import uuid

import httpx


def payload(message, compressed):
    body = base64.b64decode(message.get("bodyBase64", ""))
    if body and compressed == "gzip":
        body = gzip.decompress(body)
    if message.get("headers", {}).get("Content-Type") == ["application/json"]:
        return json.loads(body)
    return body.decode()


def check_mock(ip, url, body, expected, status=200):
    host, path = url.split("/", 1)
    headers = {}
    if body is not None:
        if isinstance(body, str):
            headers["Content-Type"] = "application/x-www-form-urlencoded"
        else:
            headers["Content-Type"] = "application/json"
            body = json.dumps(body)

    # Pin the connection to the responder while preserving TLS SNI and Host.
    conn = http.client.HTTPSConnection(host, timeout=10)
    with socket.create_connection((ip, 443), timeout=10) as sock:
        conn.sock = ssl.create_default_context().wrap_socket(sock, server_hostname=host)
        try:
            conn.request("GET" if body is None else "POST", "/" + path, body, headers)
            response = conn.getresponse()
            data = response.read().decode()
            miss = expected is None
            assert response.getheader("X-Speedscale-Cache-Miss") == str(miss).lower(), url
            assert response.status == status, (url, response.status, data[:250])
            if miss:
                assert not data, url
            else:
                assert (data if isinstance(expected, str) else json.loads(data)) == expected, url
        finally:
            conn.close()


def workflow():
    with httpx.Client(base_url="http://banking-frontend/api/", timeout=30) as client:

        def post(path, **body):
            response = client.post(path, json=body)
            response.raise_for_status()
            return response.json()

        user = "fixture" + uuid.uuid4().hex[:10]
        password = uuid.uuid4().hex + "Aa1!"
        post("users/register", username=user, password=password, email=user + "@example.com")
        token = post("users/login", usernameOrEmail=user, password=password)["token"]
        client.headers["Authorization"] = "Bearer " + token
        checking = post("accounts", accountType="CHECKING", initialBalance=100)["id"]
        savings = post("accounts", accountType="SAVINGS", initialBalance=20)["id"]
        transfer = post(
            "transactions/transfer",
            fromAccountId=checking,
            toAccountId=savings,
            amount=10,
            description="Fixture check",
        )
        assert transfer["status"] == "COMPLETED", transfer
        for account, balance in [(checking, 90), (savings, 30)]:
            result = client.get(f"accounts/{account}/balance").raise_for_status().json()
            assert result["balance"] == balance, result
        print("Transfer passed compliance and both balances changed.")

        url = f"http://banking-notification/notifications/{transfer['userId']}"
        for _ in range(30):
            events = httpx.get(url, timeout=5).raise_for_status().json()
            if any(event["transaction_id"] == transfer["id"] for event in events):
                break
            time.sleep(1)
        else:
            raise AssertionError("Notification service did not consume the transfer event")
        print("Notification service consumed the transfer event.")

        replies = post("ai/chat", message="Help me plan my savings.")["results"]
        assert {item["provider"] for item in replies} == {
            "anthropic",
            "gemini",
            "openai",
            "openrouter",
            "xai",
        }
        for item in replies:
            assert not item["error"] and item["message"].startswith(f"Demo {item['provider']}:"), item
        print("Received all five synthetic provider replies through the frontend.")


fixtures, responders = json.loads(sys.argv[1]), json.loads(sys.argv[2])
assert len(fixtures) == 22, "Expected all 22 banking RRPairs"
for service, ip in responders.items():
    calls = [pair for pair in fixtures if pair["service"] == f"banking-{service}"]
    assert calls, service
    for pair in calls:
        req, res = pair["http"]["req"], pair["http"]["res"]
        body = None if req["method"] == "GET" else payload(req, pair["compressed"])
        expected = payload(res, pair["compressed"])
        check_mock(ip, req["host"] + req["uri"], body, expected, res["statusCode"])
    print(f"{service} returned {len(calls)} expected mock responses.")

check_mock(responders["user"], "haveibeenpwned.com/api/v3/breachedaccount/another@example.com", None, [])
assert socket.gethostbyname("api.openai.com") == responders["ai"]
check_mock(responders["ai"], "api.openai.com/v1/unmatched-banking-demo", {"model": "demo"}, None, 404)
print("Unmatched request returned 404.")
workflow()
