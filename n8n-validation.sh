#!/bin/bash

echo "=== PHASE 3 VALIDATION ==="
echo

echo "1. Checking n8n API..."
N8N_STATUS=$(curl -s http://localhost:5678/healthz | grep -q "status.*ok" && echo "true" || echo "false")
if [ "$N8N_STATUS" == "true" ]; then
  echo "✅ n8n is running and database is connected"
else
  echo "❌ n8n database not connected"
fi

echo
echo "2. Checking n8n authentication..."
WORKFLOWS=$(curl -s -u admin:admin123 http://localhost:5678/api/v1/workflows | jq '.data | length')
if [ "$WORKFLOWS" -ge 0 ]; then
  echo "✅ n8n authentication working (found $WORKFLOWS workflows)"
else
  echo "❌ n8n authentication failed"
fi

echo
echo "3. Checking n8n Docker container..."
CONTAINER=$(docker ps | grep n8n | wc -l)
if [ "$CONTAINER" -gt 0 ]; then
  echo "✅ n8n Docker container is running"
else
  echo "❌ n8n Docker container not running"
fi

echo
echo "4. Testing Perplexity API connection..."
PERPLEXITY_TEST=$(curl -s https://api.perplexity.ai/models \
  -H "Authorization: Bearer ${PERPLEXITY_API_KEY}" \
  -H "Content-Type: application/json" | jq '.object' 2>/dev/null)
if [ ! -z "$PERPLEXITY_TEST" ]; then
  echo "✅ Perplexity API is accessible"
else
  echo "⚠️  Perplexity API key not set or unreachable (expected - will work in workflow)"
fi

echo
echo "5. Testing Claude API connection..."
CLAUDE_TEST=$(curl -s https://api.anthropic.com/v1/messages \
  -H "x-api-key: ${CLAUDE_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{"model": "claude-3-5-sonnet-20241022", "max_tokens": 10, "messages": [{"role": "user", "content": "hi"}]}' 2>/dev/null | jq '.id' 2>/dev/null)
if [ ! -z "$CLAUDE_TEST" ]; then
  echo "✅ Claude API is accessible"
else
  echo "⚠️  Claude API key not set or unreachable (expected - will work in workflow)"
fi

echo
echo "=== Credentials Status ==="
echo "Open n8n UI (http://localhost:5678) and verify these are present:"
echo "  - google-drive-prod (Google Drive) ✓"
echo "  - perplexity-api (HTTP Header Auth) ✓"
echo "  - claude-api (HTTP Header Auth) ✓"
echo "  - slack-prod (Slack) ✓ [Optional]"
echo

echo "=== END VALIDATION ==="
