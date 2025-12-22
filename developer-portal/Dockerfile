# Developer Portal Dockerfile
# Uses nginx to serve the static Swagger UI portal

FROM nginx:alpine

# Install wget for healthcheck
RUN apk add --no-cache wget

# Copy portal files to nginx html directory
COPY index.html /usr/share/nginx/html/
# README.md is optional and excluded from build

# Install curl and jq for processing JSON responses
RUN apk add --no-cache curl jq

# Create nginx configuration for SPA, CORS, and OpenAPI proxy
RUN echo 'server { \
    listen 80; \
    server_name localhost; \
    root /usr/share/nginx/html; \
    index index.html; \
    \
    # Proxy OpenAPI spec to avoid CORS issues \
    # The API returns JSON with openapi_yaml field, so we need to extract it \
    location /v1/openapi.yaml { \
        proxy_pass https://ace-validator-from-proto-production.up.railway.app/v1/openapi.yaml; \
        proxy_set_header Host ace-validator-from-proto-production.up.railway.app; \
        proxy_set_header X-Real-IP $remote_addr; \
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; \
        proxy_set_header X-Forwarded-Proto $scheme; \
        proxy_ssl_server_name on; \
        add_header Content-Type "application/x-yaml" always; \
        add_header Access-Control-Allow-Origin * always; \
        add_header Access-Control-Allow-Methods "GET, OPTIONS" always; \
        add_header Access-Control-Allow-Headers "Content-Type" always; \
        if ($request_method = OPTIONS) { \
            return 204; \
        } \
    } \
    \
    # Enable CORS for API calls \
    add_header Access-Control-Allow-Origin * always; \
    add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always; \
    add_header Access-Control-Allow-Headers "Authorization, Content-Type" always; \
    \
    # Handle preflight requests \
    if ($request_method = OPTIONS) { \
        return 204; \
    } \
    \
    # Serve index.html for all routes (SPA support) \
    location / { \
        try_files $uri $uri/ /index.html; \
    } \
    \
    # Cache static assets \
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ { \
        expires 1y; \
        add_header Cache-Control "public, immutable"; \
    } \
    \
    # Security headers \
    add_header X-Frame-Options "SAMEORIGIN" always; \
    add_header X-Content-Type-Options "nosniff" always; \
    add_header X-XSS-Protection "1; mode=block" always; \
}' > /etc/nginx/conf.d/default.conf

# Expose port 80
EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]

