.PHONY: help traefik-up traefik-down traefik-restart traefik-logs traefik-status traefik-clean status

# Default target
help:
	@echo "Docker Services - Shared Development Infrastructure"
	@echo ""
	@echo "Manage standalone Docker services used across multiple projects"
	@echo ""
	@echo "Available commands:"
	@echo "  make status            - Show status of all services"
	@echo ""
	@echo "Traefik Reverse Proxy:"
	@echo "  make traefik-up        - Start Traefik (daemon mode)"
	@echo "  make traefik-down      - Stop Traefik"
	@echo "  make traefik-restart   - Restart Traefik"
	@echo "  make traefik-logs      - View Traefik logs (follow)"
	@echo "  make traefik-status    - Check Traefik status"
	@echo "  make traefik-clean     - Stop and remove Traefik (keeps network)"
	@echo ""
	@echo "Service directories:"
	@echo "  ~/docker-services/traefik/    - Traefik reverse proxy"
	@echo ""
	@echo "Future: Add databases, cache services, backend services for debugging/testing"

# Traefik commands
traefik-up:
	@echo "🚀 Starting Traefik..."
	@cd traefik && docker compose up -d
	@echo "✅ Traefik running on:"
	@echo "   - HTTP:      http://localhost:80"
	@echo "   - HTTPS:     https://localhost:443"
	@echo "   - Dashboard: http://localhost:8080"

traefik-down:
	@echo "⏹️  Stopping Traefik..."
	@cd traefik && docker compose down

traefik-restart:
	@echo "🔄 Restarting Traefik..."
	@cd traefik && docker compose restart

traefik-logs:
	@echo "📋 Traefik logs (Ctrl+C to exit)..."
	@cd traefik && docker compose logs -f

traefik-status:
	@echo "📊 Traefik Status:"
	@docker ps --filter "name=traefik" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
	@echo ""
	@echo "🌐 Network:"
	@docker network inspect traefik-public --format "{{.Name}} ({{len .Containers}} containers connected)" 2>/dev/null || echo "  traefik-public network not found"

traefik-clean:
	@echo "🧹 Cleaning up Traefik..."
	@cd traefik && docker compose down -v
	@echo "✅ Traefik stopped and removed"
	@echo "ℹ️  traefik-public network preserved for project connections"

# Overall status
status:
	@echo "📊 Docker Services Status"
	@echo ""
	@echo "Traefik:"
	@docker ps --filter "name=traefik" --format "  {{.Names}}: {{.Status}}" 2>/dev/null || echo "  Not running"
	@echo ""
	@echo "Networks:"
	@docker network ls --filter "name=traefik-public" --format "  {{.Name}}: {{.Driver}}" 2>/dev/null || echo "  No shared networks"
	@echo ""
	@echo "To start services:"
	@echo "  make traefik-up"
