# Docker Deployment Guide

Complete guide for deploying the Developer Portal using Docker.

## Prerequisites

- Docker installed and running
- Docker Compose (included with Docker Desktop)

## Quick Start

### Using Docker Compose (Recommended)

```bash
# Start the portal
./docker-start.sh

# Portal will be available at: http://localhost:8080
```

### Manual Docker Commands

```bash
# Build the image
docker build -t ace-validator-portal .

# Run the container
docker run -d -p 8080:80 --name ace-validator-portal ace-validator-portal

# View logs
docker logs -f ace-validator-portal

# Stop and remove
docker stop ace-validator-portal
docker rm ace-validator-portal
```

## Docker Compose Commands

```bash
# Start portal (detached mode)
docker-compose up -d

# Start portal (foreground, see logs)
docker-compose up

# Stop portal
docker-compose down

# View logs
docker-compose logs -f

# Restart portal
docker-compose restart

# Rebuild and restart
docker-compose up -d --build

# Check status
docker-compose ps
```

## Configuration

### Change Port

Edit `docker-compose.yml`:

```yaml
ports:
  - "3000:80"  # Change 3000 to your desired port
```

Or use environment variable:

```bash
PORT=3000 docker-compose up -d
```

### Custom Nginx Configuration

To customize nginx settings:

1. Create `nginx.conf` in the developer-portal directory
2. Modify `Dockerfile` to copy your custom config:

```dockerfile
COPY nginx.conf /etc/nginx/conf.d/default.conf
```

## Image Details

- **Base Image**: `nginx:alpine` (lightweight, ~23MB)
- **Port**: 80 (internal), mapped to 8080 (host)
- **Health Check**: Enabled (checks every 30 seconds)
- **CORS**: Enabled for all origins (development)

## Troubleshooting

### Container Won't Start

```bash
# Check Docker is running
docker info

# Check logs
docker-compose logs

# Check if port is in use
lsof -i :8080
```

### CORS Issues

The nginx configuration includes CORS headers. If you still have issues:

1. Check browser console for errors
2. Verify API server allows requests from your origin
3. Check nginx logs: `docker-compose logs`

### Rebuild After Changes

If you modify `index.html`:

```bash
# Rebuild without cache
docker-compose build --no-cache

# Restart
docker-compose up -d
```

### View Container Shell

```bash
docker exec -it ace-validator-portal sh
```

### Check Nginx Configuration

```bash
docker exec ace-validator-portal nginx -t
```

## Production Considerations

For production deployment, consider:

1. **HTTPS**: Add SSL/TLS certificates
2. **Security Headers**: Already included in Dockerfile
3. **CORS**: Restrict to specific origins instead of `*`
4. **Rate Limiting**: Add nginx rate limiting
5. **Logging**: Configure proper log rotation
6. **Monitoring**: Add health check endpoints

### Production Dockerfile Example

```dockerfile
FROM nginx:alpine

COPY index.html /usr/share/nginx/html/

# Production nginx config with HTTPS and restricted CORS
COPY nginx.prod.conf /etc/nginx/conf.d/default.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
```

## Health Check

The container includes a health check that verifies the portal is accessible:

```bash
# Check health status
docker inspect --format='{{.State.Health.Status}}' ace-validator-portal
```

## Volume Mounts (Development)

To mount local files for development:

```yaml
# docker-compose.yml
services:
  developer-portal:
    volumes:
      - ./index.html:/usr/share/nginx/html/index.html:ro
```

## Network Configuration

The portal runs in Docker's default bridge network. To connect to other services:

```yaml
# docker-compose.yml
services:
  developer-portal:
    networks:
      - portal-network
networks:
  portal-network:
    driver: bridge
```

## Resource Limits

To set resource limits:

```yaml
# docker-compose.yml
services:
  developer-portal:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 128M
        reservations:
          cpus: '0.25'
          memory: 64M
```

## Clean Up

```bash
# Stop and remove container
docker-compose down

# Remove image
docker rmi ace-validator-portal

# Remove all unused resources
docker system prune -a
```

