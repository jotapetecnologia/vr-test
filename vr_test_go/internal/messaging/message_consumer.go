package messaging

import (
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"time"

	"vr_test_go/internal/config"
	"vr_test_go/internal/model"
	"vr_test_go/internal/storage"

	amqp "github.com/rabbitmq/amqp091-go"
)

// MessageConsumer gerencia o consumo de mensagens do RabbitMQ
type MessageConsumer struct {
	conn            *amqp.Connection
	channel         *amqp.Channel
	config          *config.Config
	storage         *storage.MemoryStorage
	statusPublisher *StatusPublisher
}

// NewMessageConsumer cria uma nova instância do message consumer
func NewMessageConsumer(cfg *config.Config, storage *storage.MemoryStorage) (*MessageConsumer, error) {
	conn, err := amqp.Dial(cfg.RabbitMQURL)
	if err != nil {
		return nil, fmt.Errorf("falha ao conectar com RabbitMQ: %w", err)
	}

	channel, err := conn.Channel()
	if err != nil {
		conn.Close()
		return nil, fmt.Errorf("falha ao abrir canal: %w", err)
	}

	// Declarar a fila de entrada
	_, err = channel.QueueDeclare(
		cfg.MessageQueueName, // nome da fila
		true,                 // durable
		false,                // delete when unused
		false,                // exclusive
		false,                // no-wait
		nil,                  // arguments
	)
	if err != nil {
		channel.Close()
		conn.Close()
		return nil, fmt.Errorf("falha ao declarar fila de entrada: %w", err)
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

	// Criar status publisher para publicar status
	statusPublisher, err := NewStatusPublisher(cfg)
	if err != nil {
		channel.Close()
		conn.Close()
		return nil, fmt.Errorf("falha ao criar status publisher: %w", err)
	}

	return &MessageConsumer{
		conn:            conn,
		channel:         channel,
		config:          cfg,
		storage:         storage,
		statusPublisher: statusPublisher,
	}, nil
}

// Start inicia o consumo de mensagens
func (c *MessageConsumer) Start() error {
	msgs, err := c.channel.Consume(
		c.config.MessageQueueName, // queue
		"",                        // consumer
		false,                     // auto-ack
		false,                     // exclusive
		false,                     // no-local
		false,                     // no-wait
		nil,                       // args
	)
	if err != nil {
		return fmt.Errorf("falha ao registrar consumer: %w", err)
	}

	log.Printf("Consumer iniciado para a fila: %s", c.config.MessageQueueName)

	// Processar mensagens em goroutine
	go func() {
		log.Printf("DEBUG: Aguardando mensagens na fila %s", c.config.MessageQueueName)
		for msg := range msgs {
			log.Printf("DEBUG: Mensagem recebida da fila %s", c.config.MessageQueueName)
			c.processMessage(msg)
		}
	}()

	return nil
}

// processMessage processa uma mensagem recebida
func (c *MessageConsumer) processMessage(msg amqp.Delivery) {
	defer func() {
		if r := recover(); r != nil {
			log.Printf("Erro ao processar mensagem: %v", r)
			msg.Nack(false, false) // Rejeitar mensagem em caso de erro
		}
	}()

	var req model.MessageRequest
	if err := json.Unmarshal(msg.Body, &req); err != nil {
		log.Printf("Erro ao deserializar mensagem: %v", err)
		msg.Nack(false, false)
		return
	}

	log.Printf("Processando mensagem: %s", req.Uuid)

	// Simulando processamento (1-2 segundos)
	processingTime := time.Duration(1+rand.Intn(2)) * time.Second
	time.Sleep(processingTime)

	// Simulando sucesso ou falha (70% sucesso, 30% falha)
	var status string
	if rand.Float32() < 0.7 {
		status = "PROCESSADO_SUCESSO"
	} else {
		status = "FALHA_PROCESSAMENTO"
	}

	// Publicar status na fila de status
	statusMsg := &model.MessageStatus{
		Uuid:   req.Uuid,
		Status: status,
	}

	if err := c.statusPublisher.PublishStatus(statusMsg); err != nil {
		log.Printf("Erro ao publicar status: %v", err)
		msg.Nack(false, false)
		return
	}

	// Confirmar processamento da mensagem
	msg.Ack(false)
	log.Printf("Mensagem processada com sucesso: %s - Status: %s", req.Uuid, status)
}

// Close fecha as conexões
func (c *MessageConsumer) Close() error {
	if c.statusPublisher != nil {
		c.statusPublisher.Close()
	}
	if c.channel != nil {
		c.channel.Close()
	}
	if c.conn != nil {
		return c.conn.Close()
	}
	return nil
}
