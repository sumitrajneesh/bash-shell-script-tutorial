#!/bin/bash
# daily-metrics-check.sh
echo "📊 Checking system metrics..."
# Check CPU usage
cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
if (( $(echo "$cpu_usage > 80" | bc -l) )); then
    echo "🚨 High CPU usage: $cpu_usage%"
    curl -X POST -H 'Content-type: application/json' \
    --data '{"text":"🚨 High CPU usage detected: '"$cpu_usage"'%"}' \
    $SLACK_WEBHOOK_URL
fi
# Check memory usage
mem_usage=$(free | grep Mem | awk '{printf("%.1f", $3/$2 * 100.0)}')
if (( $(echo "$mem_usage > 85" | bc -l) )); then
    echo "🚨 High memory usage: $mem_usage%"
fi
# Check disk space
df -h | awk 'NR>1 {if($5+0 > 85) print "🚨 High disk usage on " $6 ": " $5}'
# Query Prometheus for application metrics
response_time=$(curl -s 'http://localhost:9090/api/v1/query?query=avg(http_request_duration_seconds)' | jq -r '.data.result[0].value[1]')
if (( $(echo "$response_time > 2.0" | bc -l) )); then
    echo "🚨 High response time: ${response_time}s"
fi