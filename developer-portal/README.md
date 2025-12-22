# Developer Portal - Swagger UI

A web-based developer portal for testing the Ace Validator Assessment Service APIs using Swagger UI.

## Features

- 📚 **Interactive API Documentation** - Browse and explore all available API endpoints
- 🔐 **JWT Authentication** - Easy token management and injection into requests
- 🧪 **Test APIs Directly** - Execute API calls directly from the browser
- 📝 **Request/Response Viewing** - See full request and response details
- 💾 **Local Storage** - Saves your JWT token and configuration

## Quick Start

### Option 1: Docker Deployment (Recommended)

The easiest way to run the portal with proper CORS support and production-ready configuration:

```bash
# Start the portal
./docker-start.sh

# Portal will be available at: http://localhost:8080
```

**Docker Commands:**
```bash
# Start portal
./docker-start.sh

# Stop portal
./docker-stop.sh

# View logs
docker-compose logs -f

# Rebuild after changes
docker-compose build --no-cache
docker-compose up -d
```

**Manual Docker Commands:**
```bash
# Build image
docker build -t ace-validator-portal .

# Run container
docker run -d -p 8080:80 --name ace-validator-portal ace-validator-portal

# Stop container
docker stop ace-validator-portal
docker rm ace-validator-portal
```

### Option 2: Simple HTTP Server

```bash
# Python 3
python3 -m http.server 8080

# Python 2
python -m SimpleHTTPServer 8080

# Node.js (if you have http-server installed)
npx http-server -p 8080

# PHP
php -S localhost:8080
```

Then open: `http://localhost:8080/index.html`

### Option 3: Use the Startup Script

```bash
./start-portal.sh
```

### Option 4: Open Directly (Limited)

You can open `index.html` directly in your browser, but note that:
- CORS restrictions may prevent loading the OpenAPI spec
- Some features may not work without a web server
- **Docker deployment is recommended** for best compatibility

## Usage

1. **Generate JWT Token** (Recommended approach):
   ```bash
   cd ../scripts
   export JWT_SECRET="your-jwt-secret-key"
   ./generate-jwt.sh
   # Copy token from tokens/tokens.env
   ```

2. **Open the Portal**: Start a local server and navigate to the portal

3. **Configure Authentication**:
   - Enter your JWT secret (optional, for token generation)
   - Select a user role
   - Either:
     - Click "Generate Token" (note: requires server-side script)
     - Or paste a token from `tokens/tokens.env`
   - Click "Apply Token"

4. **Test APIs**:
   - Browse endpoints in the left sidebar
   - Click "Try it out" on any endpoint
   - Fill in required parameters
   - Click "Execute"
   - View the response

## Configuration

### Change API Base URL

Edit `index.html` and modify:
```javascript
const API_BASE_URL = 'https://ace-validator-from-proto-production.up.railway.app';
```

### Change OpenAPI URL

Modify:
```javascript
const OPENAPI_URL = `${API_BASE_URL}/v1/openapi.yaml`;
```

Or use a local OpenAPI file:
```javascript
const OPENAPI_URL = './openapi.yaml';  // Relative to index.html
```

## JWT Token Management

### Token Roles

The portal supports three user roles:
- **Admin** (admin-user-001@test.com) - ADMIN role
- **Lead Validator** (admin-user-002@test.com) - LEAD_VALIDATOR role
- **Validator** (admin-user-003@test.com) - VALIDATOR role

### Token Generation

For production use, generate tokens using the provided script:
```bash
export JWT_SECRET="your-jwt-secret-key"
cd scripts
./generate-jwt.sh
```

Then copy the token from `tokens/tokens.env`:
```bash
# In tokens/tokens.env
export TOKEN_ADMIN="your-generated-token-here"
```

### Using Multiple Tokens

You can switch between tokens by:
1. Changing the token in the input field
2. Clicking "Apply Token"
3. The new token will be used for all subsequent requests

## Troubleshooting

### CORS Errors

If you see CORS errors:
1. The API server needs to allow requests from your origin
2. Consider using a browser extension to disable CORS (development only)
3. Or use a proxy server

### OpenAPI Spec Not Loading

If the OpenAPI spec doesn't load:
1. Check the browser console for errors
2. Verify the API server is accessible
3. Try opening the OpenAPI URL directly: `https://ace-validator-from-proto-production.up.railway.app/v1/openapi.yaml`
4. Check if the server requires authentication to access the spec

### Token Not Working

If authentication fails:
1. Verify the token is valid and not expired
2. Check that the token matches the user role you're testing
3. Ensure the token is correctly formatted (Bearer token)
4. Regenerate the token using the script

## Local OpenAPI File

If you want to use a local OpenAPI file:

1. Download the OpenAPI spec:
   ```bash
   curl https://ace-validator-from-proto-production.up.railway.app/v1/openapi.yaml > openapi.yaml
   ```

2. Modify `index.html`:
   ```javascript
   const OPENAPI_URL = './openapi.yaml';
   ```

3. Place `openapi.yaml` in the `developer-portal` directory

## Advanced Features

### Custom Request Interceptor

The portal uses a request interceptor to automatically add the JWT token to all requests. You can modify this in `index.html`:

```javascript
requestInterceptor: (request) => {
    const token = document.getElementById('jwt-token').value;
    if (token) {
        request.headers['Authorization'] = `Bearer ${token}`;
    }
    // Add custom headers, modify request, etc.
    return request;
}
```

### Persistence

The portal automatically saves:
- JWT token (in localStorage)
- JWT secret (in localStorage)
- Selected user role (in localStorage)

These are restored when you reload the page.

## Browser Compatibility

- Chrome/Edge (recommended)
- Firefox
- Safari
- Opera

## Security Notes

⚠️ **Important**:
- Tokens stored in localStorage are visible to any JavaScript on the page
- Only use this portal in a trusted environment
- Don't commit tokens to version control
- Clear tokens when done testing

## Integration with Test Scripts

The portal uses the same JWT tokens generated by `scripts/generate-jwt.sh`. This allows you to:
1. Generate tokens using the script
2. Use the same tokens in both the portal and test scripts
3. Ensure consistent authentication across testing methods

