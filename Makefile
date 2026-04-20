.PHONY: all build run test clean docker-build docker-up docker-down docker-logs fmt

# Variables
BINARY_NAME=MITM
DUMMY_CERT_BINARY=dummycert

all: build

## 🏗️  Native Build & Run
# Build the native Go binaries
build:
	@echo "Building binaries..."
	CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o $(BINARY_NAME) cmd/MITM/*.go
	go build -o $(DUMMY_CERT_BINARY) cmd/dummycert/main.go

# Run the native Go project without building a static binary
run:
	@echo "Running $(BINARY_NAME) locally..."
	go run cmd/MITM/*.go

## 🧪 Testing & Formatting
# Format Go code
fmt:
	@echo "Formatting code..."
	go fmt ./...

# Run all tests
test:
	@echo "Running tests..."
	go test ./... -v -race -count=1

## 🐳 Docker Deployment
# Build the docker compose image
docker-build:
	@echo "Building docker image..."
	docker compose build

# Start the docker container in the background
docker-up:
	@echo "Starting $(BINARY_NAME) in Docker..."
	docker compose up -d --build

# Stop the docker container
docker-down:
	@echo "Stopping $(BINARY_NAME) in Docker..."
	docker compose down

# Tail the logs of the running docker container
docker-logs:
	docker compose logs -f

## 🧹 Cleanup
# Clean up built artifacts and certs
clean:
	@echo "Cleaning up..."
	rm -f $(BINARY_NAME) $(DUMMY_CERT_BINARY)
	rm -rf certs/
