// lib/widgets/emergency_overlay.dart
// VERSION: FIXED OVERFLOW + DYNAMIC LEVELS + SENT MESSAGE STATE

import 'package:flutter/material.dart';

class EmergencyOverlay extends StatelessWidget {
  final VoidCallback onDismiss;
  final String reason;
  final int countdown;

  const EmergencyOverlay({
    Key? key,
    required this.onDismiss,
    this.reason = "Phát hiện sự cố",
    this.countdown = 10,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isSent = countdown <= 0;

    // Cấu hình thông số
    double impact = 1.0;    
    double situation = 2.0; 
    double tilt = 0.5;      

    String cleanReason = reason.toUpperCase();
    if (cleanReason.contains("NGÃ")) {
      impact = 1.8; situation = 3.0; tilt = 3.0;
    } else if (cleanReason.contains("VA CHẠM")) {
      impact = 3.0; situation = 3.0; tilt = 1.2;
    } else if (cleanReason.contains("KẸT TAY")) {
      impact = 0.8; situation = 2.5; tilt = 0.5;
    } else if (cleanReason.contains("RUNG LẮC")) {
      impact = 2.2; situation = 1.5; tilt = 1.0;
    } else if (cleanReason.contains("SOS")) {
      impact = 3.0; situation = 3.0; tilt = 3.0;
    }

    return Material(
      color: const Color(0xFFF05023),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
          child: Column(
            children: [
              // HEADER
              const Text(
                "SENSESAVE",
                style: TextStyle(
                  color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold,
                  letterSpacing: 2.0, decoration: TextDecoration.lineThrough, decorationColor: Colors.yellow,
                ),
              ),
              
              // Dùng Flexible thay vì cố định khoảng cách để co giãn tốt hơn
              const Spacer(flex: 1), 

              // ICON CẢNH BÁO (Thu nhỏ một chút để tiết kiệm chỗ)
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.warning_rounded, size: 120, color: Colors.amber[400]), // Giảm size từ 140 -> 120
                  const Positioned(
                    top: 25,
                    child: Text("!", style: TextStyle(fontSize: 60, color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              
              const Text(
                "긴급 상황 감지",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white), // Giảm font 30 -> 28
              ),
              
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(30)),
                child: Text(cleanReason, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),

              const SizedBox(height: 20), // Giảm khoảng cách 30 -> 20

              // KHUNG PHÂN TÍCH (FIX LỖI OVERFLOW TẠI ĐÂY)
              Expanded(
                flex: 10, // Chiếm phần lớn màn hình
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6F43),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  // BỌC NỘI DUNG TRONG SingleChildScrollView ĐỂ CUỘN NẾU TRÀN
                  child: isSent 
                    ? SingleChildScrollView(child: _buildSentMessageUI())
                    : SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // Chỉ chiếm không gian cần thiết
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "촉진 요소 (Yếu tố kích hoạt)",
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 20),
                            
                            _buildSliderRow("충격 (Va chạm)", impact),
                            _buildSliderRow("상황 (Tình huống)", situation),
                            _buildSliderRow("기울기 (Độ nghiêng)", tilt),
                          ],
                        ),
                      ),
                ),
              ),

              const SizedBox(height: 15),

              if (!isSent)
                Text("Tự động gửi tin nhắn sau: $countdown s", style: const TextStyle(color: Colors.white70, fontSize: 14)),
              
              const SizedBox(height: 10),

              Text(
                isSent 
                  ? "Tin nhắn khẩn cấp đã được gửi đi.\nNhấn nút bên dưới để tắt cảnh báo."
                  : "문제가 없을 경우, 아래 버튼을 눌러주세요.\n(Nếu không có vấn đề gì, vui lòng nhấn nút bên dưới)",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3), // Giảm font chữ hướng dẫn
              ),

              const SizedBox(height: 15),

              // NÚT BẤM
              SizedBox(
                width: double.infinity,
                height: 55, // Giảm chiều cao nút một chút 60 -> 55
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSent ? Colors.white : const Color(0xFFC62828),
                    foregroundColor: isSent ? const Color(0xFFF05023) : Colors.white,
                    elevation: 5,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: onDismiss,
                  child: Text(
                    isSent ? "ĐÓNG CẢNH BÁO" : "TÔI AN TOÀN",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              // const SizedBox(height: 10), // Bỏ bớt padding dưới cùng
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSentMessageUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 20), // Thêm khoảng cách trên để cân đối khi cuộn
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
          child: const Icon(Icons.mark_email_read_rounded, size: 60, color: Colors.white),
        ),
        const SizedBox(height: 20),
        const Text("ĐÃ GỬI SOS!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 10),
        const Text(
          "Hệ thống đã gửi tọa độ vị trí\ncủa bạn đến danh sách liên hệ khẩn cấp.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildSliderRow(String label, double level) {
    Color barColor;
    if (level <= 1.0) {
      barColor = const Color(0xFF4CAF50); 
    } else if (level <= 2.0) {
      barColor = Colors.amber;            
    } else {
      barColor = const Color(0xFFD50000); 
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
              Row(
                children: [
                  _levelText("Lv.1", level >= 0),
                  const SizedBox(width: 8),
                  _levelText("Lv.2", level > 1.0),
                  const SizedBox(width: 8),
                  _levelText("Lv.3", level > 2.0),
                ],
              )
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (level / 3.0).clamp(0.1, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: barColor.withOpacity(0.6), blurRadius: 8, offset: const Offset(0, 2))]
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _levelText(String text, bool active) {
    return Text(
      text,
      style: TextStyle(
        color: active ? Colors.white : Colors.white38,
        fontSize: 10,
        fontWeight: active ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}