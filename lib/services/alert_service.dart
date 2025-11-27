// lib/services/alert_service.dart
import 'package:chame_app/models/sensor_data.dart';

class AlertService {
  void sendEmergencySMS(SensorDataPacket data) {
    print("========================================");
    print("🚨 [SMS SENT] Gửi tin nhắn khẩn cấp!");
    print("Nội dung: Phát hiện tai nạn tại tọa độ: ${data.lat}, ${data.long}");
    print("========================================");
  }
}