# Deployment Instructions

## Prerequisites

1. **Docker must be running**
   - macOS: Open Docker Desktop application
   - Linux: `sudo systemctl start docker`
   - Windows: Start Docker Desktop

2. **Verify Docker is running:**
   ```bash
   docker info
   ```

## Deployment Methods

### Method 1: Using Startup Script (Recommended)

```bash
cd developer-portal
./docker-start.sh
```

This script will:
- Check Docker installation
- Build the Docker image
- Start the container
- Display the portal URL

### Method 2: Using Docker Compose

```bash
cd developer-portal

# Build and start
docker-compose up -d --build

# View logs
docker-compose logs -f

# Check status
docker-compose ps
```

### Method 3: Direct Docker Commands

```bash
cd developer-portal

# Build the image
docker build -t ace-validator-portal .

# Run the container
docker run -d -p 8080:80 --name ace-validator-portal ace-validator-portal

# View logs
docker logs -f ace-validator-portal

# Check if running
docker ps | grep ace-validator-portal
```

## Verify Deployment

1. **Check container status:**
   ```bash
   docker ps
   ```

2. **Open browser:**
   ```
   http://localhost:8080
   ```

3. **Check logs:**
   ```bash
   docker-compose logs -f
   # OR
   docker logs -f ace-validator-portal
   ```

## Troubleshooting

### Docker Not Running

**macOS:**
- Open Docker Desktop from Applications
- Wait for Docker to start (whale icon in menu bar)

**Linux:**
```bash
sudo systemctl start docker
sudo systemctl enable docker  # Auto-start on boot
```

**Windows:**
- Open Docker Desktop from Start Menu
- Wait for Docker to initialize

### Port Already in Use

If port 8080 is already in use:

1. **Change port in docker-compose.yml:**
   ```yaml
   ports:
     - "3000:80"  # Use port 3000 instead
   ```

2. **Or use different port with docker run:**
   ```bash
   docker run -d -p 3000:80 --name ace-validator-portal ace-validator-portal
   ```

### Container Won't Start

1. **Check logs:**
   ```bash
   docker-compose logs
   ```

2. **Check if container exists:**
   ```bash
   docker ps -a | grep ace-validator-portal
   ```

3. **Remove and recreate:**
   ```bash
   docker-compose down
   docker-compose up -d --build
   ```

### Rebuild After Changes

If you modify `index.html` or other files:

```bash
# Rebuild without cache
docker-compose build --no-cache

# Restart
docker-compose up -d
```

## Stopping the Container

```bash
# Using script
./docker-stop.sh

# Using docker-compose
docker-compose down

# Using docker directly
docker stop ace-validator-portal
docker rm ace-validator-portal
```

## Health Check

The container includes a health check. View health status:

```bash
docker inspect --format='{{.State.Health.Status}}' ace-validator-portal
```

Expected output: `healthy`

## Next Steps After Deployment

1. **Open the portal:** http://localhost:8080

2. **Generate JWT tokens:**
   ```bash
   cd ../scripts
   export JWT_SECRET="your-jwt-secret-key"
   ./generate-jwt.sh
   ```

3. **Copy token from `tokens/tokens.env`**

4. **Paste token in the portal and start testing APIs**

