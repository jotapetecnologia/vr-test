package model

// Body da request que cadastra uma mensagem
type MessageRequest struct {
	Uuid       string `json:"uuid" binding:"required"`
	Message string `json:"message" binding:"required"`
}

// Dados da resposta do request que consulta o status de uma mensagem
type MessageStatusResponse struct {
	Uuid string `json:"uuid"`
	Status     string `json:"status"`
}

// Status de uma mensagem durante processamento entre as filas
type MessageStatus struct {
	Uuid string `json:"uuid"`
	Status     string `json:"status"`
}
