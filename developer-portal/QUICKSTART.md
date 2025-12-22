# Quick Start - Docker Deployment

## 🚀 Start Portal

```bash
cd developer-portal
./docker-start.sh
```

Portal will be available at: **http://localhost:8080**

## 🛑 Stop Portal

```bash
./docker-stop.sh
```

## 📋 Common Commands

```bash
# View logs
docker-compose logs -f

# Restart
docker-compose restart

# Rebuild after changes
docker-compose build --no-cache
docker-compose up -d

# Check status
docker-compose ps

# Stop and remove
docker-compose down
```

## 🔧 Manual Docker Commands

```bash
# Build
docker build -t ace-validator-portal .

# Run
docker run -d -p 8080:80 --name ace-validator-portal ace-validator-portal

# Stop
docker stop ace-validator-portal
docker rm ace-validator-portal
```

## ✅ Verify It's Working

1. Open browser: http://localhost:8080
2. You should see the Swagger UI portal
3. The OpenAPI spec should load automatically

## 🐛 Troubleshooting

**Port already in use?**
```bash
# Change port in docker-compose.yml
ports:
  - "3000:80"  # Use port 3000 instead
```

**Container won't start?**
```bash
docker-compose logs
```

**Need to rebuild?**
```bash
docker-compose build --no-cache
docker-compose up -d
```

