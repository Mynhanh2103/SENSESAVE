// lib/screens/profile_screen.dart
// FIXED: OVERFLOW ERROR IN MAINTENANCE ROW

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:chame_app/providers/user_provider.dart';
import 'package:chame_app/providers/vehicle_provider.dart';
import 'package:chame_app/screens/maintenance_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Dữ liệu giả lập
  double _lastMaintenanceOdo = 19000.0; 
  DateTime _lastMaintenanceDate = DateTime.now().subtract(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final vehicle = context.watch<VehicleProvider>();

    // Logic kiểm tra
    double distDiff = vehicle.totalOdo - _lastMaintenanceOdo;
    int daysDiff = DateTime.now().difference(_lastMaintenanceDate).inDays;
    bool isMaintenanceOverdue = distDiff > 1000 || daysDiff > 180;
    String displayDate = DateFormat('yyyy/MM/dd').format(_lastMaintenanceDate);

    return Scaffold(
      backgroundColor: const Color(0xFFFF6B00),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png', // Thay đường dẫn ảnh của bạn vào đây
              height: 24, // Chiều cao logo
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(); // Nếu lỗi ảnh thì ẩn đi, không vỡ layout
              },
            ),
            const Text("개인 프로필 (Hồ sơ)", style: TextStyle(color: Color(0xFFFF6B00), fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [IconButton(icon: const Icon(Icons.menu, color: Color(0xFFFF6B00), size: 30), onPressed: () {})],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          children: [
            _buildWhiteCard(
              icon: Icons.person,
              title: "개인 프로필",
              subtitle: "Hồ sơ cá nhân",
              onEdit: () => _showEditProfileDialog(context),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: const Color(0xFFFFE0B2),
                        child: const Icon(Icons.person, size: 40, color: Color(0xFFFF6B00)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name.split("(").first.trim(),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text("${user.age}세 (Tuổi) / ${user.gender}", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildRow(Icons.phone, "개인 연락처", "SĐT cá nhân", user.phone),
                  _buildRow(Icons.home, "비상 연락처", "SĐT khẩn cấp", user.emergencyPhone, valueColor: Colors.redAccent),
                  _buildRow(Icons.local_hospital, "자주 방문하는 병원", "Bệnh viện thường đến", user.hospital.replaceAll("\n", ", ")),
                  _buildRow(Icons.favorite, "기저질환 여부", "Bệnh nền", 
                    user.medicalCondition.contains("없음") || user.medicalCondition.contains("Không") ? "없음 (Không)" : "있음 (Có)",
                    valueColor: user.medicalCondition.contains("없음") || user.medicalCondition.contains("Không") ? Colors.green : Colors.orange),
                  _buildRow(Icons.watch_later_outlined, "웨어러블 기기 연동", "Thiết bị đeo", "스마트 워치 (Smart Watch)", valueColor: Colors.blue),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _buildWhiteCard(
              icon: Icons.motorcycle,
              title: "개인 모빌리티 프로필",
              subtitle: "Hồ sơ xe cá nhân",
              onEdit: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MaintenanceScreen())),
              editIcon: Icons.settings,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: const Color(0xFFFFE0B2),
                        child: const Icon(Icons.motorcycle, size: 40, color: Color(0xFFFF6B00)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("혼다 에어블레이드 150", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                            Text("Honda AirBlade 150 (오토바이)", style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildRow(Icons.calendar_today, "구매 일자", "Ngày mua", "2023/11/17"),
                  
                  // --- DÒNG SỬA LỖI ---
                  _buildMaintenanceRow(isOverdue: isMaintenanceOverdue, date: displayDate),

                  _buildRow(Icons.speed, "총 주행거리", "Tổng quãng đường", "${vehicle.totalOdo.toStringAsFixed(0)} km"),
                  _buildRow(Icons.battery_charging_full, "배터리 상태", "Tình trạng ắc quy", "양호 (Tốt) • ${vehicle.batteryHealth.toInt()}%"),
                  _buildRow(Icons.security, "보험 가입 여부", "Bảo hiểm", "Bảo Việt • 만료 (Hết hạn) 30/12/2025"),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceRow({required bool isOverdue, required String date}) {
    if (!isOverdue) {
      return _buildRow(Icons.calendar_today, "최근 점검일", "Lần bảo dưỡng gần nhất", date);
    }

    // Giao diện CẢNH BÁO (Giống trong ảnh)
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE), // Màu hồng nhạt (Red 50) giống ảnh
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.3)), // Viền đỏ nhẹ
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Icon Cảnh báo (Có hiệu ứng Pulse thu hút sự chú ý)
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white, // Nền trắng để icon đỏ nổi bật
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_rounded, color: Colors.red, size: 28),
            ),
          ),
          
          const SizedBox(width: 16),

          // 2. Nội dung Text ở giữa
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge CẦN BẢO DƯỠNG (Nền đỏ chữ trắng)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    "CẦN BẢO DƯỠNG",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                
                // Dòng mô tả nhỏ
                Text(
                  "Lần bảo dưỡng gần nhất",
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
                
                // Ngày tháng (Màu đỏ đậm)
                const SizedBox(height: 2),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD32F2F), // Đỏ đậm
                  ),
                ),
              ],
            ),
          ),

          // 3. Nút Đặt lịch (Bên phải)
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MaintenanceScreen())),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F), // Màu đỏ đậm
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20), // Bo tròn hình viên thuốc
              ),
              elevation: 2,
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 Text("예약", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                 Text("(Đặt lịch)", style: TextStyle(fontSize: 9)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Các widget khác giữ nguyên
  Widget _buildWhiteCard({required IconData icon, required String title, required String subtitle, required Widget child, required VoidCallback onEdit, IconData editIcon = Icons.edit}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: const Color(0xFFFFF3E0), child: Icon(icon, color: const Color(0xFFFF6B00), size: 26)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              )),
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFFFFF3E0), shape: BoxShape.circle),
                  child: Icon(editIcon, color: const Color(0xFFFF6B00), size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildRow(IconData icon, String kr, String vn, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: const Color(0xFFFF6B00)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kr, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                Text(vn, style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor ?? Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final userProvider = context.read<UserProvider>();
    final current = userProvider.user;

    final nameCtrl = TextEditingController(text: current.name.split(" (").first);
    final ageCtrl = TextEditingController(text: current.age.toString());
    final phoneCtrl = TextEditingController(text: current.phone);
    final emergencyCtrl = TextEditingController(text: current.emergencyPhone);
    final hospitalCtrl = TextEditingController(text: current.hospital.replaceAll("\n", ", "));
    final conditionCtrl = TextEditingController(text: current.medicalCondition.split(" (").first);
    String gender = current.gender;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Chỉnh sửa hồ sơ", style: TextStyle(color: Color(0xFFFF6B00), fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "성명 (Họ tên)", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "나이 (Tuổi)", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: gender,
              items: ["Nam", "Nữ"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => gender = v!,
              decoration: const InputDecoration(labelText: "성별 (Giới tính)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "연락처 (SĐT cá nhân)", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: emergencyCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "비상 연락처 (SĐT khẩn cấp)", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: hospitalCtrl, decoration: const InputDecoration(labelText: "병원 (Bệnh viện)", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: conditionCtrl, decoration: const InputDecoration(labelText: "기저질환 (Bệnh nền)", border: OutlineInputBorder())),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("취소 (Hủy)")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B00)),
            onPressed: () {
              userProvider.updateUser(UserInfo(
                name: nameCtrl.text.trim().isEmpty ? current.name : nameCtrl.text.trim(),
                age: int.tryParse(ageCtrl.text) ?? current.age,
                gender: gender,
                phone: phoneCtrl.text.trim(),
                emergencyPhone: emergencyCtrl.text.trim(),
                hospital: hospitalCtrl.text.trim().replaceAll(", ", "\n"),
                medicalCondition: conditionCtrl.text.trim().isEmpty ? "없음 (Không có)" : conditionCtrl.text.trim(),
              ));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã cập nhật hồ sơ!")));
            },
            child: const Text("저장 (Lưu)", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}