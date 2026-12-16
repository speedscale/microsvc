### REQUEST ###
```
POST https://api.anthropic.com:443/v1/messages HTTP/1.1
Content-Type: application/json
```

```json
{
  "model": "claude-sonnet-4-20250514",
  "max_tokens": 1024,
  "system": "Banking assistant",
  "messages": [
    {
      "role": "user",
      "content": "How can I save?"
    }
  ]
}
```

### RESPONSE ###
```
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "content": [
    {
      "type": "text",
      "text": "Demo anthropic: Track spending."
    }
  ]
}
```

### METADATA ###
```
direction: OUT
uuid: 9130508f-4b89-5b0a-b5d8-5b192cd817c5
ts: 2026-01-01T00:00:00Z
duration: 10ms
tags: service=banking-ai
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-ai","ts":"2026-01-01T00:00:00Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-ai"},"uuid":"kTBQj0uJWwq12FsZLNgXxQ==","direction":"OUT","namespace":"banking-app","service":"banking-ai","command":"POST","location":"/v1/messages","status":"200","http":{"req":{"url":"/v1/messages","uri":"/v1/messages","version":"1.1","method":"POST","host":"api.anthropic.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.anthropic.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
