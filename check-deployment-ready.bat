@echo off
REM Script to check if project is ready for deployment (Windows)

echo 🔍 Checking Deployment Readiness...
echo ====================================

set ERRORS=0

REM Check if model files exist
echo.
echo 📦 Checking Model Files...
if exist "breast_cancer_backend\models\breast_cancer_blood_model.pkl" (
    echo ✅ breast_cancer_blood_model.pkl
) else (
    echo ❌ breast_cancer_blood_model.pkl - MISSING!
    set /a ERRORS+=1
)

if exist "breast_cancer_backend\models\blood_scaler.pkl" (
    echo ✅ blood_scaler.pkl
) else (
    echo ❌ blood_scaler.pkl - MISSING!
    set /a ERRORS+=1
)

if exist "breast_cancer_backend\models\breast_cancer_model.pth" (
    echo ✅ breast_cancer_model.pth
) else (
    echo ❌ breast_cancer_model.pth - MISSING!
    set /a ERRORS+=1
)

REM Check if deployment files exist
echo.
echo 📄 Checking Deployment Files...
if exist "Dockerfile.render" (
    echo ✅ Dockerfile.render
) else (
    echo ⚠️  Dockerfile.render - Not found
)

if exist "render.yaml" (
    echo ✅ render.yaml
) else (
    echo ⚠️  render.yaml - Not found
)

if exist "breast_cancer_backend\requirements-deploy.txt" (
    echo ✅ requirements-deploy.txt
) else (
    echo ⚠️  requirements-deploy.txt - MISSING!
    set /a ERRORS+=1
)

REM Check if frontend config exists
echo.
echo 🔍 Checking Code Configuration...
if exist "frontendmini\src\config.js" (
    echo ✅ Frontend config.js exists
) else (
    echo ❌ Frontend config.js missing!
    set /a ERRORS+=1
)

REM Summary
echo.
echo ====================================
if %ERRORS%==0 (
    echo ✅ Project is ready for deployment!
    echo.
    echo Next steps:
    echo 1. Push code to GitHub
    echo 2. Follow deploy-to-render.md guide
) else (
    echo ❌ Found %ERRORS% issue(s) that need to be fixed
    echo.
    echo Please fix the issues above before deploying
)

pause
