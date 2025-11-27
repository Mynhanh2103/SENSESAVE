// lib/providers/mqtt_browser_impl.dart

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_browser_client.dart';

MqttClient setupMqttClient(String broker, String clientId, int port) {
  // Cấu hình cho Web (WebSocket Secure)
  // Lưu ý: Trên Web, broker phải hỗ trợ WSS (WebSocket Secure)
  final client = MqttBrowserClient('wss://$broker/mqtt', clientId);
  client.port = 8084; // Port WSS thường dùng của EMQX
  return client;
}