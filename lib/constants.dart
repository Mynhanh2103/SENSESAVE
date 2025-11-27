import 'package:flutter/material.dart';

class AppColors {
  static const Color brandOrange = Color(0xFFF05023); // Cam Đỏ chủ đạo
  static const Color brandYellow = Color(0xFFFAB914); // Vàng
  static const Color textBlack = Color(0xFF222222);
  static const Color textGrey = Color(0xFF757575);
  static const Color bgGrey = Color(0xFFF5F6FA);
  static const Color lightOrange = Color(0xFFFFF3E0); // Nền nhạt cho icon

static final List<BoxShadow> commonShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 15,
      offset: const Offset(0, 4),
    ),
  ];

  // Nếu bạn muốn dùng const ở nơi khác thì tạo thêm bản const đơn giản
  static const List<BoxShadow> simpleShadow = [
    BoxShadow(
      color: Color(0x14000000), // = black 8%
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];
}