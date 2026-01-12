#!/bin/bash

# Script to check if project is ready for deployment

echo "🔍 Checking Deployment Readiness..."
echo "===================================="

ERRORS=0

# Check if model files exist
echo ""
echo "📦 Checking Model Files..."
MODEL_DIR="breast_cancer_backend/models"
REQUIRED_FILES=("breast_cancer_blood_model.pkl" "blood_scaler.pkl" "breast_cancer_model.pth")

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$MODEL_DIR/$file" ]; then
        SIZE=$(du -h "$MODEL_DIR/$file" | cut -f1)
        echo "✅ $file ($SIZE)"
    else
        echo "❌ $file - MISSING!"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check if deployment files exist
echo ""
echo "📄 Checking Deployment Files..."
DEPLOYMENT_FILES=("Dockerfile.render" "render.yaml" "railway.json" "breast_cancer_backend/requirements-deploy.txt")

for file in "${DEPLOYMENT_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "⚠️  $file - Not found (optional)"
    fi
done

# Check if code has relative paths (not hardcoded)
echo ""
echo "🔍 Checking Code Configuration..."
if grep -r "D:\\\\Breast Cancer Detection" breast_cancer_backend/ 2>/dev/null; then
    echo "❌ Found hardcoded Windows paths!"
    ERRORS=$((ERRORS + 1))
else
    echo "✅ No hardcoded paths found"
fi

# Check if frontend config exists
if [ -f "frontendmini/src/config.js" ]; then
    echo "✅ Frontend config.js exists"
else
    echo "❌ Frontend config.js missing!"
    ERRORS=$((ERRORS + 1))
fi

# Check if health endpoint exists
if grep -q "/health" breast_cancer_backend/app.py; then
    echo "✅ Health endpoint configured"
else
    echo "⚠️  Health endpoint not found"
fi

# Summary
echo ""
echo "===================================="
if [ $ERRORS -eq 0 ]; then
    echo "✅ Project is ready for deployment!"
    echo ""
    echo "Next steps:"
    echo "1. Push code to GitHub"
    echo "2. Follow deploy-to-render.md guide"
else
    echo "❌ Found $ERRORS issue(s) that need to be fixed"
    echo ""
    echo "Please fix the issues above before deploying"
fi
