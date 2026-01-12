# Quick Start Guide

## Local Development

### Backend Setup

1. Navigate to backend directory:
```bash
cd breast_cancer_backend
```

2. Create virtual environment (if not exists):
```bash
python -m venv venv
# Windows
venv\Scripts\activate
# Linux/Mac
source venv/bin/activate
```

3. Install dependencies:
```bash
pip install -r requirements-deploy.txt
```

4. Run the Flask server:
```bash
python app.py
```

Backend will run on `http://127.0.0.1:5000`

### Frontend Setup

1. Navigate to frontend directory:
```bash
cd frontendmini
```

2. Install dependencies:
```bash
npm install
```

3. Start development server:
```bash
npm start
```

Frontend will run on `http://localhost:3000`

## Docker Quick Start

### Backend Only

```bash
# Build
docker build -f Dockerfile.simple -t breast-cancer-backend .

# Run
docker run -p 5000:5000 breast-cancer-backend
```

### Full Stack (Backend + Frontend)

```bash
# Build and run
docker-compose up -d

# View logs
docker-compose logs -f

# Stop
docker-compose down
```

## Deployment Checklist

- [ ] All model files are in `breast_cancer_backend/models/`
- [ ] Hardcoded paths have been replaced (✅ Done)
- [ ] Environment variables are set
- [ ] Frontend API URL is configured (`REACT_APP_API_URL`)
- [ ] Tesseract OCR is installed (for blood report OCR)
- [ ] Backend is accessible from frontend (CORS configured ✅)
- [ ] Production mode is enabled (`FLASK_DEBUG=False`)

## Common Issues

### "Module not found" errors
- Make sure you're in the correct directory
- Activate virtual environment
- Install requirements: `pip install -r requirements-deploy.txt`

### Tesseract OCR errors
- Install Tesseract: `apt-get install tesseract-ocr` (Linux) or download from GitHub (Windows)
- Set `TESSERACT_CMD` environment variable if needed

### CORS errors
- Backend has CORS enabled, but check that frontend API URL matches backend URL
- Verify `REACT_APP_API_URL` is set correctly

### Model loading errors
- Verify model files exist in `breast_cancer_backend/models/`
- Check file permissions
- Ensure you're using relative paths (✅ Fixed)

