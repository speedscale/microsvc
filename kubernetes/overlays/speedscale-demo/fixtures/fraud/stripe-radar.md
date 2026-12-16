### REQUEST ###
```
POST https://api.stripe.com:443/v1/radar/value_list_items HTTP/1.1
Content-Type: application/x-www-form-urlencoded
```

```json
{
  "value": "1",
  "value_list": "rsl_fraud_demo"
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "id": "rsli_demo"
}
```

### METADATA ###
```
direction: OUT
uuid: f56565c9-5dcf-5c71-9130-7bdd81a62760
ts: 2026-01-01T00:00:00Z
duration: 10ms
tags: service=banking-fraud
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-fraud","ts":"2026-01-01T00:00:00Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-fraud"},"uuid":"9WVlyV3PXHGRMHvdgaYnYA==","direction":"OUT","namespace":"banking-app","service":"banking-fraud","command":"POST","location":"/v1/radar/value_list_items","status":"200","http":{"req":{"url":"/v1/radar/value_list_items","uri":"/v1/radar/value_list_items","version":"1.1","method":"POST","host":"api.stripe.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.stripe.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
