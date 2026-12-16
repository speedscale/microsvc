### REQUEST ###
```
POST https://sandbox.socure.com:443/api/3.0/EmailAuthScore HTTP/1.1
Content-Type: application/json
```

```json
{
  "modules": [
    "emailrisk"
  ],
  "email": "harper.clark.001@northbridge.example"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "status": "success"
}
```

### METADATA ###
```
direction: OUT
uuid: 3721426f-84d1-5de7-a3ef-03fc213886e3
ts: 2026-01-01T00:00:00Z
duration: 10ms
tags: service=banking-user
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-user","ts":"2026-01-01T00:00:00Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-user"},"uuid":"NyFCb4TRXeej7wP8ITiG4w==","direction":"OUT","namespace":"banking-app","service":"banking-user","command":"POST","location":"/api/3.0/EmailAuthScore","status":"200","http":{"req":{"url":"/api/3.0/EmailAuthScore","uri":"/api/3.0/EmailAuthScore","version":"1.1","method":"POST","host":"sandbox.socure.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"sandbox.socure.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
