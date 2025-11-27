// lib/providers/ai_provider.dart (PHIÊN BẢN ĐÃ FIX LỖI POPUP SỚM)
/*
import 'package:flutter/foundation.dart';
import 'package:chame_app/models/sensor_data.dart';
import 'package:chame_app/providers/alert_provider.dart';

class AiProvider with ChangeNotifier {
  String aiStatus = "AI ĐÃ BỊ TẮT";
  final AlertProvider _alertProvider;

  // Thời điểm app khởi động để khóa AI trong vài giây đầu
  final DateTime _startupTime = DateTime.now();

  // Khi reset từ MQTT → ta khóa AI thêm 6 giây
  DateTime _lastResetTime = DateTime.now().subtract(const Duration(seconds: 10));

  dynamic _interpreter;
  bool _isModelLoaded = false;

  AiProvider(this._alertProvider) {
    if (!kIsWeb) {
      _loadModel();
    } else {
      aiStatus = "AN TOÀN (WEB MODE)";
    }
  }

  // Để MQTT báo rằng reset vừa xảy ra
  void notifyReset() {
    _lastResetTime = DateTime.now();
  }

  void _loadModel() async {
    // Code model… (bỏ trống như bản bạn gửi)
    notifyListeners();
  }

  void onNewData(SensorDataPacket data) {
    /*// === 🔥 CHẶN AI TRONG 6 GIÂY ĐẦU APP CHẠY ===
    if (DateTime.now().difference(_startupTime).inSeconds < 6) {
      // Không xử lý AI lúc này
      aiStatus = "AI ĐANG KHỞI ĐỘNG...";
      return;
    }

    // === 🔥 CHẶN AI 6 GIÂY SAU RESET ===
    if (DateTime.now().difference(_lastResetTime).inSeconds < 6) {
      aiStatus = "AI TẠM NGỪNG SAU RESET...";
      return;
    }

    // === LOGIC AI DÀNH CHO WEB (RULE-BASED) ===
    if (kIsWeb) {
      // 1. Fall detection
      if (data.accelZ.abs() < 2.0 ||
          (data.accelX.abs() < 0.5 &&
              data.accelY.abs() < 0.5 &&
              data.accelZ.abs() < 0.5)) {
        if (data.gyroY.abs() > 10.0 || data.accelZ < 3.0) {
          _triggerAlert("PHÁT HIỆN NGÃ!", "AI: Fall Detected!", data);
          return;
        }
      }

      // 2. Hand Stick
      if (data.accelX.abs() > 3.5 || data.accelY.abs() > 3.0) {
        _triggerAlert("KẸT TAY!", "AI: Hand Stuck!", data);
        return;
      }

      // 3. Collision
      if (data.accelX.abs() > 12.0 || data.accelZ.abs() > 12.0) {
        _triggerAlert("VA CHẠM MẠNH!", "AI: Collision!", data);
        return;
      }

      aiStatus = "AN TOÀN";
      notifyListeners();*/
      return;
    }

    // === LOGIC AI CHO MOBILE (TFLITE) — giữ nguyên ===
  }

  void _triggerAlert(String status, String msg, SensorDataPacket data) {
    aiStatus = status;

    // 🔥 Không bắn alert nếu đã alerting
    if (!_alertProvider.isAlerting) {
      _alertProvider.startAlert(msg, data);
    }

    notifyListeners();
  }
}*/
