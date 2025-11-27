// lib/providers/alert_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:chame_app/models/sensor_data.dart';
import 'package:chame_app/services/alert_service.dart'; 
import 'package:chame_app/providers/mqtt.dart'; 

class AlertProvider with ChangeNotifier {
  bool _isAlerting = false;
  bool get isAlerting => _isAlerting; 
  
  bool _isMessageSent = false; // Trạng thái đã gửi tin hay chưa
  bool get isMessageSent => _isMessageSent;

  int _countdown = 10;
  int get countdown => _countdown;    
  
  Timer? _timer;
  String _alertReason = "";
  String get alertReason => _alertReason; 
  
  MqttProvider? _mqttProvider; 
  StreamSubscription? _subscription; 
  SensorDataPacket? _lastKnownLocation;

  void setMqttProvider(MqttProvider mqtt) {
    if (_mqttProvider == mqtt) return; 
    _mqttProvider = mqtt;
    
    _subscription?.cancel();
    _subscription = _mqttProvider!.alertStream.listen((event) {
      if (!_isAlerting) {
        startAlert(event.message, event.data);
      }
    });
  }

  void startAlert(String reason, SensorDataPacket locationData) {
    if (_isAlerting) return;

    print("🚨 [APP] KÍCH HOẠT CẢNH BÁO: $reason");
    _alertReason = reason;
    _isAlerting = true; 
    _isMessageSent = false; // Reset trạng thái
    _countdown = 10;
    _lastKnownLocation = locationData; 
    
    notifyListeners();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        _countdown--;
        notifyListeners();
      } else {
        // HẾT GIỜ: Gửi tin nhắn nhưng KHÔNG tắt màn hình ngay
        _timer?.cancel();
        _performEmergencyAction();
      }
    });
  }

  void _performEmergencyAction() {
    if (!_isMessageSent) {
      print("📨 [APP] HẾT GIỜ - ĐANG GỬI SMS...");
      AlertService().sendEmergencySMS(_lastKnownLocation!); 
      _isMessageSent = true; // Đánh dấu đã gửi
      notifyListeners(); // Cập nhật UI sang màn hình xanh
    }
  }

  void stopAlert() {
    print("🛑 [APP] ĐÃ TẮT CẢNH BÁO"); 
    _isAlerting = false;
    _isMessageSent = false;
    _timer?.cancel();
    notifyListeners(); 

    _mqttProvider?.sendResetCommand(); 
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}