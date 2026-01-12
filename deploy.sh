#!/bin/bash

# Deployment script for Breast Cancer Detection App
# This script helps deploy the application using Docker

set -e

echo "🚀 Breast Cancer Detection - Deployment Script"
echo "=============================================="

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Check if model files exist
echo "📋 Checking prerequisites..."
MODEL_DIR="breast_cancer_backend/models"
REQUIRED_FILES=("breast_cancer_blood_model.pkl" "blood_scaler.pkl" "breast_cancer_model.pth")

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$MODEL_DIR/$file" ]; then
        echo "⚠️  Warning: $file not found in $MODEL_DIR"
        echo "   The app may not work correctly without this file."
    else
        echo "✅ Found $file"
    fi
done

# Ask for deployment type
echo ""
echo "Select deployment type:"
echo "1) Full stack (Backend + Frontend) - Recommended"
echo "2) Backend only"
read -p "Enter choice [1-2]: " choice

case $choice in
    1)
        echo ""
        echo "🐳 Building and starting full stack application..."
        docker-compose up -d --build
        
        echo ""
        echo "✅ Deployment complete!"
        echo ""
        echo "📍 Application URLs:"
        echo "   Frontend: http://localhost"
        echo "   Backend API: http://localhost:5000"
        echo "   Health Check: http://localhost/health"
        echo ""
        echo "📊 View logs: docker-compose logs -f"
        echo "🛑 Stop application: docker-compose down"
        ;;
    2)
        echo ""
        echo "🐳 Building backend-only container..."
        docker build -f Dockerfile.simple -t breast-cancer-backend .
        
        echo ""
        echo "🚀 Starting backend container..."
        docker run -d -p 5000:5000 --name breast-cancer-backend breast-cancer-backend
        
        echo ""
        echo "✅ Backend deployment complete!"
        echo ""
        echo "📍 Backend API: http://localhost:5000"
        echo "   Health Check: http://localhost:5000/health"
        echo ""
        echo "📊 View logs: docker logs -f breast-cancer-backend"
        echo "🛑 Stop backend: docker stop breast-cancer-backend"
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "✨ Done! Your application is now running."
