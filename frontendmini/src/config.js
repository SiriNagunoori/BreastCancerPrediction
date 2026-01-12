// API Configuration
// In production, set REACT_APP_API_URL environment variable
// For development, defaults to localhost
// If REACT_APP_API_URL is empty, use relative URLs (for same-domain deployment)
const API_URL = process.env.REACT_APP_API_URL || 
  (process.env.REACT_APP_API_URL === '' ? '' : 'http://127.0.0.1:5000');

export default {
  API_URL,
  ENDPOINTS: {
    PREDICT: API_URL ? `${API_URL}/predict` : '/predict',
    PREDICT_MAMMOGRAM: API_URL ? `${API_URL}/predict_mammogram` : '/predict_mammogram',
  }
};

