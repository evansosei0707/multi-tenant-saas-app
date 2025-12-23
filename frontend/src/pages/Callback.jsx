import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { exchangeCodeForTokens, saveTokens } from '../services/auth';
import '../styles/Callback.css';

const Callback = () => {
  const navigate = useNavigate();
  const [error, setError] = useState(null);

  useEffect(() => {
    const handleCallback = async () => {
      const urlParams = new URLSearchParams(window.location.search);
      const code = urlParams.get('code');
      const errorParam = urlParams.get('error');

      if (errorParam) {
        setError('Authentication failed. Please try again.');
        setTimeout(() => navigate('/'), 3000);
        return;
      }

      if (!code) {
        setError('No authorization code found.');
        setTimeout(() => navigate('/'), 3000);
        return;
      }

      try {
        const tokens = await exchangeCodeForTokens(code);
        saveTokens(tokens);
        navigate('/dashboard');
      } catch (err) {
        console.error('Token exchange error:', err);
        setError('Failed to authenticate. Please try again.');
        setTimeout(() => navigate('/'), 3000);
      }
    };

    handleCallback();
  }, [navigate]);

  return (
    <div className="callback-container">
      <div className="callback-card">
        {error ? (
          <div className="error-content">
            <span className="error-icon">❌</span>
            <h2>Authentication Error</h2>
            <p>{error}</p>
            <p className="redirect-text">Redirecting to login...</p>
          </div>
        ) : (
          <div className="loading-content">
            <div className="spinner"></div>
            <h2>Authenticating...</h2>
            <p>Please wait while we securely log you in.</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default Callback;
