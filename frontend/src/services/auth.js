import { config } from '../config';

/**
 * Parse JWT token to extract claims
 */
export const parseJWT = (token) => {
  try {
    const base64Url = token.split('.')[1];
    const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
    const jsonPayload = decodeURIComponent(
      atob(base64)
        .split('')
        .map((c) => '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2))
        .join('')
    );
    return JSON.parse(jsonPayload);
  } catch (error) {
    console.error('Error parsing JWT:', error);
    return null;
  }
};

/**
 * Exchange authorization code for tokens
 */
export const exchangeCodeForTokens = async (code) => {
  const { domain, clientId } = config.cognito;
  const { redirectSignIn } = config.oauth;
  
  const tokenUrl = `https://${domain}.auth.${config.region}.amazoncognito.com/oauth2/token`;
  
  const params = new URLSearchParams({
    grant_type: 'authorization_code',
    client_id: clientId,
    code: code,
    redirect_uri: redirectSignIn,
  });
  
  try {
    const response = await fetch(tokenUrl, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: params.toString(),
    });
    
    if (!response.ok) {
      throw new Error('Token exchange failed');
    }
    
    const data = await response.json();
    return data;
  } catch (error) {
    console.error('Error exchanging code for tokens:', error);
    throw error;
  }
};

/**
 * Save tokens to localStorage
 */
export const saveTokens = (tokens) => {
  localStorage.setItem('idToken', tokens.id_token);
  localStorage.setItem('accessToken', tokens.access_token);
  localStorage.setItem('refreshToken', tokens.refresh_token);
  
  // Parse and save user info
  const claims = parseJWT(tokens.id_token);
  if (claims) {
    localStorage.setItem('userEmail', claims.email);
    localStorage.setItem('tenantId', claims['custom:tenant_id']);
    localStorage.setItem('userRole', claims['custom:role']);
  }
};

/**
 * Get current user info
 */
export const getCurrentUser = () => {
  const email = localStorage.getItem('userEmail');
  const tenantId = localStorage.getItem('tenantId');
  const role = localStorage.getItem('userRole');
  const idToken = localStorage.getItem('idToken');
  
  if (!idToken) return null;
  
  return {
    email,
    tenantId,
    role,
  };
};

/**
 * Check if user is authenticated
 */
export const isAuthenticated = () => {
  const token = localStorage.getItem('idToken');
  if (!token) return false;
  
  const claims = parseJWT(token);
  if (!claims) return false;
  
  // Check if token is expired
  const now = Math.floor(Date.now() / 1000);
  return claims.exp > now;
};

/**
 * Logout user
 */
export const logout = () => {
  localStorage.clear();
};
