### REQUEST ###
```
GET https://haveibeenpwned.com:443/api/v3/breachedaccount/harper.clark.001@northbridge.example HTTP/1.1
```

```
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
[]
```

### METADATA ###
```
direction: OUT
uuid: 6fe5df89-4a60-51b3-84a9-f75dc3128743
ts: 2026-01-01T00:00:02Z
duration: 10ms
tags: service=banking-user
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-user","ts":"2026-01-01T00:00:02Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-user"},"uuid":"b+XfiUpgUbOEqfddwxKHQw==","direction":"OUT","namespace":"banking-app","service":"banking-user","command":"GET","location":"/api/v3/breachedaccount/harper.clark.001@northbridge.example","status":"200","http":{"req":{"url":"/api/v3/breachedaccount/harper.clark.001@northbridge.example","uri":"/api/v3/breachedaccount/harper.clark.001@northbridge.example","version":"1.1","method":"GET","host":"haveibeenpwned.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"haveibeenpwned.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
