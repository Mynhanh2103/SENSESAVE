// lib/screens/maintenance_screen.dart
// (PHIÊN BẢN CHUẨN UX CHO NGƯỜI DÙNG PHỔ THÔNG)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chame_app/constants.dart';
import 'package:chame_app/providers/vehicle_provider.dart'; // Đã update

class MaintenanceScreen extends StatelessWidget {
    const MaintenanceScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<VehicleProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Bảo dưỡng thông minh", style: TextStyle(color: AppColors.textBlack, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TỔNG QUAN VÀ ODO
            _buildOdoHeader(vehicle.totalOdo, vehicle.oilLife, context),
            
            SizedBox(height: 30),
            Text("Đánh giá Chi tiết Bộ phận", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 15),

            // 2. DANH SÁCH BỘ PHẬN (THEO MOCKUP)
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: AppColors.commonShadow),
              child: Column(
                children: [
                 _buildStatusRow("Dầu máy", vehicle.oilStatusText, Icons.oil_barrel, vehicle.oilLife > 50),
                  Divider(height: 1),
                  _buildStatusRow("Ắc quy", vehicle.batteryStatusText, Icons.battery_charging_full, true),
                  Divider(height: 1),
                  _buildStatusRow("Lốp xe", vehicle.tireStatusText, Icons.tire_repair, vehicle.tireLife > 1000),
                  Divider(height: 1),
                  _buildStatusRow("Má phanh trước", vehicle.brakeFrontText, Icons.gpp_good, vehicle.brakeFront > 300),
                  Divider(height: 1),
                  _buildStatusRow("Má phanh sau", vehicle.brakeRearText, Icons.gpp_good, vehicle.brakeRear > 300),
                  Divider(height: 1),
                  _buildStatusRow("Dây curoa", vehicle.beltStatusText, Icons.settings_input_component, vehicle.beltLife > 1000),
                ],
              ),
            ),

            SizedBox(height: 30),
            
            // 3. ĐỐI TÁC SỬA CHỮA
            Text("Trạm dịch vụ liên kết", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 15),
            _buildServiceCenter("HEAD Honda Dũng Tiến", "1.2 km", "Voucher thay nhớt 10%", true),
            _buildServiceCenter("Yamaha Town 3/2", "3.5 km", "Kiểm tra xe miễn phí", false),
            
            // Nút Demo
            SizedBox(height: 20),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  vehicle.simulateDriving(50.0);
                },
                icon: Icon(Icons.directions_bike_outlined, color: AppColors.brandOrange),
                label: Text("Demo: Chạy thử 50km", style: TextStyle(color: AppColors.brandOrange, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- WIDGET HỖ TRỢ ---
  Widget _buildOdoHeader(double odo, double oilLife, BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.brandOrange, Colors.orangeAccent]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Tổng quãng đường", style: TextStyle(color: Colors.white70, fontSize: 16)),
          Text("${odo.toStringAsFixed(1)} km", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          Divider(color: Colors.white54),
          Row(
            children: [
              Icon(Icons.directions_bike_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text("Honda AirBlade 150", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatusRow(String part, String statusText, IconData icon, bool isSafe) {
    Color statusColor = isSafe ? Colors.green : Colors.red;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(part, style: TextStyle(fontWeight: FontWeight.w600)),
                Text(statusText, style: TextStyle(color: statusColor, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Icon(isSafe ? Icons.check_circle_outline : Icons.error_outline, color: statusColor),
        ],
      ),
    );
  }

  Widget _buildServiceCenter(String name, String dist, String promo, bool isPromoted) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isPromoted ? Border.all(color: AppColors.brandOrange, width: 2) : Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.store, color: isPromoted ? AppColors.brandOrange : AppColors.textGrey),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                if (isPromoted) Text(promo, style: TextStyle(color: AppColors.brandOrange, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Text(dist, style: TextStyle(color: AppColors.textGrey)),
        ],
      ),
    );
  }
}