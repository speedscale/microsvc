### REQUEST ###
```
GET https://openexchangerates.org:443/api/latest.json?app_id=demo_app_id&base=USD HTTP/1.1
```

```
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "base": "USD",
  "rates": {
    "EUR": 0.9
  }
}
```

### METADATA ###
```
direction: OUT
uuid: 2e2989ce-bb2b-5205-9d38-f5ee59151742
ts: 2026-01-01T00:00:03Z
duration: 10ms
tags: service=banking-accounts
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-accounts","ts":"2026-01-01T00:00:03Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-accounts"},"uuid":"LimJzrsrUgWdOPXuWRUXQg==","direction":"OUT","namespace":"banking-app","service":"banking-accounts","command":"GET","location":"/api/latest.json","status":"200","http":{"req":{"url":"/api/latest.json","uri":"/api/latest.json?app_id=demo_app_id&base=USD","version":"1.1","method":"GET","host":"openexchangerates.org"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"openexchangerates.org"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
