### REQUEST ###
```
POST https://minfraud.maxmind.com:443/minfraud/v2.0/score HTTP/1.1
Content-Type: application/json
```

```json
{
  "device": {
    "ip_address": "198.51.100.1"
  },
  "event": {
    "transaction_id": "demo"
  }
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "risk_score": 0.01
}
```

### METADATA ###
```
direction: OUT
uuid: f9aabdd7-757c-5968-96a6-224623bf6a7f
ts: 2026-01-01T00:00:02Z
duration: 10ms
tags: service=banking-fraud
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-fraud","ts":"2026-01-01T00:00:02Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-fraud"},"uuid":"+aq913V8WWiWpiJGI79qfw==","direction":"OUT","namespace":"banking-app","service":"banking-fraud","command":"POST","location":"/minfraud/v2.0/score","status":"200","http":{"req":{"url":"/minfraud/v2.0/score","uri":"/minfraud/v2.0/score","version":"1.1","method":"POST","host":"minfraud.maxmind.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"minfraud.maxmind.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
