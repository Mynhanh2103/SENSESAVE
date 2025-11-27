// lib/models/sensor_data.dart
class SensorDataPacket {
  final double lat;
  final double long;
  final double accelX, accelY, accelZ;
  final double gyroX, gyroY, gyroZ;
  
  // Dữ liệu Môi trường (Nâng cấp)
  final double pm1;
  final double pm25;
  final double pm10;
  final double temp;
  final double co;
  final double o3;
  final double so2;
  final double no2;
  final double humidity;
  final double uvIndex;

  // Dữ liệu Y tế
  final double heartRate;
  final double spO2;
  final String bloodPressure;

  // Dữ liệu Giao thông
  final int motorbikes;
  final int pedestrians;
  final double trafficDensity;

  // Cờ báo động
  final int alert_flag;

  SensorDataPacket({
    this.lat = 0, this.long = 0,
    this.accelX = 0, this.accelY = 0, this.accelZ = 0,
    this.gyroX = 0, this.gyroY = 0, this.gyroZ = 0,
    this.pm1 = 0, this.pm25 = 0, this.pm10 = 0,
    this.temp = 0, this.co = 0, this.o3 = 0, this.so2 = 0, this.no2 = 0,
    this.humidity = 0, this.uvIndex = 0,
    this.heartRate = 0, this.spO2 = 0, this.bloodPressure = "---/--",
    this.motorbikes = 0, this.pedestrians = 0, this.trafficDensity = 0,
    this.alert_flag = 0,
  });

  factory SensorDataPacket.fromJson(Map<String, dynamic> json) {
    return SensorDataPacket(
      lat: json['lat']?.toDouble() ?? 0.0,
      long: json['long']?.toDouble() ?? 0.0,
      accelX: json['accelX']?.toDouble() ?? 0.0,
      accelY: json['accelY']?.toDouble() ?? 0.0,
      accelZ: json['accelZ']?.toDouble() ?? 0.0,
      gyroX: json['gyroX']?.toDouble() ?? 0.0,
      gyroY: json['gyroY']?.toDouble() ?? 0.0,
      gyroZ: json['gyroZ']?.toDouble() ?? 0.0,
      
      pm1: json['pm1']?.toDouble() ?? 0.0,
      pm25: json['pm25']?.toDouble() ?? 0.0,
      pm10: json['pm10']?.toDouble() ?? 0.0,
      temp: json['temp']?.toDouble() ?? 0.0,
      co: json['co']?.toDouble() ?? 0.0,
      o3: json['o3']?.toDouble() ?? 0.0,
      so2: json['so2']?.toDouble() ?? 0.0,
      no2: json['no2']?.toDouble() ?? 0.0,
      humidity: json['humidity']?.toDouble() ?? 0.0,
      uvIndex: json['uvIndex']?.toDouble() ?? 0.0,
      
      heartRate: json['heartRate']?.toDouble() ?? 0.0,
      spO2: json['spO2']?.toDouble() ?? 0.0,
      bloodPressure: json['bloodPressure']?.toString() ?? "---/--",
      
      motorbikes: json['motorbikes']?.toInt() ?? 0,
      pedestrians: json['pedestrians']?.toInt() ?? 0,
      trafficDensity: json['trafficDensity']?.toDouble() ?? 0.0,

      alert_flag: json['alert_flag']?.toInt() ?? 0,
    );
  }
}