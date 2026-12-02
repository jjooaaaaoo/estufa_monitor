/// Estados possíveis do ciclo de vida da conexão BLE com o nó sensor,
/// espelhando o fluxo descrito na seção 4.4 do TCC (escaneamento -> conexão
/// -> descoberta de serviços -> recebimento de notificações).
enum ConnectionStatus {
  disconnected,
  scanning,
  connecting,
  connected,
  error,
}
