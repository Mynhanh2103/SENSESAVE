// lib/providers/vehicle_provider.dart
import 'package:flutter/material.dart';   // THÊM DÒNG NÀY – BẮT BUỘC!!!
import 'package:chame_app/constants.dart';
class VehicleProvider with ChangeNotifier {
  double _totalOdo = 19820.5;
  double _oilLife = 160;        // Còn 160km nữa phải thay nhớt
  double _tireLife = 14100;     // Còn ~14.100km
  double _brakeFront = 1400;    // Còn 1400km
  double _brakeRear = 1400;
  double _beltLife = 8000;      // Dây curoa còn 8000km
  double _batteryHealth = 85;   // % tuổi thọ ắc quy

  double get totalOdo => _totalOdo;
  double get oilLife => _oilLife;
  double get tireLife => _tireLife;
  double get brakeFront => _brakeFront;
  double get brakeRear => _brakeRear;
  double get beltLife => _beltLife;
  double get batteryHealth => _batteryHealth;

  // Văn bản hiển thị
  String get oilStatusText => _oilLife > 0 
      ? "Còn thay trong ${_oilLife.toInt()} km tới" 
      : "Cần thay ngay! Quá hạn ${(-_oilLife).toInt()} km";

  String get tireStatusText => "Còn chạy được ~${(_tireLife / 1000).toInt()} nghìn km";
  String get brakeFrontText => _brakeFront > 0 ? "Thay sau ~${_brakeFront.toInt()} km" : "Cần thay ngay!";
  String get brakeRearText => _brakeRear > 0 ? "Thay sau ~${_brakeRear.toInt()} km" : "Cần thay ngay!";
  String get beltStatusText => "Thay sau ~${(_beltLife / 1000).toInt()} nghìn km nữa";
  String get batteryStatusText => "Rất khỏe. Tuổi thọ > 1 năm.";

  // Kiểm tra có cần bảo dưỡng gấp không?
  bool get hasUrgentMaintenance => _oilLife <= 0 || _brakeFront <= 0 || _brakeRear <= 0;

  void simulateDriving(double km) {
    _totalOdo += km;

    // Mỗi km đi được, giảm tuổi thọ các bộ phận (tỷ lệ thực tế)
    _oilLife -= km;                    // 1km = giảm 1km dầu
    _brakeFront -= km * 0.05;          // Phanh trước hao ~20.000km → 1km = 0.05
    _brakeRear -= km * 0.04;           // Phanh sau hao chậm hơn
    _tireLife -= km * 0.003;           // Lốp ~40.000–50.000km → 1km ≈ 0.003
    _beltLife -= km * 0.002;           // Dây curoa ~40.000km
    _batteryHealth -= km * 0.0008;      // Ắc quy giảm rất chậm

    // Giới hạn không âm
    _oilLife = _oilLife.clamp(0, double.infinity);
    _brakeFront = _brakeFront.clamp(0, double.infinity);
    _brakeRear = _brakeRear.clamp(0, double.infinity);
    _tireLife = _tireLife.clamp(0, double.infinity);
    _beltLife = _beltLife.clamp(0, double.infinity);
    _batteryHealth = _batteryHealth.clamp(0, 100);

    notifyListeners();
  }

  // Reset để test lại
  void reset() {
    _totalOdo = 19820.5;
    _oilLife = 160;
    _tireLife = 14100;
    _brakeFront = 1400;
    _brakeRear = 1400;
    _beltLife = 8000;
    _batteryHealth = 85;
    notifyListeners();
  }
}