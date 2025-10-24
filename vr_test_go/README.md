# API Go com RabbitMQ - Sistema de Notificações Assíncronas

Este projeto implementa uma API em Go que recebe requisições HTTP, publica mensagens no RabbitMQ para processamento assíncrono e retorna o status do processamento.

## 📁 Estrutura do Projeto

```
vr_test_go/
├── cmd/
│   └── api/
│       └── main.go              # Ponto de entrada da aplicação
├── internal/
│   ├── config/
│   │   └── config.go            # Configurações (RabbitMQ, porta, etc)
│   ├── handler/
│   │   └── notification.go      # Handler HTTP para /api/notificar
│   ├── messaging/
│   │   ├── message_consumer.go   # Consumo e processamento de mensagens
│   │   ├── message_publisher.go # Publicação de mensagens no RabbitMQ
│   │   ├── status_consumer.go    # Consumo de mensagens de status
│   │   └── status_publisher.go  # Publicação de status no RabbitMQ
│   ├── model/
│   │   └── message.go           # Structs (MessageRequest, MessageStatusResponse, MessageStatus)
│   └── storage/
│       └── memory.go            # Armazenamento em memória (map) dos status
├── go.mod
├── go.sum
├── README.md
└── docker-compose.yml           # RabbitMQ local (opcional)
```

## 🚀 Pré-requisitos

- **Docker** e **Docker Compose**
- **Go 1.25+** (apenas para desenvolvimento local)

## ⚙️ Configuração

### Variáveis de Ambiente

O projeto usa variáveis de ambiente para configuração. Copie o arquivo de exemplo:

```bash
cp env.example .env
```

Edite o arquivo `.env` conforme necessário:

```bash
# Configurações do RabbitMQ
RABBITMQ_USER=admin
RABBITMQ_PASS=admin123
RABBITMQ_VHOST=/
RABBITMQ_URL=amqp://admin:admin123@rabbitmq:5672/

# Configurações da API
PORT=8080
QUEUE_NAME=fila.notificacao.entrada.joao
STATUS_QUEUE_NAME=fila.notificacao.status.joao
```

## 🏃‍♂️ Como Executar

### Opção 1: Docker (Recomendado)

```bash
# Subir todos os serviços
docker-compose up -d

# Ver logs
docker-compose logs -f api

# Parar serviços
docker-compose down
```

### Opção 2: Desenvolvimento Local

```bash
# Instalar dependências
go mod tidy

# Executar a aplicação
go run cmd/api/main.go
```

A API estará disponível em: `http://localhost:8080`

### Opção 3: Apenas RabbitMQ com Docker

```bash
# Subir apenas o RabbitMQ
docker-compose up -d rabbitmq

# Executar API localmente
go run cmd/api/main.go
```

## 📡 Endpoints

### POST /api/messages

Envia uma notificação para processamento assíncrono.

**Request:**
```json
{
  "uuid": "123e4567-e89b-12d3-a456-426614174000",
  "message": "Esta é uma mensagem de teste"
}
```

**Response (202 Accepted):**
```json
{
  "uuid": "123e4567-e89b-12d3-a456-426614174000",
  "status": "AGUARDANDO_PROCESSAMENTO"
}
```

### GET /api/messages/status/{uuid}

Consulta o status de uma notificação.

**Response:**
```json
{
  "uuid": "123e4567-e89b-12d3-a456-426614174000",
  "status": "PROCESSADO_SUCESSO"
}
```

**Status Possíveis:**
- `AGUARDANDO_PROCESSAMENTO` - Mensagem recebida, aguardando processamento
- `PROCESSADO_SUCESSO` - Mensagem processada com sucesso
- `FALHA_PROCESSAMENTO` - Erro no processamento da mensagem

### GET /health

Verifica a saúde da aplicação.

**Response:**
```json
{
  "status": "ok",
  "message": "API funcionando corretamente"
}
```

## 🧪 Exemplos de Uso

### Enviar Notificação

```bash
curl -X POST http://localhost:8082/api/messages \
  -H "Content-Type: application/json" \
  -d '{
    "uuid": "123e4567-e89b-12d3-a456-426614174000",
    "message": "Mensagem de teste"
  }'
```

### Consultar Status

```bash
curl http://localhost:8082/api/messages/status/123e4567-e89b-12d3-a456-426614174000
```

## 🔄 Fluxo de Funcionamento

1. **Cliente** envia POST para `/api/messages`
2. **API** valida os dados e salva status inicial
3. **API** publica mensagem na fila `fila.notificacao.entrada.joao`
4. **API** retorna HTTP 202 Accepted
5. **MessageConsumer** processa mensagem (1-2 segundos)
6. **MessageConsumer** atualiza status no storage
7. **MessageConsumer** publica status na fila `fila.notificacao.status.joao`
8. **Cliente** consulta status via GET `/api/messages/status/{uuid}`

## 🐳 Docker

### Serviços Disponíveis

- **API Go**: `http://localhost:8080`
- **RabbitMQ Management**: `http://localhost:15672` (admin/admin123)

### Comandos Úteis

```bash
# Subir todos os serviços
docker-compose up -d

# Ver logs da API
docker-compose logs -f api

# Ver logs do RabbitMQ
docker-compose logs -f rabbitmq

# Parar todos os serviços
docker-compose down

# Rebuild da API
docker-compose up --build api

# Acessar container da API
docker-compose exec api sh
```

## 📊 Monitoramento

- **Logs**: A aplicação gera logs detalhados de todas as operações
- **Health Check**: Endpoint `/health` para verificar status da API
- **RabbitMQ Management**: Interface web em `http://localhost:15672` (admin/admin123)
- **Docker Logs**: `docker-compose logs -f` para acompanhar logs em tempo real

## 🔧 Características Técnicas

- **Concorrência**: Goroutines para consumer, mutex para storage
- **Tratamento de Erros**: defer-recover em pontos críticos
- **Simplicidade**: HTTP nativo, sem frameworks pesados
- **Thread-Safe**: Storage em memória com sync.RWMutex
- **Graceful Shutdown**: Encerramento controlado da aplicação
- **CORS**: Suporte completo a Cross-Origin Resource Sharing

## 📝 Observações

- **Armazenamento**: Status mantido em memória (não persiste entre reinicializações)
- **Processamento**: Simulado com delay de 1-2 segundos
- **Taxa de Sucesso**: 90% sucesso, 10% falha (simulado)
- **Filas**: Nomes personalizáveis via variáveis de ambiente
- **Docker**: Ambiente completamente containerizado com RabbitMQ local
- **Variáveis de Ambiente**: Configuração via arquivo `.env` (copie de `env.example`)

## 🚨 Tratamento de Erros

- Validação de campos obrigatórios
- Conexão RabbitMQ com retry automático
- Logs detalhados para debugging
- Graceful shutdown com timeout
- Rejeição de mensagens com erro

## 📈 Próximos Passos

- [ ] Persistência em banco de dados
- [ ] Métricas e monitoramento
- [ ] Testes unitários
- [ ] Configuração via arquivo
- [ ] Rate limiting
- [ ] Autenticação/autorização
