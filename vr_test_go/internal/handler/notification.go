package handler

import (
	"encoding/json"
	"log"
	"net/http"
	"strings"

	"vr_test_go/internal/messaging"
	"vr_test_go/internal/model"
	"vr_test_go/internal/storage"
)

// Handler que vai orquestrar as requisições HTTP, publicações e consumos das filas
type NotificationHandler struct {
	messagePublisher *messaging.MessagePublisher
	storage          *storage.MemoryStorage
}

// Inicializa um novo handler
func NewNotificationHandler(messagePublisher *messaging.MessagePublisher, storage *storage.MemoryStorage) *NotificationHandler {
	return &NotificationHandler{
		messagePublisher: messagePublisher,
		storage:          storage,
	}
}

// Resolve as requisições POST /api/messages
func (h *NotificationHandler) HandleMessage(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Método não permitido", http.StatusMethodNotAllowed)
		return
	}

	var req model.MessageRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "JSON inválido", http.StatusBadRequest)
		return
	}

	// Validar campos obrigatórios
	if req.Uuid == "" || req.Message == "" {
		http.Error(w, "uuid e message são obrigatórios", http.StatusBadRequest)
		return
	}

	// Definir status inicial
	h.storage.SetStatus(req.Uuid, "AGUARDANDO_PROCESSAMENTO")

	// Publicar na fila
	if err := h.messagePublisher.PublishNotification(&req); err != nil {
		log.Printf("Erro ao publicar mensagem: %v", err)
		http.Error(w, "Erro interno do servidor", http.StatusInternalServerError)
		return
	}

	// Retornar resposta 202 Accepted
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusAccepted)
	
	response := map[string]string{
		"uuid":    req.Uuid,
		"status":  "AGUARDANDO_PROCESSAMENTO",
	}

	json.NewEncoder(w).Encode(response)
	log.Printf("Notificação aceita: %s", req.Uuid)
}

// Resolve as requisições GET /api/messages/status/{uuid}
func (h *NotificationHandler) HandleMessageStatus(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		http.Error(w, "Método não permitido", http.StatusMethodNotAllowed)
		return
	}

	// Extrair uuid da URL
	path := strings.TrimPrefix(r.URL.Path, "/api/messages/status/")
	if path == "" {
		http.Error(w, "uuid é obrigatório", http.StatusBadRequest)
		return
	}

	// Buscar status no storage
	status, exists := h.storage.GetStatus(path)
	if !exists {
		http.Error(w, "Mensagem não encontrada", http.StatusNotFound)
		return
	}

	// Retornar status
	w.Header().Set("Content-Type", "application/json")
	
	response := model.MessageStatusResponse{
		Uuid:   path,
		Status: status,
	}

	json.NewEncoder(w).Encode(response)
	log.Printf("Status consultado: %s - %s", path, status)
}
