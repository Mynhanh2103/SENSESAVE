// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:chame_app/constants.dart';
import 'package:chame_app/screens/main_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Chuyển sang màn hình chính sau 3 giây
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandOrange,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo S lớn
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.brandYellow,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)],
                  ),
                  child: Center(child: Text("S", style: TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: AppColors.brandOrange))),
                ),
                SizedBox(height: 20),
                Text("SENSESAVE", style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
                SizedBox(height: 10),
                // Đường kẻ nhịp tim
                Container(height: 2, width: 200, color: Colors.white.withOpacity(0.5)),
              ],
            ),
          ),
          Positioned(
            bottom: 50, left: 0, right: 0,
            child: Column(
              children: [
                Text("살피고, 살리자.", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Sense, Save.", style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          )
        ],
      ),
    );
  }
}