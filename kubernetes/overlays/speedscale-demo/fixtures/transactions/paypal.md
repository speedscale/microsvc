### REQUEST ###
```
POST https://api-m.sandbox.paypal.com:443/v2/checkout/orders HTTP/1.1
Content-Type: application/json
```

```json
{
  "intent": "CAPTURE",
  "purchase_units": [
    {
      "amount": {
        "currency_code": "USD",
        "value": "10.00"
      }
    }
  ]
}
```

### RESPONSE ###
```
HTTP/1.1 201 Created
Content-Type: application/json
```

```json
{
  "id": "demo-order",
  "status": "CREATED"
}
```

### METADATA ###
```
direction: OUT
uuid: 12efab68-5df0-5e0d-81a1-47c8a07a2513
ts: 2026-01-01T00:00:01Z
duration: 10ms
tags: service=banking-transactions
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-transactions","ts":"2026-01-01T00:00:01Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-transactions"},"uuid":"Eu+raF3wXg2BoUfIoHolEw==","direction":"OUT","namespace":"banking-app","service":"banking-transactions","command":"POST","location":"/v2/checkout/orders","status":"201","http":{"req":{"url":"/v2/checkout/orders","uri":"/v2/checkout/orders","version":"1.1","method":"POST","host":"api-m.sandbox.paypal.com"},"res":{"contentType":"application/json","statusCode":201,"statusMessage":"Created"}},"netinfo":{"upstream":{"port":443,"hostname":"api-m.sandbox.paypal.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
