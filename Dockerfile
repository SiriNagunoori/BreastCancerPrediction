# Multi-stage build for Breast Cancer Detection App
FROM python:3.11-slim as backend

# Install system dependencies
RUN apt-get update && apt-get install -y \
    tesseract-ocr \
    poppler-utils \
    libpoppler-cpp-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy backend requirements
COPY breast_cancer_backend/requirements-deploy.txt requirements.txt

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy backend code and models
COPY breast_cancer_backend/ ./breast_cancer_backend/
COPY breast_cancer_backend/models/ ./breast_cancer_backend/models/

# Build frontend
FROM node:18-alpine as frontend

WORKDIR /app

# Copy frontend package files
COPY frontendmini/package*.json ./

# Install frontend dependencies
RUN npm install

# Copy frontend source
COPY frontendmini/ ./

# Build React app with API URL pointing to same domain (nginx will proxy)
# In Docker, frontend and backend are on same domain, so use relative URLs
RUN REACT_APP_API_URL= npm run build

# Final stage - combine backend and frontend
FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    tesseract-ocr \
    poppler-utils \
    libpoppler-cpp-dev \
    nginx \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy backend from backend stage
COPY --from=backend /app/breast_cancer_backend ./breast_cancer_backend
COPY --from=backend /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=backend /usr/local/bin /usr/local/bin

# Copy frontend build from frontend stage
COPY --from=frontend /app/build /usr/share/nginx/html

# Create nginx configuration
RUN echo 'server { \
    listen 80; \
    server_name _; \
    root /usr/share/nginx/html; \
    index index.html; \
    client_max_body_size 20M; \
    location / { \
        try_files $uri $uri/ /index.html; \
    } \
    location /predict { \
        proxy_pass http://localhost:5000; \
        proxy_set_header Host $host; \
        proxy_set_header X-Real-IP $remote_addr; \
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; \
        proxy_set_header X-Forwarded-Proto $scheme; \
    } \
    location /predict_mammogram { \
        proxy_pass http://localhost:5000; \
        proxy_set_header Host $host; \
        proxy_set_header X-Real-IP $remote_addr; \
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; \
        proxy_set_header X-Forwarded-Proto $scheme; \
    } \
    location /health { \
        proxy_pass http://localhost:5000; \
        proxy_set_header Host $host; \
    } \
}' > /etc/nginx/sites-available/default

# Expose ports
EXPOSE 80 5000

# Create startup script
RUN echo '#!/bin/bash\n\
service nginx start\n\
cd /app/breast_cancer_backend\n\
gunicorn --bind 0.0.0.0:5000 --workers 2 app:app &\n\
nginx -g "daemon off;"' > /start.sh && chmod +x /start.sh

CMD ["/start.sh"]

