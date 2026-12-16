### REQUEST ###
```
POST https://api.sift.com:443/v205/events HTTP/1.1
Content-Type: application/json
```

```json
{
  "$api_key": "dummy-disabled",
  "$type": "$transaction",
  "$amount": 10000000,
  "$user_id": "1",
  "$currency_code": "USD",
  "$transaction_id": "demo",
  "$mcc": "transfer"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "status": 0
}
```

### METADATA ###
```
direction: OUT
uuid: 7fd338a9-c19f-5aff-9cc7-fc591411bdb9
ts: 2026-01-01T00:00:01Z
duration: 10ms
tags: service=banking-fraud
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-fraud","ts":"2026-01-01T00:00:01Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-fraud"},"uuid":"f9M4qcGfWv+cx/xZFBG9uQ==","direction":"OUT","namespace":"banking-app","service":"banking-fraud","command":"POST","location":"/v205/events","status":"200","http":{"req":{"url":"/v205/events","uri":"/v205/events","version":"1.1","method":"POST","host":"api.sift.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.sift.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
