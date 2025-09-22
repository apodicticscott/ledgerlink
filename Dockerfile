FROM golang:1.23-alpine AS build
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN go build -o ledgerlink ./cmd/server

FROM alpine:3.18
WORKDIR /app
COPY --from=build /app/ledgerlink .
EXPOSE 8080
CMD ["./ledgerlink"]