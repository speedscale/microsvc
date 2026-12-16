### REQUEST ###
```
POST https://api.openai.com:443/v1/chat/completions HTTP/1.1
Content-Type: application/json
```

```json
{
  "model": "gpt-4o-mini",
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
        "content": "Demo openai: Set a savings goal."
      }
    }
  ]
}
```

### METADATA ###
```
direction: OUT
uuid: cde8722c-861f-5300-8646-a72abe7825a6
ts: 2026-01-01T00:00:02Z
duration: 10ms
tags: service=banking-ai
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-ai","ts":"2026-01-01T00:00:02Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-ai"},"uuid":"zehyLIYfUwCGRqcqvnglpg==","direction":"OUT","namespace":"banking-app","service":"banking-ai","command":"POST","location":"/v1/chat/completions","status":"200","http":{"req":{"url":"/v1/chat/completions","uri":"/v1/chat/completions","version":"1.1","method":"POST","host":"api.openai.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"api.openai.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
