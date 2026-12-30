"""Expand the public, de-identified gateway sample into proxymock HTTP pairs."""

import base64
import csv
import hashlib
import json
import sys
from datetime import datetime, timedelta
from http import HTTPStatus
from pathlib import Path
from uuid import UUID


def encode(value):
    return base64.b64encode(value.encode()).decode()


# The replay blueprint replaces the placeholder signature and expiration.
TOKEN = ".".join([
    encode('{"alg":"HS256"}').rstrip("="),
    encode('{"sub":"example","userId":"42","iat":1,"exp":3601}').rstrip("="),
    "REDACTED",
])
AUTH = {"string": TOKEN, "invalid": "invalid.expired.token", "none": ""}
HOSTS = {"accounts": "banking-accounts", "transactions": "banking-transactions", "users": "banking-user"}


def expand(root, index, row):
    direction, method, uri, body_id, token, status = row
    inbound = direction == "IN"
    path, _, query = uri.partition("?")
    host = "banking-gateway" if inbound else HOSTS[path.split("/")[2]]
    port = 8080 if inbound else 80
    directory = root / ("localhost" if inbound else host)
    directory.mkdir(exist_ok=True)
    uid = str(UUID(int=index))
    ts = (datetime(2025, 1, 1) + timedelta(milliseconds=index)).isoformat(timespec="milliseconds") + "Z"
    body = json.dumps({"sample": int(body_id)}) if body_id else ""
    headers = [f"{method} http://{host}:{port}{uri} HTTP/1.1", f"Host: {host}:{port}"]
    if AUTH[token]:
        headers.append("Authorization: Bearer " + AUTH[token])
    signature = {"http:host": host, "http:method": method, "http:url": path}
    if query:
        key, value = query.split("=")
        signature["http:queryparams:" + key] = value
    else:
        signature["http:queryparams"] = ""
    if body:
        headers.append("Content-Type: application/json")
        signature["http:requestBodyJSON"] = body
    message = status + " " + HTTPStatus(int(status)).phrase
    pair = {
        "msgType": "rrpair", "resource": "banking-gateway", "service": "banking-gateway",
        "direction": direction, "uuid": uid, "ts": ts, "l7protocol": "http", "tech": "JSON",
        "command": method, "location": path, "status": status, "duration": 1, "elapsed": "0.001s",
        "http": {
            "req": {"url": path, "uri": uri, "version": "1.1", "method": method, "host": host},
            "res": {"contentType": "application/json", "statusCode": int(status), "statusMessage": message},
        },
        "netinfo": {
            "direction": "INGRESS" if inbound else "EGRESS",
            "upstream": {"ipAddress": "127.0.0.1", "port": port, "hostname": host},
            "downstream": {"ipAddress": "127.0.0.1", "port": 12345},
        },
        "signature": {key: encode(value) for key, value in signature.items()},
    }
    fence = "```"
    sections = [
        ("REQUEST", "\n".join(headers), body),
        ("RESPONSE", "HTTP/1.1 " + message + "\nContent-Type: application/json", "{}"),
        ("SIGNATURE", "\n".join(f"{k} is {v or '-NONE-'}" for k, v in sorted(signature.items()))),
        ("METADATA", f"direction: {direction}\nuuid: {uid}\nts: {ts}\nduration: 1ms\nelapsed: 1ms"),
        ("INTERNAL - DO NOT MODIFY", "json: " + json.dumps(pair, separators=(",", ":"))),
    ]
    lines = []
    for label, block, *payload in sections:
        lines.extend([f"### {label} ###", fence, block, fence, ""])
        if payload:
            lines.extend([fence + ("json" if payload[0] else ""), *payload, fence, ""])
    lines[-1] = "<!-- speedscale rrpair markdown v2.1 -->"
    (directory / f"{index:05d}-{uid}.md").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    target = Path(sys.argv[1])
    target.mkdir()
    sample = Path(__file__).with_name("traffic.csv")
    if hashlib.sha256(sample.read_bytes()).hexdigest() != "b4758e6223116f79142a04deafe7b086c440b78bd24eaae7f759c387d0e8efbf":
        sys.exit("Unexpected gateway recording")
    with sample.open() as f:
        rows = csv.reader(f)
        next(rows)
        for i, row in enumerate(rows, 1):
            expand(target, i, row)
