# 🚀 Deploy to Live URL - Step by Step Guide

This guide will help you deploy your Breast Cancer Detection app to a live URL where everything works together.

## 🎯 Recommended: Render.com (Easiest - Free Tier)

Render provides free hosting for both frontend and backend with automatic HTTPS.

### Step 1: Prepare Your Repository

1. **Push your code to GitHub** (if not already):
   ```bash
   git init
   git add .
   git commit -m "Ready for deployment"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
   git push -u origin main
   ```

### Step 2: Deploy Backend on Render

1. Go to [render.com](https://render.com) and sign up/login
2. Click **"New +"** → **"Web Service"**
3. Connect your GitHub repository
4. Configure:
   - **Name**: `breast-cancer-backend`
   - **Environment**: `Python 3`
   - **Build Command**: `pip install -r breast_cancer_backend/requirements-deploy.txt`
   - **Start Command**: `cd breast_cancer_backend && gunicorn --bind 0.0.0.0:$PORT --workers 2 app:app`
   - **Plan**: Free
5. Add Environment Variables:
   - `FLASK_DEBUG` = `False`
   - `PORT` = `10000` (or leave empty, Render sets it automatically)
6. Click **"Create Web Service"**
7. **Wait for deployment** - Note the URL (e.g., `https://breast-cancer-backend.onrender.com`)

### Step 3: Deploy Frontend on Render

1. In Render dashboard, click **"New +"** → **"Static Site"**
2. Connect the same GitHub repository
3. Configure:
   - **Name**: `breast-cancer-frontend`
   - **Build Command**: `cd frontendmini && npm install && npm run build`
   - **Publish Directory**: `frontendmini/build`
4. Add Environment Variable:
   - `REACT_APP_API_URL` = `https://YOUR-BACKEND-URL.onrender.com` (use the backend URL from Step 2)
5. Click **"Create Static Site"**
6. **Wait for deployment** - Your frontend will be live!

### Step 4: Update Frontend API URL (if needed)

If you need to change the backend URL later:
1. Go to your frontend service in Render
2. Go to **Environment** tab
3. Update `REACT_APP_API_URL` to your backend URL
4. Click **"Save Changes"** - Render will rebuild automatically

### ✅ Your App is Live!

- **Frontend URL**: `https://breast-cancer-frontend.onrender.com`
- **Backend URL**: `https://breast-cancer-backend.onrender.com`

---

## 🚂 Alternative: Railway.app (Full Stack)

Railway can deploy both services together.

### Step 1: Deploy on Railway

1. Go to [railway.app](https://railway.app) and sign up/login
2. Click **"New Project"** → **"Deploy from GitHub repo"**
3. Select your repository
4. Railway will auto-detect the setup
5. For backend, it will use `railway.json`
6. Add environment variables:
   - `FLASK_DEBUG` = `False`
7. Railway will provide a URL automatically

### Step 2: Deploy Frontend

1. In the same project, click **"New"** → **"Service"**
2. Select your repo again
3. Set root directory to `frontendmini`
4. Add environment variable:
   - `REACT_APP_API_URL` = Your backend Railway URL
5. Set build command: `npm install && npm run build`
6. Set start command: `npx serve -s build`

---

## ☁️ Alternative: Vercel (Frontend) + Railway/Render (Backend)

### Deploy Backend (Railway or Render)

Follow the backend deployment steps above.

### Deploy Frontend on Vercel

1. Go to [vercel.com](https://vercel.com) and sign up/login
2. Click **"Add New"** → **"Project"**
3. Import your GitHub repository
4. Configure:
   - **Framework Preset**: Create React App
   - **Root Directory**: `frontendmini`
   - **Build Command**: `npm run build`
   - **Output Directory**: `build`
5. Add Environment Variable:
   - `REACT_APP_API_URL` = Your backend URL
6. Click **"Deploy"**

---

## 🔧 Important Notes

### Model Files

Make sure your model files are committed to Git:
- `breast_cancer_backend/models/breast_cancer_blood_model.pkl`
- `breast_cancer_backend/models/blood_scaler.pkl`
- `breast_cancer_backend/models/breast_cancer_model.pth`

**If models are too large for GitHub:**
- Use Git LFS: `git lfs track "*.pkl" "*.pth"`
- Or upload to cloud storage (S3, Google Drive) and download during build

### Tesseract OCR

For Render/Railway, Tesseract needs to be installed. Add to your deployment:

**For Render**, add this to build command:
```bash
apt-get update && apt-get install -y tesseract-ocr poppler-utils && pip install -r breast_cancer_backend/requirements-deploy.txt
```

**Better solution**: Create a custom Dockerfile (see below)

### Using Docker on Render

If Tesseract is needed, use Docker:

1. Create a `Dockerfile.render` (see below)
2. In Render, select **"Docker"** as environment
3. Render will use the Dockerfile

---

## 🐳 Docker Deployment (Recommended for Tesseract)

Create `Dockerfile.render`:

```dockerfile
FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    tesseract-ocr \
    poppler-utils \
    libpoppler-cpp-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY breast_cancer_backend/requirements-deploy.txt requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY breast_cancer_backend/ ./breast_cancer_backend/

WORKDIR /app/breast_cancer_backend

CMD gunicorn --bind 0.0.0.0:$PORT --workers 2 app:app
```

Then in Render:
- Select **"Docker"** environment
- Render will use this Dockerfile

---

## ✅ Testing Your Live Deployment

1. **Test Backend Health**:
   - Visit: `https://your-backend-url.onrender.com/health`
   - Should return: `{"status": "healthy"}`

2. **Test Frontend**:
   - Visit your frontend URL
   - Try uploading a test image
   - Check browser console for errors

3. **Common Issues**:
   - **CORS errors**: Backend has CORS enabled, should work
   - **404 on API calls**: Check `REACT_APP_API_URL` is set correctly
   - **Model loading errors**: Ensure model files are in the repo
   - **Tesseract errors**: Use Docker deployment

---

## 🎯 Quick Deploy Checklist

- [ ] Code pushed to GitHub
- [ ] Model files committed (or using Git LFS)
- [ ] Backend deployed and URL noted
- [ ] Frontend deployed with `REACT_APP_API_URL` set
- [ ] Health check endpoint works
- [ ] Test file upload works
- [ ] Both services are accessible via HTTPS

---

## 🆘 Troubleshooting

### Backend won't start
- Check logs in Render/Railway dashboard
- Verify all dependencies in `requirements-deploy.txt`
- Ensure model files exist

### Frontend can't connect to backend
- Verify `REACT_APP_API_URL` is correct
- Check backend is running (visit `/health`)
- Check CORS is enabled (already done in code)

### Tesseract not found
- Use Docker deployment with Tesseract installed
- Or add Tesseract installation to build command

### Models too large
- Use Git LFS for large files
- Or download models from cloud storage during build

---

## 📞 Need Help?

If you encounter issues:
1. Check the deployment logs in your platform's dashboard
2. Verify all environment variables are set
3. Test backend health endpoint
4. Check browser console for frontend errors

Your app should now be live and fully functional! 🎉
