@echo off
REM Deployment script for Breast Cancer Detection App (Windows)

echo 🚀 Breast Cancer Detection - Deployment Script
echo ==============================================

REM Check if Docker is installed
where docker >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Docker is not installed. Please install Docker Desktop first.
    exit /b 1
)

REM Check if Docker Compose is installed
where docker-compose >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Docker Compose is not installed. Please install Docker Compose first.
    exit /b 1
)

REM Check if model files exist
echo 📋 Checking prerequisites...
if not exist "breast_cancer_backend\models\breast_cancer_blood_model.pkl" (
    echo ⚠️  Warning: breast_cancer_blood_model.pkl not found
)
if not exist "breast_cancer_backend\models\blood_scaler.pkl" (
    echo ⚠️  Warning: blood_scaler.pkl not found
)
if not exist "breast_cancer_backend\models\breast_cancer_model.pth" (
    echo ⚠️  Warning: breast_cancer_model.pth not found
)

echo.
echo 🐳 Building and starting full stack application...
docker-compose up -d --build

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✅ Deployment complete!
    echo.
    echo 📍 Application URLs:
    echo    Frontend: http://localhost
    echo    Backend API: http://localhost:5000
    echo    Health Check: http://localhost/health
    echo.
    echo 📊 View logs: docker-compose logs -f
    echo 🛑 Stop application: docker-compose down
) else (
    echo.
    echo ❌ Deployment failed. Check the error messages above.
    exit /b 1
)

echo.
echo ✨ Done! Your application is now running.
pause
