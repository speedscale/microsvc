### REQUEST ###
```
POST https://sandbox.plaid.com:443/accounts/balance/get HTTP/1.1
Content-Type: application/json
```

```json
{
  "access_token": "demo-access"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "accounts": [
    {
      "account_id": "demo",
      "balances": {
        "available": 100,
        "iso_currency_code": "USD"
      }
    }
  ]
}
```

### METADATA ###
```
direction: OUT
uuid: c222ad77-a76b-5eac-b7ab-5b27dc785221
ts: 2026-01-01T00:00:02Z
duration: 10ms
tags: service=banking-accounts
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-accounts","ts":"2026-01-01T00:00:02Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-accounts"},"uuid":"wiKtd6drXqy3q1sn3HhSIQ==","direction":"OUT","namespace":"banking-app","service":"banking-accounts","command":"POST","location":"/accounts/balance/get","status":"200","http":{"req":{"url":"/accounts/balance/get","uri":"/accounts/balance/get","version":"1.1","method":"POST","host":"sandbox.plaid.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"sandbox.plaid.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
