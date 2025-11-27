// lib/providers/mqtt_stub.dart

import 'package:mqtt_client/mqtt_client.dart';

// Hàm mẫu, sẽ bị ghi đè bởi file server hoặc browser
MqttClient setupMqttClient(String broker, String clientId, int port) {
  throw UnsupportedError('Cannot create a client without dart:html or dart:io');
}