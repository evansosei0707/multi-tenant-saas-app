import React from 'react';
import { getHostedUIUrl } from '../config';
import '../styles/Login.css';

const Login = () => {
  const handleLogin = () => {
    window.location.href = getHostedUIUrl();
  };

  return (
    <div className="login-container">
      <div className="login-card">
        <div className="login-header">
          <h1>Multi-Tenant Task Manager</h1>
          <p className="subtitle">Secure. Scalable. Serverless.</p>
        </div>

        <div className="login-content">
          <div className="feature-list">
            <div className="feature-item">
              <span className="feature-icon">🔐</span>
              <span>Secure Authentication</span>
            </div>
            <div className="feature-item">
              <span className="feature-icon">🏢</span>
              <span>Multi-Tenant Isolation</span>
            </div>
            <div className="feature-item">
              <span className="feature-icon">☁️</span>
              <span>Serverless Architecture</span>
            </div>
          </div>

          <button className="login-button" onClick={handleLogin}>
            Sign In with AWS Cognito
          </button>

          <div className="info-section">
            <p className="info-text">
              This application demonstrates enterprise-level SaaS architecture
              with AWS serverless services.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Login;
