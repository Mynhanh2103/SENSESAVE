import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:chame_app/models/sensor_data.dart';

class BleSensorProvider with ChangeNotifier {
  bool isConnected = false;
  bool isSimulating = false; // Cờ báo đang giả lập
  String status = "Chưa kết nối";
  
  BluetoothDevice? _device;
  StreamSubscription? _dataSub;
  Timer? _simTimer; // Timer để sinh dữ liệu giả

  SensorDataPacket currentData = SensorDataPacket();
  
  // Logic tai nạn
  bool _potentialCrash = false;
  DateTime? _crashTimestamp;

  // === 1. CHẾ ĐỘ GIẢ LẬP (SIMULATION MODE) ===
  void toggleSimulation() {
    if (isSimulating) {
      stopSimulation();
    } else {
      startSimulation();
    }
  }

  void startSimulation() {
    isSimulating = true;
    status = "Đang chạy GIẢ LẬP...";
    notifyListeners();

    // Tạo dữ liệu giả mỗi 100ms (10Hz)
    int counter = 0;
    _simTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      counter++;
      
      // Mặc định: Bình thường (Rung nhẹ)
      double ax = 0.5 + Random().nextDouble() * 0.2;
      double ay = 0.2 + Random().nextDouble() * 0.1;
      double az = 9.8 + Random().nextDouble() * 0.2;
      double roll = 0.0; 
      
      // Kịch bản: Sau 5 giây (counter > 50), giả lập NGÃ XE
      if (counter > 50 && counter < 80) {
        status = "Sim: MÔ PHỎNG NGÃ XE!";
        ax = 5.0; // Va đập mạnh (>3.5g)
        az = 2.0;
        roll = 75.0; // Nghiêng > 60 độ
      } else if (counter >= 80) {
        counter = 0; // Reset lại từ đầu
        status = "Đang chạy GIẢ LẬP...";
      }

      // Cập nhật dữ liệu
      currentData = SensorDataPacket(
        accelX: ax, accelY: ay, accelZ: az,
        gyroX: roll, gyroY: 0, gyroZ: 0,
        // Các chỉ số khác giữ nguyên
        trafficDensity: currentData.trafficDensity,
        pm25: currentData.pm25,
      );

      // Chạy thuật toán phát hiện tai nạn
      _checkAccidentLogic();
      notifyListeners();
    });
  }

  void stopSimulation() {
    isSimulating = false;
    _simTimer?.cancel();
    status = "Đã dừng giả lập";
    notifyListeners();
  }

  // === 2. LOGIC BLUETOOTH THẬT (Giữ nguyên) ===
  final String SERVICE_UUID = "ffe0";
  final String CHAR_UUID = "ffe1";

  void startScan() async {
    if (isSimulating) stopSimulation(); // Tắt giả lập nếu quét thật
    status = "Đang quét WitMotion...";
    notifyListeners();

    await FlutterBluePlus.startScan(timeout: Duration(seconds: 5));
    FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult r in results) {
        if (r.device.platformName.contains("WT901") || r.device.platformName.contains("Wit")) {
          FlutterBluePlus.stopScan();
          connectToDevice(r.device);
          break;
        }
      }
    });
  }

  void connectToDevice(BluetoothDevice device) async {
    // ... (Code kết nối giữ nguyên như cũ)
    // ...
  }

  void _onDataReceived(List<int> value) {
    // ... (Code giải mã giữ nguyên như cũ)
    // ...
    _checkAccidentLogic();
    notifyListeners();
  }

  // === 3. THUẬT TOÁN PHÁT HIỆN TAI NẠN ===
  void _checkAccidentLogic() {
    // Tính G-Force tổng hợp
    double gForce = sqrt(pow(currentData.accelX, 2) + pow(currentData.accelY, 2) + pow(currentData.accelZ, 2));
    
    // Bước 1: Phát hiện Va đập (Shock)
    if (gForce > 4.0 && !_potentialCrash) {
      _potentialCrash = true;
      _crashTimestamp = DateTime.now();
      print("⚠️ [AI] Phát hiện Va đập mạnh: ${gForce.toStringAsFixed(1)}g");
    }

    // Bước 2: Kiểm tra Góc nghiêng (Tilt) sau va đập
    if (_potentialCrash && _crashTimestamp != null) {
      final timeDiff = DateTime.now().difference(_crashTimestamp!).inSeconds;
      
      if (timeDiff <= 3) { 
        // Nếu trong 3s mà xe nghiêng > 60 độ -> CHẮC CHẮN TAI NẠN
        if (currentData.gyroX.abs() > 60.0) {
           status = "🚨 PHÁT HIỆN TAI NẠN! GỬI SOS...";
           _potentialCrash = false; // Reset để không báo lặp
        }
      } else {
        // Hết 3s mà xe vẫn thẳng -> Chỉ là xóc ổ gà -> Hủy
        _potentialCrash = false;
        if (!isSimulating) status = "Đã kết nối (Ổn định)";
      }
    }
  }
}