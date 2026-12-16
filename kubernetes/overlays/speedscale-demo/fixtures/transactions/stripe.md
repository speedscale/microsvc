### REQUEST ###
```
POST https://api.stripe.com:443/v1/payment_intents HTTP/1.1
Content-Type: application/x-www-form-urlencoded
```

```json
{
  "amount": "10",
  "currency": "usd",
  "payment_method_types[]": "card"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "id": "pi_demo",
  "status": "succeeded"
}
```

### METADATA ###
```
direction: OUT
uuid: 5282a5c2-4763-564e-91f8-1c48fd2adca1
ts: 2026-01-01T00:00:00Z
duration: 10ms
tags: service=banking-transactions
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-transactions","ts":"2026-01-01T00:00:00Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-transactions"},"uuid":"UoKlwkdjVk6R+BxI/SrcoQ==","direction":"OUT","namespace":"banking-app","service":"banking-transactions","command":"POST","location":"/v1/payment_intents","status":"200","http":{"req":{"url":"/v1/payment_intents","uri":"/v1/payment_intents","version":"1.1","method":"POST","host":"api.stripe.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.stripe.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
