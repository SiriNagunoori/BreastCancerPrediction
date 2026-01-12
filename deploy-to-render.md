# 🚀 Quick Deploy to Render.com - Get Your Live URL!

Follow these steps to get your app live in 10 minutes:

## 📋 Prerequisites

1. **GitHub Account** - Your code needs to be on GitHub
2. **Render Account** - Sign up at [render.com](https://render.com) (free)

## 🎯 Step-by-Step Deployment

### Step 1: Push Code to GitHub

```bash
# If not already a git repo
git init
git add .
git commit -m "Ready for deployment"

# Push to GitHub (create repo first on GitHub)
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git branch -M main
git push -u origin main
```

**Important**: Make sure your model files are committed:
- `breast_cancer_backend/models/breast_cancer_blood_model.pkl`
- `breast_cancer_backend/models/blood_scaler.pkl`
- `breast_cancer_backend/models/breast_cancer_model.pth`

If they're too large, see the note at the bottom.

### Step 2: Deploy Backend

1. Go to [render.com](https://render.com) → Sign up/Login
2. Click **"New +"** → **"Web Service"**
3. Connect your GitHub account and select your repository
4. Fill in the details:
   - **Name**: `breast-cancer-backend`
   - **Environment**: Select **"Docker"** (important for Tesseract!)
   - **Region**: Choose closest to you
   - **Branch**: `main`
   - **Root Directory**: Leave empty (or `./`)
   - **Dockerfile Path**: `Dockerfile.render`
   - **Plan**: **Free**
5. Click **"Create Web Service"**
6. **Wait 5-10 minutes** for first deployment
7. **Copy the URL** - It will be like `https://breast-cancer-backend.onrender.com`

### Step 3: Test Backend

Visit: `https://your-backend-url.onrender.com/health`

You should see: `{"status": "healthy", "service": "breast-cancer-detection-api"}`

### Step 4: Deploy Frontend

1. In Render dashboard, click **"New +"** → **"Static Site"**
2. Connect the same GitHub repository
3. Fill in:
   - **Name**: `breast-cancer-frontend`
   - **Branch**: `main`
   - **Root Directory**: `frontendmini`
   - **Build Command**: `npm install && npm run build`
   - **Publish Directory**: `build`
4. **Add Environment Variable**:
   - **Key**: `REACT_APP_API_URL`
   - **Value**: `https://your-backend-url.onrender.com` (use the URL from Step 2)
5. Click **"Create Static Site"**
6. **Wait 3-5 minutes** for deployment

### Step 5: You're Live! 🎉

Your app is now accessible at:
- **Frontend**: `https://breast-cancer-frontend.onrender.com`
- **Backend**: `https://breast-cancer-backend.onrender.com`

## ✅ Test Your Live App

1. Visit your frontend URL
2. Try uploading a test image
3. Check if predictions work

## 🔧 Troubleshooting

### Backend won't start
- Check logs in Render dashboard
- Verify Dockerfile.render exists
- Ensure model files are in the repo

### Frontend can't connect
- Verify `REACT_APP_API_URL` is set correctly
- Check backend health endpoint works
- Look at browser console for errors

### Models too large for GitHub?
If model files are >100MB, use Git LFS:
```bash
git lfs install
git lfs track "*.pkl"
git lfs track "*.pth"
git add .gitattributes
git add breast_cancer_backend/models/*.pkl
git add breast_cancer_backend/models/*.pth
git commit -m "Add model files with LFS"
git push
```

## 📝 Notes

- **Free tier**: Services sleep after 15 min of inactivity (first request takes ~30s)
- **Upgrade**: Paid plans ($7/month) keep services always on
- **Custom domain**: You can add your own domain in Render settings

## 🎯 That's It!

Your Breast Cancer Detection app is now live and accessible worldwide! 🌍
