// lib/providers/mqtt.dart

import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:convert';
import 'package:chame_app/models/sensor_data.dart';
import 'package:mqtt_client/mqtt_client.dart';

// IMPORT THÔNG MINH:
// Nếu là Mobile (dart.library.io) -> Dùng file mqtt_server_impl.dart
// Nếu là Web (dart.library.html) -> Dùng file mqtt_browser_impl.dart
import 'mqtt_stub.dart'
    if (dart.library.io) 'mqtt_server_impl.dart'
    if (dart.library.html) 'mqtt_browser_impl.dart';

class AlertEvent {
  final String message;
  final SensorDataPacket data;
  AlertEvent(this.message, this.data);
}

class MqttProvider with ChangeNotifier {
  SensorDataPacket currentData = SensorDataPacket();

  final _alertController = StreamController<AlertEvent>.broadcast();
  Stream<AlertEvent> get alertStream => _alertController.stream;

  MqttClient? client;

  bool _isLocked = false;
  int _lastLabel = 0;

  final String _broker = "broker.emqx.io";
  final String _controlTopic = "chame/hcm/hub01/control";
  final String _topic = "chame/hcm/hub01/telemetry";
  
  final String _clientId =
      "flutter_client_${DateTime.now().millisecondsSinceEpoch}";

  MqttProvider() {
    connect();
  }

  void connect() async {
    if (client != null &&
        client!.connectionStatus?.state == MqttConnectionState.connected) {
      return;
    }

    // GỌI HÀM TỪ IMPORT THÔNG MINH
    // Nó sẽ tự chọn cấu hình đúng cho Android hoặc Web
    client = setupMqttClient(_broker, _clientId, 1883);

    client!.logging(on: false);
    client!.keepAlivePeriod = 60;
    client!.onConnected = _onConnected;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(_clientId)
        .startClean();

    client!.connectionMessage = connMessage;

    try {
      await client!.connect();
    } catch (e) {
      print("❌ Lỗi kết nối MQTT ($e) → Thử lại sau 5 giây...");
      client?.disconnect();
      Timer(const Duration(seconds: 5), connect);
    }
  }

  void _onConnected() {
    print(">>> MQTT Connected!");
    client!.subscribe(_topic, MqttQos.atMostOnce);

    _isLocked = true;
    _lastLabel = 0;
    Timer(const Duration(seconds: 5), () {
      _isLocked = false;
    });

    client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> messages) {
      try {
        final recMess = messages[0].payload as MqttPublishMessage;
        final String payload =
            MqttPublishPayload.bytesToStringAsString(recMess.payload.message!);

        final Map<String, dynamic> dataMap = json.decode(payload);
        currentData = SensorDataPacket.fromJson(dataMap);

        if (_isLocked) return;

        int label = 0;
        if (dataMap.containsKey("label")) {
          label = (dataMap["label"] is int) 
              ? dataMap["label"] 
              : (dataMap["label"] as double).toInt();
        }

        int flag = dataMap.containsKey("alert_flag")
            ? (dataMap["alert_flag"] ?? 0)
            : 0;

        if (label == 0 && flag == 0) {
          _lastLabel = 0;
        } else {
          if (label != _lastLabel || flag == 1) {
            _lastLabel = label;

            String? msg;
            if (flag == 1) msg = "SOS KHẨN CẤP!";
            else if (label == 1) msg = "NGÃ XE!";
            else if (label == 2) msg = "KẸT TAY!";
            else if (label == 3) msg = "VA CHẠM!";
            else if (label == 4) msg = "RUNG LẮC!";

            if (msg != null) {
              print("🔔 Cảnh báo: $msg");
              _alertController.add(AlertEvent(msg, currentData));
            }
          }
        }
        notifyListeners();
      } catch (e) {
        print("Lỗi xử lý MQTT: $e");
      }
    });
  }

  void sendResetCommand() {
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      return;
    }

    final builder = MqttClientPayloadBuilder();
    builder.addString("reset");

    client!.publishMessage(
      _controlTopic,
      MqttQos.atMostOnce,
      builder.payload!,
    );

    print("📨 Đã gửi reset");
    _isLocked = true;
    _lastLabel = 0;
    Timer(const Duration(seconds: 5), () => _isLocked = false);
  }

  @override
  void dispose() {
    _alertController.close();
    client?.disconnect();
    super.dispose();
  }
}