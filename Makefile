# LedgerLink Makefile
# Go parameters
GOCMD=go
GOBUILD=$(GOCMD) build
GOCLEAN=$(GOCMD) clean
GOTEST=$(GOCMD) test
GOGET=$(GOCMD) get
GOMOD=$(GOCMD) mod
BINARY_NAME=ledgerlink
BINARY_UNIX=$(BINARY_NAME)_unix
MAIN_PATH=./cmd/server

# Docker parameters
DOCKER_COMPOSE=docker-compose
DOCKER=docker
IMAGE_NAME=ledgerlink
TAG=latest

# Database parameters
DB_HOST=localhost
DB_PORT=5433
DB_USER=postgres
DB_PASSWORD=postgres
DB_NAME=ledgerlink
DATABASE_URL=postgres://$(DB_USER):$(DB_PASSWORD)@$(DB_HOST):$(DB_PORT)/$(DB_NAME)?sslmode=disable

# Help target
.PHONY: help
help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Build targets
.PHONY: build
build: ## Build the application
	$(GOBUILD) -o $(BINARY_NAME) -v $(MAIN_PATH)

.PHONY: build-linux
build-linux: ## Build for Linux
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 $(GOBUILD) -o $(BINARY_UNIX) -v $(MAIN_PATH)

.PHONY: clean
clean: ## Clean build artifacts
	$(GOCLEAN)
	rm -f $(BINARY_NAME)
	rm -f $(BINARY_UNIX)

# Development targets
.PHONY: run
run: ## Run the application locally
	$(GOCMD) run $(MAIN_PATH)

.PHONY: dev
dev: ## Run with hot reload (requires air)
	air

.PHONY: install-tools
install-tools: ## Install development tools
	$(GOGET) github.com/cosmtrek/air@latest
	$(GOGET) github.com/golangci/golangci-lint/cmd/golangci-lint@latest
	$(GOGET) github.com/swaggo/swag/cmd/swag@latest

# Docker targets
.PHONY: docker-build
docker-build: ## Build Docker image
	$(DOCKER) build -t $(IMAGE_NAME):$(TAG) .

.PHONY: docker-run
docker-run: ## Run Docker container
	$(DOCKER) run -p 8080:8080 $(IMAGE_NAME):$(TAG)

.PHONY: docker-up
docker-up: ## Start all services with Docker Compose
	$(DOCKER_COMPOSE) up -d

.PHONY: docker-down
docker-down: ## Stop all services with Docker Compose
	$(DOCKER_COMPOSE) down

.PHONY: docker-logs
docker-logs: ## Show Docker Compose logs
	$(DOCKER_COMPOSE) logs -f

.PHONY: docker-clean
docker-clean: ## Clean Docker containers and images
	$(DOCKER_COMPOSE) down -v
	$(DOCKER) system prune -f

# Database targets
.PHONY: db-up
db-up: ## Start only database services
	$(DOCKER_COMPOSE) up -d db redis

.PHONY: db-down
db-down: ## Stop database services
	$(DOCKER_COMPOSE) stop db redis

.PHONY: db-migrate
db-migrate: ## Run database migrations
	@echo "Running migrations..."
	@$(DOCKER) exec -i ledgerlink-db-1 psql -U $(DB_USER) -d $(DB_NAME) < internal/db/migrations/001_create_tables.sql

.PHONY: db-reset
db-reset: ## Reset database (drop and recreate)
	$(DOCKER_COMPOSE) down -v
	$(DOCKER_COMPOSE) up -d db redis
	@sleep 5
	$(MAKE) db-migrate

.PHONY: db-connect
db-connect: ## Connect to database
	$(DOCKER) exec -it ledgerlink-db-1 psql -U $(DB_USER) -d $(DB_NAME)

# Testing targets
.PHONY: test
test: ## Run tests
	$(GOTEST) -v ./...

.PHONY: test-coverage
test-coverage: ## Run tests with coverage
	$(GOTEST) -v -coverprofile=coverage.out ./...
	$(GOCMD) tool cover -html=coverage.out -o coverage.html

.PHONY: test-integration
test-integration: ## Run integration tests
	$(GOTEST) -v -tags=integration ./...

# Code quality targets
.PHONY: lint
lint: ## Run linter
	golangci-lint run

.PHONY: fmt
fmt: ## Format code
	$(GOCMD) fmt ./...

.PHONY: vet
vet: ## Run go vet
	$(GOCMD) vet ./...

.PHONY: mod-tidy
mod-tidy: ## Tidy go modules
	$(GOMOD) tidy

.PHONY: mod-download
mod-download: ## Download go modules
	$(GOMOD) download

# API documentation targets
.PHONY: docs
docs: ## Generate API documentation
	swag init -g $(MAIN_PATH)/main.go -o ./docs

.PHONY: docs-serve
docs-serve: ## Serve API documentation
	@echo "API documentation will be available at http://localhost:8080/swagger/index.html"
	$(GOCMD) run $(MAKEFILE_PATH) run

# Development workflow targets
.PHONY: setup
setup: ## Initial project setup
	$(MAKE) mod-download
	$(MAKE) install-tools
	$(MAKE) docker-up
	@sleep 10
	$(MAKE) db-migrate
	@echo "Setup complete! Run 'make run' to start the server."

.PHONY: dev-setup
dev-setup: ## Setup development environment
	$(MAKE) setup
	@echo "Development environment ready!"

.PHONY: check
check: ## Run all checks (lint, test, vet)
	$(MAKE) fmt
	$(MAKE) vet
	$(MAKE) lint
	$(MAKE) test

# Production targets
.PHONY: build-prod
build-prod: ## Build production binary
	CGO_ENABLED=0 $(GOBUILD) -a -installsuffix cgo -ldflags '-w -s' -o $(BINARY_NAME) $(MAIN_PATH)

.PHONY: deploy
deploy: ## Deploy to production (placeholder)
	@echo "Deploy target - implement based on your deployment strategy"

# Utility targets
.PHONY: logs
logs: ## Show application logs
	$(DOCKER_COMPOSE) logs -f api

.PHONY: status
status: ## Show service status
	$(DOCKER_COMPOSE) ps

.PHONY: health
health: ## Check application health
	@curl -f http://localhost:8080/api/health || echo "Service is not running"

# Default target
.DEFAULT_GOAL := help
