### REQUEST ###
```
POST https://sandbox.plaid.com:443/sandbox/public_token/create HTTP/1.1
Content-Type: application/json
```

```json
{
  "institution_id": "ins_109508",
  "initial_products": [
    "transactions"
  ]
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "public_token": "demo-public"
}
```

### METADATA ###
```
direction: OUT
uuid: 0779f516-d836-573c-a820-264a6aedbf65
ts: 2026-01-01T00:00:00Z
duration: 10ms
tags: service=banking-accounts
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-accounts","ts":"2026-01-01T00:00:00Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-accounts"},"uuid":"B3n1Ftg2VzyoICZKau2/ZQ==","direction":"OUT","namespace":"banking-app","service":"banking-accounts","command":"POST","location":"/sandbox/public_token/create","status":"200","http":{"req":{"url":"/sandbox/public_token/create","uri":"/sandbox/public_token/create","version":"1.1","method":"POST","host":"sandbox.plaid.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"sandbox.plaid.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
