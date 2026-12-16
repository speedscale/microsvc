### REQUEST ###
```
POST https://api.complyadvantage.com:443/searches HTTP/1.1
Content-Type: application/json
```

```json
{
  "search_term": "Transfer 1 to 2",
  "search_type": "individual",
  "fuzziness": 0.6
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "content": {
    "data": {
      "total_matches": 0,
      "risk_level": "low"
    }
  }
}
```

### METADATA ###
```
direction: OUT
uuid: d332b1c9-8bdd-57f4-902c-9adaffb4157f
ts: 2026-01-01T00:00:02Z
duration: 10ms
tags: service=banking-transactions
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-transactions","ts":"2026-01-01T00:00:02Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-transactions"},"uuid":"0zKxyYvdV/SQLJra/7QVfw==","direction":"OUT","namespace":"banking-app","service":"banking-transactions","command":"POST","location":"/searches","status":"200","http":{"req":{"url":"/searches","uri":"/searches","version":"1.1","method":"POST","host":"api.complyadvantage.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.complyadvantage.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
