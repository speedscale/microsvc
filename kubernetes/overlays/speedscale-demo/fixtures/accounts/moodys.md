### REQUEST ###
```
GET https://api.ratings.moodys.com:443/research/v1/ratings?identifier=test HTTP/1.1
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
  "ratings": [
    {
      "rating": "A1"
    }
  ]
}
```

### METADATA ###
```
direction: OUT
uuid: 2231849d-117b-58f0-b808-6bd49bf07947
ts: 2026-01-01T00:00:04Z
duration: 10ms
tags: service=banking-accounts
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-accounts","ts":"2026-01-01T00:00:04Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-accounts"},"uuid":"IjGEnRF7WPC4CGvUm/B5Rw==","direction":"OUT","namespace":"banking-app","service":"banking-accounts","command":"GET","location":"/research/v1/ratings","status":"200","http":{"req":{"url":"/research/v1/ratings","uri":"/research/v1/ratings?identifier=test","version":"1.1","method":"GET","host":"api.ratings.moodys.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.ratings.moodys.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
