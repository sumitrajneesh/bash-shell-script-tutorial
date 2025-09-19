#!/bin/bash
# daily-deploy-check.sh
echo "🚀 Checking for pending deployments..."
# Check for new commits since last deploy
last_deploy=$(cat /tmp/last-deploy-commit 2>/dev/null || echo "HEAD~7")
new_commits=$(git rev-list --count $last_deploy..HEAD)
if [ $new_commits -gt 0 ]; then
    echo "📦 $new_commits new commits ready for deployment"
    
    # Run pre-deployment checks
    if make test && make security-scan; then
        echo "✅ All checks passed - safe to deploy"
        
        # Deploy to staging first
        if make deploy-staging; then
            sleep 60  # Let it warm up
            
            # Health check staging
            if curl -f http://staging.myapp.com/health; then
                echo "✅ Staging deployment successful"
                echo "Ready for production deployment"
            fi
        fi
    else
        echo "❌ Pre-deployment checks failed"
    fi
fi