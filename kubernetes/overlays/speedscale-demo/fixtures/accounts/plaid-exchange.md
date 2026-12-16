### REQUEST ###
```
POST https://sandbox.plaid.com:443/item/public_token/exchange HTTP/1.1
Content-Type: application/json
```

```json
{
  "public_token": "demo-public"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "access_token": "demo-access"
}
```

### METADATA ###
```
direction: OUT
uuid: bc051a25-2618-54fd-85f4-82d151073859
ts: 2026-01-01T00:00:01Z
duration: 10ms
tags: service=banking-accounts
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-accounts","ts":"2026-01-01T00:00:01Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-accounts"},"uuid":"vAUaJSYYVP2F9ILRUQc4WQ==","direction":"OUT","namespace":"banking-app","service":"banking-accounts","command":"POST","location":"/item/public_token/exchange","status":"200","http":{"req":{"url":"/item/public_token/exchange","uri":"/item/public_token/exchange","version":"1.1","method":"POST","host":"sandbox.plaid.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"sandbox.plaid.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
