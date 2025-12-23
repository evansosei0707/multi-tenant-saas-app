// AWS Configuration
// Update these values after Terraform deployment

export const config = {
  // Region
  region: import.meta.env.VITE_AWS_REGION || 'us-east-1',
  
  // Cognito Configuration
  cognito: {
    userPoolId: import.meta.env.VITE_COGNITO_USER_POOL_ID || 'YOUR_USER_POOL_ID',
    clientId: import.meta.env.VITE_COGNITO_CLIENT_ID || 'YOUR_CLIENT_ID',
    domain: import.meta.env.VITE_COGNITO_DOMAIN || 'YOUR_COGNITO_DOMAIN',
  },
  
  // API Configuration
  api: {
    endpoint: import.meta.env.VITE_API_ENDPOINT || 'YOUR_API_GATEWAY_URL',
  },
  
  // OAuth Configuration
  oauth: {
    redirectSignIn: import.meta.env.VITE_REDIRECT_SIGN_IN || window.location.origin + '/callback',
    redirectSignOut: import.meta.env.VITE_REDIRECT_SIGN_OUT || window.location.origin,
    responseType: 'code',
    scopes: ['email', 'openid', 'profile'],
  },
};

// Construct Cognito Hosted UI URLs
export const getHostedUIUrl = () => {
  const { domain } = config.cognito;
  const { clientId } = config.cognito;
  const { redirectSignIn, responseType, scopes } = config.oauth;
  
  const scope = scopes.join('%20');
  
  return `https://${domain}.auth.${config.region}.amazoncognito.com/login?client_id=${clientId}&response_type=${responseType}&scope=${scope}&redirect_uri=${encodeURIComponent(redirectSignIn)}`;
};

export const getLogoutUrl = () => {
  const { domain } = config.cognito;
  const { clientId } = config.cognito;
  const { redirectSignOut } = config.oauth;
  
  return `https://${domain}.auth.${config.region}.amazoncognito.com/logout?client_id=${clientId}&logout_uri=${encodeURIComponent(redirectSignOut)}`;
};
