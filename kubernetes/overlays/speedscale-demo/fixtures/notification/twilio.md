### REQUEST ###
```
POST https://api.twilio.com:443/2010-04-01/Accounts/ACdummydummydummydummydummydummy00/Messages.json HTTP/1.1
Content-Type: application/x-www-form-urlencoded
```

```json
{
  "Body": "Demo",
  "From": "+15550100100",
  "To": "+15550100101"
}
```

### RESPONSE ###
```
HTTP/1.1 201 Created
Content-Type: application/json
```

```json
{
  "sid": "SMdemo",
  "status": "queued"
}
```

### METADATA ###
```
direction: OUT
uuid: 9a014b0a-8c3a-5306-8b76-d8822123562c
ts: 2026-01-01T00:00:01Z
duration: 10ms
tags: service=banking-notification
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-notification","ts":"2026-01-01T00:00:01Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-notification"},"uuid":"mgFLCow6UwaLdtiCISNWLA==","direction":"OUT","namespace":"banking-app","service":"banking-notification","command":"POST","location":"/2010-04-01/Accounts/ACdummydummydummydummydummydummy00/Messages.json","status":"201","http":{"req":{"url":"/2010-04-01/Accounts/ACdummydummydummydummydummydummy00/Messages.json","uri":"/2010-04-01/Accounts/ACdummydummydummydummydummydummy00/Messages.json","version":"1.1","method":"POST","host":"api.twilio.com"},"res":{"contentType":"application/json","statusCode":201,"statusMessage":"Created"}},"netinfo":{"upstream":{"port":443,"hostname":"api.twilio.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
