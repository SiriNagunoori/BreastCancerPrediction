# Deployment Guide for Breast Cancer Detection App

This guide covers multiple deployment options for your Breast Cancer Detection application.

## Prerequisites

- Python 3.11+
- Node.js 18+ (for frontend)
- Docker (optional, for containerized deployment)
- Model files in `breast_cancer_backend/models/`:
  - `breast_cancer_blood_model.pkl`
  - `blood_scaler.pkl`
  - `breast_cancer_model.pth`

## Option 1: Docker Deployment (Recommended)

### Build and Run with Docker Compose

```bash
# Build and start the application
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the application
docker-compose down
```

The app will be available at:
- Frontend: http://localhost
- Backend API: http://localhost:5000

### Build Docker Image Manually

```bash
# Build the image
docker build -t breast-cancer-app .

# Run the container
docker run -d -p 80:80 -p 5000:5000 --name breast-cancer-app breast-cancer-app
```

## Option 2: Heroku Deployment

### Setup

1. Install Heroku CLI: https://devcenter.heroku.com/articles/heroku-cli

2. Login to Heroku:
```bash
heroku login
```

3. Create a new Heroku app:
```bash
heroku create your-app-name
```

4. Set buildpacks (Python and Node.js):
```bash
heroku buildpacks:add heroku/python
heroku buildpacks:add heroku/nodejs --index 1
```

5. Set environment variables:
```bash
heroku config:set FLASK_DEBUG=False
```

6. Deploy:
```bash
git add .
git commit -m "Prepare for deployment"
git push heroku main
```

### Note for Heroku:
- The Procfile is configured to run the backend
- Frontend needs to be built and served separately or use a static site hosting service
- Tesseract OCR may need additional buildpack: `heroku buildpacks:add https://github.com/heroku/heroku-buildpack-tesseract`

## Option 3: Separate Backend/Frontend Deployment

### Backend Deployment (Flask)

1. Install dependencies:
```bash
cd breast_cancer_backend
pip install -r requirements-deploy.txt
```

2. Set environment variables:
```bash
export FLASK_DEBUG=False
export PORT=5000
# Optional: Set Tesseract path if not in system PATH
export TESSERACT_CMD=/usr/bin/tesseract
```

3. Run with Gunicorn:
```bash
gunicorn --bind 0.0.0.0:5000 --workers 2 app:app
```

### Frontend Deployment (React)

1. Set the API URL environment variable:
```bash
# Create .env file in frontendmini directory
cd frontendmini
echo "REACT_APP_API_URL=https://your-backend-url.com" > .env
```

2. Build the React app:
```bash
npm install
npm run build
```

3. Deploy the `build` folder to:
   - **Vercel**: `vercel --prod` (set environment variable in Vercel dashboard)
   - **Netlify**: `netlify deploy --prod --dir=build` (set environment variable in Netlify dashboard)
   - **AWS S3 + CloudFront**: Upload `build` folder to S3 bucket
   - **Any static hosting service**

**Important**: The frontend uses `REACT_APP_API_URL` environment variable. Set this to your backend URL before building. The variable is baked into the build, so you need to rebuild if you change it.

## Option 4: Traditional VPS Deployment

### On Ubuntu/Debian Server

1. Install system dependencies:
```bash
sudo apt-get update
sudo apt-get install -y python3-pip python3-venv nodejs npm nginx tesseract-ocr poppler-utils
```

2. Setup backend:
```bash
cd /var/www
git clone <your-repo> breast-cancer-app
cd breast-cancer-app/breast_cancer_backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements-deploy.txt
```

3. Setup frontend:
```bash
cd /var/www/breast-cancer-app/frontendmini
npm install
npm run build
```

4. Configure Nginx:
```nginx
server {
    listen 80;
    server_name your-domain.com;

    # Frontend
    location / {
        root /var/www/breast-cancer-app/frontendmini/build;
        try_files $uri $uri/ /index.html;
    }

    # Backend API
    location /api {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

5. Setup systemd service for backend:
```ini
# /etc/systemd/system/breast-cancer-backend.service
[Unit]
Description=Breast Cancer Detection Backend
After=network.target

[Service]
User=www-data
WorkingDirectory=/var/www/breast-cancer-app/breast_cancer_backend
Environment="PATH=/var/www/breast-cancer-app/breast_cancer_backend/venv/bin"
ExecStart=/var/www/breast-cancer-app/breast_cancer_backend/venv/bin/gunicorn --bind 127.0.0.1:5000 --workers 2 app:app

[Install]
WantedBy=multi-user.target
```

6. Start services:
```bash
sudo systemctl start breast-cancer-backend
sudo systemctl enable breast-cancer-backend
sudo systemctl restart nginx
```

## Environment Variables

- `FLASK_DEBUG`: Set to `False` in production
- `PORT`: Port for Flask app (default: 5000)
- `TESSERACT_CMD`: Path to Tesseract executable (optional, uses system default if not set)

## Troubleshooting

### Tesseract OCR Issues
- Ensure Tesseract is installed: `tesseract --version`
- Set `TESSERACT_CMD` environment variable if needed
- On Heroku, use the Tesseract buildpack

### Model Loading Issues
- Verify all model files exist in `breast_cancer_backend/models/`
- Check file permissions
- Ensure paths are relative (already fixed in code)

### CORS Issues
- Backend has CORS enabled, but verify frontend API URL matches backend URL
- Check browser console for CORS errors

### Large File Uploads
- Increase upload size limits in Flask: `app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024` (16MB)

## Security Considerations

1. **Never commit model files to public repositories** - Use secure storage
2. **Use environment variables** for sensitive configuration
3. **Enable HTTPS** in production (use Let's Encrypt for free SSL)
4. **Rate limiting** - Consider adding rate limiting to API endpoints
5. **Input validation** - Validate all file uploads
6. **Error handling** - Don't expose internal errors to users

## Monitoring

Consider adding:
- Application monitoring (Sentry, Rollbar)
- Log aggregation (Loggly, Papertrail)
- Health check endpoint: `/health`

Example health check:
```python
@app.route('/health', methods=['GET'])
def health():
    return jsonify({"status": "healthy"}), 200
```

