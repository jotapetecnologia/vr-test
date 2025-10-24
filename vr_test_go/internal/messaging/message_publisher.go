package messaging

import (
	"encoding/json"
	"fmt"
	"log"

	amqp "github.com/rabbitmq/amqp091-go"
	"vr_test_go/internal/config"
	"vr_test_go/internal/model"
)

// MessagePublisher gerencia a publicação de mensagens no RabbitMQ
type MessagePublisher struct {
	conn    *amqp.Connection
	channel *amqp.Channel
	config  *config.Config
}

// NewMessagePublisher cria uma nova instância do message publisher
func NewMessagePublisher(cfg *config.Config) (*MessagePublisher, error) {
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
		return nil, fmt.Errorf("falha ao declarar fila: %w", err)
	}

	return &MessagePublisher{
		conn:    conn,
		channel: channel,
		config:  cfg,
	}, nil
}

// PublishNotification publica uma notificação na fila
func (p *MessagePublisher) PublishNotification(req *model.MessageRequest) error {
	body, err := json.Marshal(req)
	if err != nil {
		return fmt.Errorf("falha ao serializar mensagem: %w", err)
	}

	err = p.channel.Publish(
		"",                        // exchange
		p.config.MessageQueueName, // routing key
		false,                     // mandatory
		false,                     // immediate
		amqp.Publishing{
			ContentType: "application/json",
			Body:        body,
		},
	)

	if err != nil {
		return fmt.Errorf("falha ao publicar mensagem: %w", err)
	}

	log.Printf("DEBUG: Mensagem publicada na fila %s: %s", p.config.MessageQueueName, req.Uuid)
	return nil
}

// Close fecha as conexões
func (p *MessagePublisher) Close() error {
	if p.channel != nil {
		p.channel.Close()
	}
	if p.conn != nil {
		return p.conn.Close()
	}
	return nil
}
