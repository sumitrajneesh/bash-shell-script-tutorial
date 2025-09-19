#!/bin/bash
# terraform-drift-check.sh
echo "🏗️ Checking infrastructure drift..."
cd /opt/terraform/production
terraform plan -detailed-exitcode > /tmp/terraform-plan.log 2>&1
case $? in
    0)
        echo "✅ No infrastructure drift detected"
        ;;
    1)
        echo "❌ Terraform plan failed - check configuration"
        cat /tmp/terraform-plan.log
        ;;
    2)
        echo "⚠️ Infrastructure drift detected!"
        echo "Planned changes:"
        terraform plan -no-color
        # Alert the team
        curl -X POST -H 'Content-type: application/json' \
        --data '{"text":"⚠️ Infrastructure drift detected in production"}' \
        $SLACK_WEBHOOK_URL
        ;;
esac