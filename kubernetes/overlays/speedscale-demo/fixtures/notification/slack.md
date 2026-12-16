### REQUEST ###
```
POST https://hooks.slack.com:443/services/SET/VIA/SECRET HTTP/1.1
Content-Type: application/json
```

```json
{
  "text": "Demo",
  "channel": "#transaction-alerts",
  "username": "apex-banking-bot"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: text/plain
```

```
ok
```

### METADATA ###
```
direction: OUT
uuid: 68512595-c8db-5e6b-9350-da4d87900ddb
ts: 2026-01-01T00:00:02Z
duration: 10ms
tags: service=banking-notification
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-notification","ts":"2026-01-01T00:00:02Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-notification"},"uuid":"aFEllcjbXmuTUNpNh5AN2w==","direction":"OUT","namespace":"banking-app","service":"banking-notification","command":"POST","location":"/services/SET/VIA/SECRET","status":"200","http":{"req":{"url":"/services/SET/VIA/SECRET","uri":"/services/SET/VIA/SECRET","version":"1.1","method":"POST","host":"hooks.slack.com"},"res":{"contentType":"text/plain","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"hooks.slack.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
