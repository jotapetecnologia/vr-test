package config

import (
	"log"
	"os"
)

// Configurações da aplicação
type Config struct {
	RabbitMQURL      string
	Port             string
	MessageQueueName string
	StatusQueueName  string
}

// Carrega as configurações da aplicação
func LoadConfig() *Config {
	config := &Config{
		RabbitMQURL:      getEnv("RABBITMQ_URL", "amqp://bjnuffmq:gj-YQIiEXyfxQxjsZtiYDKeXIT8ppUq7@jaragua-01.lmq.cloudamqp.com/bjnuffmq"),
		Port:             getEnv("PORT", "8090"),
		MessageQueueName: getEnv("MESSAGE_QUEUE_NAME", "fila.notificacao.entrada.joao"),
		StatusQueueName:  getEnv("STATUS_QUEUE_NAME", "fila.notificacao.status.joao"),
	}

	// Log das configurações
	log.Printf("Configurações carregadas:")
	log.Printf("  Port: %s", config.Port)
	log.Printf("  Message Queue Name: %s", config.MessageQueueName)
	log.Printf("  Status Queue Name: %s", config.StatusQueueName)
	log.Printf("  RabbitMQ URL: %s", config.RabbitMQURL)

	return config
}

// Retorna o valor da variável de ambiente ou o valor padrão
func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}
