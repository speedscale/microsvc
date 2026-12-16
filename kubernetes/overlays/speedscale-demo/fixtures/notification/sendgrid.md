### REQUEST ###
```
POST https://api.sendgrid.com:443/v3/mail/send HTTP/1.1
Content-Type: application/json
```

```json
{
  "personalizations": [
    {
      "to": [
        {
          "email": "customer@example.com"
        }
      ]
    }
  ],
  "from": {
    "email": "alerts@example.com"
  },
  "subject": "Demo",
  "content": [
    {
      "type": "text/plain",
      "value": "Demo"
    }
  ]
}
```

### RESPONSE ###
```
HTTP/1.1 202 Accepted
Content-Type: text/plain
```

```
```

### METADATA ###
```
direction: OUT
uuid: 7a06b34e-8b46-549e-a1ad-6656a61611d4
ts: 2026-01-01T00:00:00Z
duration: 10ms
tags: service=banking-notification
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-notification","ts":"2026-01-01T00:00:00Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-notification"},"uuid":"egazTotGVJ6hrWZWphYR1A==","direction":"OUT","namespace":"banking-app","service":"banking-notification","command":"POST","location":"/v3/mail/send","status":"202","http":{"req":{"url":"/v3/mail/send","uri":"/v3/mail/send","version":"1.1","method":"POST","host":"api.sendgrid.com"},"res":{"contentType":"text/plain","statusCode":202,"statusMessage":"Accepted"}},"netinfo":{"upstream":{"port":443,"hostname":"api.sendgrid.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
