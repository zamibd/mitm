FROM golang:1.26.2-alpine AS builder

WORKDIR /app

# Install necessary tools
RUN apk add --no-cache make git

# Download dependencies
COPY go.mod go.sum ./
RUN go mod download

# Copy source code and build
COPY . .
RUN make build

# Create the final minimal image
FROM alpine:3.23.3

WORKDIR /app

# Install ca-certificates for standard SSL/TLS operations and tzdata for timezone support
RUN apk upgrade --no-cache musl && \
    apk add --no-cache ca-certificates tzdata && \
    addgroup -S appgroup && \
    adduser -S appuser -G appgroup -h /home/appuser

USER appuser

# Copy the built binaries
COPY --from=builder /app/MITM /usr/local/bin/MITM
COPY --from=builder /app/dummycert /usr/local/bin/dummycert

ENTRYPOINT ["MITM"]
