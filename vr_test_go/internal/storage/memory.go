package storage

import (
	"sync"
)

// Armazena as mensagens e seus respectivos status em memória
type MemoryStorage struct {
	statusMap map[string]string
	mutex     sync.RWMutex
}

// Inicializa o storage em memória
func NewMemoryStorage() *MemoryStorage {
	return &MemoryStorage{
		statusMap: make(map[string]string),
	}
}

// Atualiza o status de uma mensagem garantindo não concorrência
func (ms *MemoryStorage) SetStatus(mensagemID, status string) {
	ms.mutex.Lock()
	defer ms.mutex.Unlock()
	ms.statusMap[mensagemID] = status
}

// Recupera o status de uma mensagem garantindo não concorrência
func (ms *MemoryStorage) GetStatus(mensagemID string) (string, bool) {
	ms.mutex.RLock()
	defer ms.mutex.RUnlock()
	status, exists := ms.statusMap[mensagemID]
	return status, exists
}
