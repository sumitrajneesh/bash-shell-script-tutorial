#1. Automate Repetitive Tasks First

# 0 7 * * * /home/user/scripts/daily-health-check.sh >> /var/log/morning-checks.log 2>&1
# Enhanced version
#!/bin/bash
critical_services=("nginx" "postgresql" "redis" "docker" "rabbitmq" "prometheus" "grafana")
optional_services=("jenkins" "sonarqube")
for service in "${critical_services[@]}"; do
    if ! systemctl is-active --quiet $service; then
        echo "🚨 CRITICAL: $service is down!"
        systemctl restart $service
        # Send alert to Slack
        curl -X POST -H 'Content-type: application/json' \
        --data '{"text":"🚨 Service '"$service"' was down and restarted"}' \
        $SLACK_WEBHOOK_URL
    fi
done