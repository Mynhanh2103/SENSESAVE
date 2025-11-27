// lib/providers/mqtt_server_impl.dart

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

MqttClient setupMqttClient(String broker, String clientId, int port) {
  // Cấu hình cho Android/iOS (TCP)
  final client = MqttServerClient(broker, clientId);
  client.port = 1883; // Port TCP thường
  client.useWebSocket = false;
  return client;
}