package messaging

import (
	"encoding/json"
	"fmt"
	"log"

	"vr_test_go/internal/config"
	"vr_test_go/internal/model"
	"vr_test_go/internal/storage"

	amqp "github.com/rabbitmq/amqp091-go"
)

// StatusConsumer gerencia o consumo de mensagens de status do RabbitMQ
type StatusConsumer struct {
	conn    *amqp.Connection
	channel *amqp.Channel
	config  *config.Config
	storage *storage.MemoryStorage
}

// NewStatusConsumer cria uma nova instância do status consumer
func NewStatusConsumer(cfg *config.Config, storage *storage.MemoryStorage) (*StatusConsumer, error) {
	conn, err := amqp.Dial(cfg.RabbitMQURL)
	if err != nil {
		return nil, fmt.Errorf("falha ao conectar com RabbitMQ: %w", err)
	}

	channel, err := conn.Channel()
	if err != nil {
		conn.Close()
		return nil, fmt.Errorf("falha ao abrir canal: %w", err)
	}

	// Declarar a fila de status
	_, err = channel.QueueDeclare(
		cfg.StatusQueueName, // nome da fila
		true,                // durable
		false,               // delete when unused
		false,               // exclusive
		false,               // no-wait
		nil,                 // arguments
	)
	if err != nil {
		channel.Close()
		conn.Close()
		return nil, fmt.Errorf("falha ao declarar fila de status: %w", err)
	}

	return &StatusConsumer{
		conn:    conn,
		channel: channel,
		config:  cfg,
		storage: storage,
	}, nil
}

// Start inicia o consumo de mensagens de status
func (sc *StatusConsumer) Start() error {
	msgs, err := sc.channel.Consume(
		sc.config.StatusQueueName, // queue
		"",                        // consumer
		false,                     // auto-ack
		false,                     // exclusive
		false,                     // no-local
		false,                     // no-wait
		nil,                       // args
	)
	if err != nil {
		return fmt.Errorf("falha ao registrar status consumer: %w", err)
	}

	log.Printf("Status Consumer iniciado para a fila: %s", sc.config.StatusQueueName)

	// Processar mensagens em goroutine
	go func() {
		log.Printf("DEBUG: Aguardando mensagens de status na fila %s", sc.config.StatusQueueName)
		for msg := range msgs {
			log.Printf("DEBUG: Mensagem de status recebida da fila %s", sc.config.StatusQueueName)
			sc.processStatusMessage(msg)
		}
	}()

	return nil
}

// processStatusMessage processa uma mensagem de status recebida
func (sc *StatusConsumer) processStatusMessage(msg amqp.Delivery) {
	defer func() {
		if r := recover(); r != nil {
			log.Printf("Erro ao processar mensagem de status: %v", r)
			msg.Nack(false, false) // Rejeitar mensagem em caso de erro
		}
	}()

	var statusMsg model.MessageStatus
	if err := json.Unmarshal(msg.Body, &statusMsg); err != nil {
		log.Printf("Erro ao deserializar mensagem de status: %v", err)
		msg.Nack(false, false)
		return
	}

	log.Printf("Processando status: %s - %s", statusMsg.Uuid, statusMsg.Status)

	// Atualizar status no storage
	sc.storage.SetStatus(statusMsg.Uuid, statusMsg.Status)

	// Confirmar processamento da mensagem
	msg.Ack(false)
	log.Printf("Status atualizado com sucesso: %s - %s", statusMsg.Uuid, statusMsg.Status)
}

// Close fecha as conexões
func (sc *StatusConsumer) Close() error {
	if sc.channel != nil {
		sc.channel.Close()
	}
	if sc.conn != nil {
		return sc.conn.Close()
	}
	return nil
}
