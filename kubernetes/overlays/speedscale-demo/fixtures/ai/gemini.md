### REQUEST ###
```
POST https://generativelanguage.googleapis.com:443/v1beta/models/gemini-2.0-flash:generateContent?key=dummy-disabled HTTP/1.1
Content-Type: application/json
```

```json
{
  "system_instruction": {
    "parts": [
      {
        "text": "Banking assistant"
      }
    ]
  },
  "contents": [
    {
      "role": "user",
      "parts": [
        {
          "text": "How can I save?"
        }
      ]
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
  "candidates": [
    {
      "content": {
        "parts": [
          {
            "text": "Demo gemini: Plan a budget."
          }
        ]
      }
    }
  ]
}
```

### METADATA ###
```
direction: OUT
uuid: 11257f82-5317-5c57-bc35-9d31493c2590
ts: 2026-01-01T00:00:01Z
duration: 10ms
tags: service=banking-ai
```

### INTERNAL - DO NOT MODIFY ###
```
json: {"msgType":"rrpair","resource":"banking-ai","ts":"2026-01-01T00:00:01Z","isTls":true,"l7protocol":"https","duration":10,"tags":{"proxyLocation":"out","service":"banking-ai"},"uuid":"ESV/glMXXFe8NZ0xSTwlkA==","direction":"OUT","namespace":"banking-app","service":"banking-ai","command":"POST","location":"/v1beta/models/gemini-2.0-flash:generateContent","status":"200","http":{"req":{"url":"/v1beta/models/gemini-2.0-flash:generateContent","uri":"/v1beta/models/gemini-2.0-flash:generateContent?key=dummy-disabled","version":"1.1","method":"POST","host":"generativelanguage.googleapis.com"},"res":{"contentType":"application/json","statusCode":200,"statusMessage":"OK"}},"netinfo":{"upstream":{"port":443,"hostname":"generativelanguage.googleapis.com"}}}
```
<!-- speedscale rrpair markdown v2.1 -->
