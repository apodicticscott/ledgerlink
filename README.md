# LedgerLink
LedgerLink is a cloud-native backend system for collaborative expense tracking (think Splitwise but with a distributed architecture). The project emphasizes performance, scalability, and reliability in real-world backend engineering scenarios.

## 🎯 Overview
* REST & gRPC APIs: Provide REST endpoints for standard clients and gRPC services for high-performance inter-service communication.
* User & Group Management: Secure authentication and role-based authorization with JWT.
* Expense Ledger System: Store transactions, balances, and settlements in PostgreSQL with ACID guarantees.
* Caching Layer: Use Redis for frequently accessed balance calculations and query results.
* Event-Driven Architecture: Kafka (or NATS) integration for publishing expense updates and enabling eventual consistency.
* Observability: Expose Prometheus metrics and build Grafana dashboards for system health and performance.
* Scalability: Containerize with Docker and orchestrate with Kubernetes for horizontal scaling and high availability.
* Testing: Implemented unit and integration tests in Go, including test containers for database validation.

### Installation

```bash
# Clone the repository
git clone https://github.com/apodicticscott/ledgerlink.git
cd ledgerlink

# Start services (PostgreSQL + Redis)
docker-compose up -d

# Run migrations (manual step - see TODO)
# TODO: Add migration command to Makefile

# Start the server
go run cmd/server/main.go
```

## 🚧 Current Status

**✅ Implemented:**
- Basic REST API with Gin framework
- PostgreSQL database with GORM ORM
- User, Group, and Expense models with UUID primary keys
- Core API endpoints (users, groups, expenses, balance)
- Docker Compose setup for local development
- Health check endpoint with database connectivity

**🔄 In Progress:**
- Password hashing (currently storing plain text)
- Group member management
- Comprehensive error handling

**📋 TODO:**
- See detailed TODO list below

## 📋 TODO List

### 🔐 Security & Authentication
- [ ] Implement password hashing using bcrypt for user passwords
- [ ] Add JWT authentication and authorization middleware
- [ ] Add comprehensive input validation and error handling

### 👥 Group Management
- [ ] Implement group member management (add/remove users from groups)
- [ ] Add group invitation system
- [ ] Add user profile management (name, avatar, etc.)

### 💰 Expense Features
- [ ] Implement expense splitting logic (equal split, custom splits)
- [ ] Add settlement calculations to determine who owes whom
- [ ] Add expense categorization and filtering

### 🗄️ Database & Infrastructure
- [ ] Create database migration system and add to Makefile
- [ ] Implement Redis caching for balance calculations and frequent queries
- [ ] Add configuration management with environment variables

### 🚀 API & Performance
- [ ] Add gRPC API alongside REST API
- [ ] Add OpenAPI/Swagger documentation
- [ ] Implement structured logging with log levels

### 📊 Monitoring & Observability
- [ ] Add Prometheus metrics and monitoring
- [ ] Implement event-driven architecture with Kafka/NATS

### 🧪 Testing
- [ ] Write comprehensive unit tests for all handlers and models
- [ ] Create integration tests with test containers

### ☸️ Deployment
- [ ] Create Kubernetes deployment manifests

## 🛠 Tech Stack

| Component | Technology |
|-----------|------------|
| **Language** | Go 1.23+ |
| **Web Framework** | Gin (REST) |
| **Database** | PostgreSQL 15, Redis 7 |
| **ORM** | GORM |
| **Containerization** | Docker, Docker Compose |
| **UUID** | Google UUID |

## Repo Structure
```
ledgerlink/
├── api/
│   └── proto/                    # gRPC protocol definitions
├── cmd/
│   └── server/
│       └── main.go              # Application entry point
├── internal/
│   ├── db/
│   │   └── migrations/
│   │       └── 001_create_tables.sql  # Database schema
│   └── handlers/
│       └── handlers.go          # HTTP request handlers
├── pkg/
│   └── models/
│       └── models.go            # Data models (User, Group, Expense, etc.)
├── deployments/                 # Kubernetes manifests
├── scripts/                     # Utility scripts
├── tests/                       # Test files
├── docker-compose.yml           # Local development setup
├── Dockerfile                   # Container configuration
├── Makefile                     # Build commands
├── go.mod                       # Go module dependencies
└── README.md                    # This file
```

## 📌 API Examples

### Health Check

```bash
# Check API health
curl -X GET http://localhost:8080/api/health
```

**Response:**
```json
{
  "status": "healthy",
  "message": "Service is running properly"
}
```

### User Management

```bash
# Create a new user
curl -X POST http://localhost:8080/api/users \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "securepassword123"
  }'
```

**Response:**
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "email": "user@example.com",
  "created_at": "2024-01-15T10:30:00Z"
}
```

### Group Management

```bash
# Create a new group
curl -X POST http://localhost:8080/api/groups \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Roommates"
  }'
```

**Response:**
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440001",
  "name": "Roommates",
  "created_at": "2024-01-15T10:30:00Z"
}
```

### Expense Management

```bash
# Add an expense to a group
curl -X POST http://localhost:8080/api/groups/550e8400-e29b-41d4-a716-446655440001/expenses \
  -H "Content-Type: application/json" \
  -d '{
    "payer_id": "550e8400-e29b-41d4-a716-446655440000",
    "amount": 50.00,
    "description": "Grocery shopping"
  }'
```

**Response:**
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440002",
  "group_id": "550e8400-e29b-41d4-a716-446655440001",
  "user_id": "550e8400-e29b-41d4-a716-446655440000",
  "amount": 50.00,
  "description": "Grocery shopping",
  "created_at": "2024-01-15T10:30:00Z"
}
```

### Balance Check

```bash
# Get group balance
curl -X GET http://localhost:8080/api/groups/550e8400-e29b-41d4-a716-446655440001/balance
```

**Response:**
```json
{
  "group_id": "550e8400-e29b-41d4-a716-446655440001",
  "total": 50.00
}
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🧑‍💻 Resume Pitch

**LedgerLink** –
- Strong backend design (APIs, DB schema, services).
- Cloud-native skills (Docker, Kubernetes, monitoring).
- Performance-oriented Golang development (gRPC, Redis).
- Practical project that employers can immediately relate to (finance/expense apps are common).


--- 

<3 