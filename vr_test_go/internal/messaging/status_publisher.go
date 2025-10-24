package messaging

import (
	"encoding/json"
	"fmt"
	"log"

	amqp "github.com/rabbitmq/amqp091-go"
	"vr_test_go/internal/config"
	"vr_test_go/internal/model"
)

// StatusPublisher gerencia a publicação de status no RabbitMQ
type StatusPublisher struct {
	conn    *amqp.Connection
	channel *amqp.Channel
	config  *config.Config
}

// NewStatusPublisher cria uma nova instância do status publisher
func NewStatusPublisher(cfg *config.Config) (*StatusPublisher, error) {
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
		true,                 // durable
		false,                // delete when unused
		false,                // exclusive
		false,                // no-wait
		nil,                  // arguments
	)
	if err != nil {
		channel.Close()
		conn.Close()
		return nil, fmt.Errorf("falha ao declarar fila de status: %w", err)
	}

	return &StatusPublisher{
		conn:    conn,
		channel: channel,
		config:  cfg,
	}, nil
}

// PublishStatus publica o status de uma notificação
func (p *StatusPublisher) PublishStatus(status *model.MessageStatus) error {
	body, err := json.Marshal(status)
	if err != nil {
		return fmt.Errorf("falha ao serializar status: %w", err)
	}

	err = p.channel.Publish(
		"",                      // exchange
		p.config.StatusQueueName, // routing key
		false,                   // mandatory
		false,                   // immediate
		amqp.Publishing{
			ContentType: "application/json",
			Body:        body,
		},
	)

	if err != nil {
		return fmt.Errorf("falha ao publicar status: %w", err)
	}

	log.Printf("Status publicado na fila %s: %s - %s", p.config.StatusQueueName, status.Uuid, status.Status)
	return nil
}

// Close fecha as conexões
func (p *StatusPublisher) Close() error {
	if p.channel != nil {
		p.channel.Close()
	}
	if p.conn != nil {
		return p.conn.Close()
	}
	return nil
}
