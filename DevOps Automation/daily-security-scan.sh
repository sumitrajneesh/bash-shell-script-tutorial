#!/bin/bash
# daily-security-scan.sh
echo "🔒 Running daily security scans..."
# Scan container images
images=$(docker images --format "{{.Repository}}:{{.Tag}}" | grep -v "<none>")
for image in $images; do
    echo "Scanning $image..."
    trivy image --severity HIGH,CRITICAL $image > /tmp/scan-$image.log 2>&1
    
    if [ $? -ne 0 ]; then
        echo "🚨 Vulnerabilities found in $image"
        # Send summary to security channel
        curl -X POST -H 'Content-type: application/json' \
        --data '{"text":"🚨 High/Critical vulnerabilities found in '"$image"'"}' \
        $SECURITY_SLACK_WEBHOOK
    fi
done
# Scan filesystem for secrets
echo "Checking for exposed secrets..."
find /opt/apps -name "*.env" -o -name "*.config" | xargs grep -l "password\|secret\|key" > /tmp/secret-scan.log
if [ -s /tmp/secret-scan.log ]; then
    echo "⚠️ Potential secrets found in config files"
fi