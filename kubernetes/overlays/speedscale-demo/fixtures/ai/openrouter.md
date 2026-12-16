### REQUEST ###
```
POST https://openrouter.ai:443/api/v1/chat/completions HTTP/1.1
Content-Type: application/json
```

```json
{
  "model": "mistralai/mistral-small-3.2-24b-instruct",
  "max_tokens": 1024,
  "messages": [
    {
      "role": "system",
      "content": "Banking assistant"
    },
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
  "choices": [
    {
      "message": {
        "role": "assistant",
        "content": "Demo openrouter: Set a savings goal."
      }
    }
  ]
}
```

### METADATA ###
```
direction: OUT
uuid: 346d1b38-a9c5-5830-a7ed-8bc919593888
ts: 2026-01-01T00:00:04Z
duration: 10ms
tags: service=banking-ai
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-ai","ts":"2026-01-01T00:00:04Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-ai"},"uuid":"NG0bOKnFWDCn7YvJGVk4iA==","direction":"OUT","namespace":"banking-app","service":"banking-ai","command":"POST","location":"/api/v1/chat/completions","status":"200","http":{"req":{"url":"/api/v1/chat/completions","uri":"/api/v1/chat/completions","version":"1.1","method":"POST","host":"openrouter.ai"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"openrouter.ai"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
