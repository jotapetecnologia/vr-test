package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"vr_test_go/internal/config"
	"vr_test_go/internal/handler"
	"vr_test_go/internal/messaging"
	"vr_test_go/internal/middleware"
	"vr_test_go/internal/storage"
)

func main() {
	// Carregar configurações
	cfg := config.LoadConfig()
	log.Printf("Iniciando API na porta %s", cfg.Port)

	// Inicializar storage em memória
	memoryStorage := storage.NewMemoryStorage()

	// Inicializar message publisher
	messagePublisher, err := messaging.NewMessagePublisher(cfg)
	if err != nil {
		log.Fatalf("Erro ao inicializar message publisher: %v", err)
	}
	defer messagePublisher.Close()

	// Inicializar message consumer
	messageConsumer, err := messaging.NewMessageConsumer(cfg, memoryStorage)
	if err != nil {
		log.Fatalf("Erro ao inicializar message consumer: %v", err)
	}
	defer messageConsumer.Close()

	// Iniciar message consumer em goroutine
	if err := messageConsumer.Start(); err != nil {
		log.Fatalf("Erro ao iniciar message consumer: %v", err)
	}

	// Inicializar status consumer
	statusConsumer, err := messaging.NewStatusConsumer(cfg, memoryStorage)
	if err != nil {
		log.Fatalf("Erro ao inicializar status consumer: %v", err)
	}
	defer statusConsumer.Close()

	// Iniciar status consumer em goroutine
	if err := statusConsumer.Start(); err != nil {
		log.Fatalf("Erro ao iniciar status consumer: %v", err)
	}

	// Inicializar handlers
	notificationHandler := handler.NewNotificationHandler(messagePublisher, memoryStorage)

	// Configurar rotas
	mux := http.NewServeMux()
	mux.HandleFunc("/api/messages", notificationHandler.HandleMessage)
	mux.HandleFunc("/api/messages/status/", notificationHandler.HandleMessageStatus)

	// Configurar servidor HTTP com middleware CORS
	server := &http.Server{
		Addr:    ":" + cfg.Port,
		Handler: middleware.CORS(mux),
	}

	// Iniciar servidor em goroutine
	go func() {
		log.Printf("Servidor iniciado em http://localhost:%s", cfg.Port)
		if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("Erro ao iniciar servidor: %v", err)
		}
	}()

	// Aguardar sinal de interrupção
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	log.Println("Encerrando servidor...")

	// Graceful shutdown
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	if err := server.Shutdown(ctx); err != nil {
		log.Printf("Erro ao encerrar servidor: %v", err)
	}

	log.Println("Servidor encerrado")
}