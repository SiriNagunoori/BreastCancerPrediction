# 🚀 Quick Deployment Guide

## One-Command Deployment

### Windows
```bash
deploy.bat
```

### Linux/Mac
```bash
chmod +x deploy.sh
./deploy.sh
```

## Manual Docker Deployment

### Full Stack (Recommended)
```bash
docker-compose up -d --build
```

### Backend Only
```bash
docker build -f Dockerfile.simple -t breast-cancer-backend .
docker run -d -p 5000:5000 --name breast-cancer-backend breast-cancer-backend
```

## Access Your Application

After deployment:
- **Frontend**: http://localhost
- **Backend API**: http://localhost:5000
- **Health Check**: http://localhost/health

## Useful Commands

```bash
# View logs
docker-compose logs -f

# Stop application
docker-compose down

# Restart application
docker-compose restart

# Rebuild and restart
docker-compose up -d --build
```

## Troubleshooting

### Port Already in Use
If port 80 or 5000 is already in use, edit `docker-compose.yml`:
```yaml
ports:
  - "8080:80"  # Change 80 to 8080
  - "5001:5000"  # Change 5000 to 5001
```

### Model Files Missing
Ensure all model files are in `breast_cancer_backend/models/`:
- `breast_cancer_blood_model.pkl`
- `blood_scaler.pkl`
- `breast_cancer_model.pth`

### Build Fails
- Check Docker is running
- Ensure you have enough disk space
- Try: `docker system prune -a` to clean up

## Production Deployment

For production, consider:
1. Using a reverse proxy (nginx/traefik)
2. Setting up SSL/HTTPS
3. Using environment variables for secrets
4. Setting up monitoring and logging
5. Using a container registry (Docker Hub, AWS ECR, etc.)

See `DEPLOYMENT.md` for detailed production deployment options.
