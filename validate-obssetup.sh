#!/bin/bash

echo "=== OBSERVABILITY VALIDATION ==="
echo

echo "1. Checking Prometheus..."
PROMETHEUS_STATUS=$(curl -s http://localhost:9090/api/v1/query?query=up | jq '.status')
if [ "$PROMETHEUS_STATUS" == '"success"' ]; then
  echo "✅ Prometheus is accessible and returning data"
else
  echo "❌ Prometheus not accessible or error"
fi

echo
echo "2. Checking Grafana..."
GRAFANA_STATUS=$(curl -s http://localhost:3000/api/health | jq '.database')
if [ "$GRAFANA_STATUS" == '"ok"' ]; then
  echo "✅ Grafana is accessible and database is OK"
else
  echo "❌ Grafana not accessible or database issue"
fi

echo
echo "3. Checking Alertmanager..."
#ALERTMANAGER_ALERTS=$(curl -s http://localhost:9093/api/v1/alerts | jq '.status')
ALERTMANAGER_ALERTS=$(curl --no-progress-meter -o /dev/null -w "%{http_code}" "http://localhost:9093/api/v2/status")
if [ "$ALERTMANAGER_ALERTS" == "200" ]; then
  echo "✅ Alertmanager is accessible"
else
  echo "❌ Alertmanager not accessible"
fi

echo
echo "4. Checking PrometheusRule..."
RULE_COUNT=$(kubectl get prometheusrule -n monitoring --no-headers | wc -l)
if [ "$RULE_COUNT" -gt 0 ]; then
  echo "✅ PrometheusRule found: $RULE_COUNT rule(s)"
else
  echo "❌ No PrometheusRule found"
fi

echo
echo "5. Checking Prometheus Rules Loaded..."
#LOADED_RULES=$(curl -s http://localhost:9090/api/v1/rules | jq '.data.groups.rules | length')
LOADED_RULES=$(curl -s http://localhost:9090/api/v1/rules | jq '.data.groups | length')
if [ "$LOADED_RULES" -gt 0 ]; then
  echo "✅ Prometheus has loaded rules: $LOADED_RULES rule(s)"
else
  echo "❌ No rules loaded in Prometheus"
fi

echo
echo "6. Checking Pod Metrics..."
POD_COUNT=$(kubectl top pods -n default --no-headers 2>/dev/null | wc -l)
if [ "$POD_COUNT" -gt 0 ]; then
  echo "✅ Pod metrics available: $POD_COUNT pod(s)"
else
  echo "❌ No pod metrics available"
fi

echo
echo "=== END VALIDATION ==="
