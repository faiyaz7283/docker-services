# Traefik Reverse Proxy

Standalone Traefik service providing domain-based routing and SSL termination for all local development projects.

## Purpose

- **Domain-based routing**: Access services via `https://*.local` instead of `localhost:port`
- **SSL termination**: Automatic HTTPS with trusted local certificates
- **Multi-project support**: Single Traefik instance serves multiple projects
- **Zero port conflicts**: Services use internal ports, Traefik handles external access
- **Production-like setup**: Mirror production architecture in development

## Architecture

```mermaid
flowchart LR
    Browser[Browser] -->|HTTPS| Traefik[Traefik :443]
    Traefik -->|Host: dashtam.local| App1[Dashtam App]
    Traefik -->|Host: test.dashtam.local| App2[Test App]
    Traefik -->|Host: other.local| App3[Other Projects]
    
    Network[traefik-public network]
    
    App1 -.-> Network
    App2 -.-> Network
    App3 -.-> Network
    Traefik -.-> Network
```

**Key components:**

- **Traefik container**: Routes traffic based on domain names
- **Shared network**: `traefik-public` bridge network
- **SSL certificates**: Wildcard `*.local` certificate via mkcert
- **Project labels**: Services declare routing rules via Docker labels

## Setup

### 1. Install mkcert

```bash
brew install mkcert
mkcert -install
```

### 2. Generate SSL Certificates

```bash
cd ~/docker-services/traefik/certs
mkcert "*.local" localhost
```

**Output:**

- `_wildcard.local.pem` (certificate)
- `_wildcard.local-key.pem` (private key)

### 3. Update /etc/hosts

```bash
sudo nano /etc/hosts
```

Add entries:

```text
127.0.0.1 traefik.local
127.0.0.1 dashtam.local
127.0.0.1 test.dashtam.local
```

### 4. Start Traefik

```bash
cd ~/docker-services/traefik
make up
```

**Verify:**

- Dashboard: `http://localhost:8080`
- HTTPS: `https://traefik.local` (should show 404 - no backend)

## Usage

### Makefile Targets

```bash
make up        # Start Traefik
make down      # Stop Traefik
make restart   # Restart Traefik
make logs      # View logs
make status    # Show container status
make clean     # Remove container and network
```

### Accessing Services

Once projects are configured:

- Dashtam Dev: `https://dashtam.local`
- Dashtam Test: `https://test.dashtam.local`
- Dashboard: `http://localhost:8080`

## Project Integration

### Step 1: Connect to traefik-public Network

In your project's `docker-compose.yml`:

```yaml
services:
  app:
    networks:
      - traefik-public
      - your-app-network

networks:
  traefik-public:
    external: true
  your-app-network:
    driver: bridge
```

### Step 2: Add Traefik Labels

```yaml
services:
  app:
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.your-app.rule=Host(`your-app.local`)"
      - "traefik.http.routers.your-app.entrypoints=websecure"
      - "traefik.http.routers.your-app.tls=true"
      - "traefik.http.services.your-app.loadbalancer.server.port=8000"
```

**Label breakdown:**

- `traefik.enable=true` - Enable Traefik for this service
- `rule=Host(...)` - Domain-based routing
- `entrypoints=websecure` - Use HTTPS (port 443)
- `tls=true` - Enable TLS
- `loadbalancer.server.port` - Internal container port

### Step 3: Expose Internal Port

```yaml
services:
  app:
    expose:
      - 8000
    # No ports: mapping needed
```

Use `expose` instead of `ports` - Traefik handles external access.

### Step 4: Add /etc/hosts Entry

```bash
sudo nano /etc/hosts
```

Add:

```text
127.0.0.1 your-app.local
```

### Step 5: Start Services

```bash
# Ensure Traefik is running
cd ~/docker-services/traefik
make up

# Start your project
cd ~/your-project
docker compose up -d
```

## Configuration Files

### docker-compose.yml

- Traefik v3.5 image
- Ports: 80 (HTTP), 443 (HTTPS), 8080 (Dashboard)
- Networks: `traefik-public` (bridge)
- Volumes: Docker socket, config files, certificates

### traefik.yml

- Docker provider with automatic discovery
- File provider for TLS configuration
- Entrypoints: `web` (80), `websecure` (443)
- Access logging enabled

### certs/tls.yml

- TLS certificate configuration
- Wildcard certificate for `*.local`
- Default certificate for all domains

## Troubleshooting

### 404 Not Found

**Cause:** Service not registered with Traefik

**Fix:**

1. Check service has correct labels
2. Verify service is on `traefik-public` network
3. Check Traefik dashboard: `http://localhost:8080`

### Certificate Warnings

**Cause:** mkcert CA not installed

**Fix:**

```bash
mkcert -install
```

### Port Already in Use

**Cause:** Another service using ports 80, 443, or 8080

**Fix:**

```bash
# Check what's using the port
lsof -i :443
lsof -i :80
lsof -i :8080

# Stop conflicting service or change Traefik ports
```

### Service Not Accessible

**Cause:** DNS entry missing

**Fix:**

```bash
# Add to /etc/hosts
sudo nano /etc/hosts
# Add: 127.0.0.1 your-domain.local
```

## Network Details

**Network:** `traefik-public`

- **Type:** bridge
- **Driver:** bridge
- **Scope:** local
- **Created by:** Traefik compose file

**Inspect network:**

```bash
docker network inspect traefik-public
```

## Security Notes

- **Development only**: This setup is for local development
- **Trusted certificates**: mkcert installs local CA (trusted by system)
- **No production use**: Use Let's Encrypt or proper CA for production
- **Docker socket**: Traefik has read-only access to Docker socket

## Migration to Production

Production Traefik configuration differs:

- Use Let's Encrypt for SSL certificates
- Remove Docker socket access (use API or file provider)
- Add authentication for dashboard
- Configure rate limiting
- Use Docker secrets for sensitive config
- Enable more comprehensive logging

---

Created: 2025-11-08 | Last Updated: 2025-11-08
