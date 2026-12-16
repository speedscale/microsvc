### REQUEST ###
```
POST https://netverify.com:443/api/v4/initiate HTTP/1.1
Content-Type: application/json
```

```json
{
  "customerInternalReference": "apex-user-1",
  "userReference": "harper.clark.001@northbridge.example"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "transactionReference": "demo"
}
```

### METADATA ###
```
direction: OUT
uuid: 3c5e997c-9882-530e-a5ba-850cab3b58e5
ts: 2026-01-01T00:00:01Z
duration: 10ms
tags: service=banking-user
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-user","ts":"2026-01-01T00:00:01Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-user"},"uuid":"PF6ZfJiCUw6luoUMqztY5Q==","direction":"OUT","namespace":"banking-app","service":"banking-user","command":"POST","location":"/api/v4/initiate","status":"200","http":{"req":{"url":"/api/v4/initiate","uri":"/api/v4/initiate","version":"1.1","method":"POST","host":"netverify.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"netverify.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
