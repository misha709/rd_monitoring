curl -X POST http://localhost:54141/v1/traces \
  -H "Content-Type: application/json" \
  -d '{
    "resourceSpans": [{
      "resource": { "attributes": [{ "key": "service.name", "value": { "stringValue": "demo-service" } }] },
      "scopeSpans": [{
        "scope": { "name": "demo-tracer" },
        "spans": [{
          "traceId": "4fd0b112a2b6456fbf82c74cbe3c7c9d",
          "spanId": "6e0c63257de34c92",
          "name": "demo-span",
          "kind": 1,
          "startTimeUnixNano": 1695850000000000000,
          "endTimeUnixNano": 1695850001000000000,
          "attributes": [{ "key": "http.method", "value": { "stringValue": "GET" } }]
        }]
      }]
    }]
  }'
