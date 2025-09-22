package main

import (
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"

	"github.com/apodicticscott/ledgerlink/internal/handlers"
)

func main() {
	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		dsn = "postgres://postgres:postgres@db:5432/ledgerlink?sslmode=disable"
	}

	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("failed to connect to db:", err)
	}

	r := gin.Default()
	api := r.Group("/api")

	api.POST("/users", handlers.CreateUser(db))
	api.POST("/groups", handlers.CreateGroup(db))
	api.POST("/groups/:id/expenses", handlers.AddExpense(db))
	api.GET("/groups/:id/balance", handlers.GetGroupBalance(db))
	api.GET("/health", handlers.HealthCheck(db))

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	r.Run(":" + port)
}
