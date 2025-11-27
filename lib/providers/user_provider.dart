import 'package:flutter/material.dart';

class UserInfo {
  String name;
  int age;
  String gender; // "Nam" hoặc "Nữ"
  String phone;
  String emergencyPhone;
  String hospital;
  String medicalCondition;

  UserInfo({
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.emergencyPhone,
    required this.hospital,
    required this.medicalCondition,
  });
}

class UserProvider with ChangeNotifier {
  UserInfo _user = UserInfo(
    name: "Hong Gil-dong",
    age: 23,
    gender: "Nam",
    phone: "010-1234-5678",
    emergencyPhone: "010-8765-4321",
    hospital: "Khoa nội Mokwon\n88 Doanbuk-ro, Seo-gu, Daejeon",
    medicalCondition: "없음 (Không có)",
  );

  UserInfo get user => _user;

  void updateUser(UserInfo newUser) {
    _user = newUser;
    notifyListeners();
  }
}