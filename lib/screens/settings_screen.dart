// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:chame_app/providers/app_settings_provider.dart';
class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _controller = TextEditingController();
  String _savedPhone = "";

  @override
  void initState() {
    super.initState();
    _loadPhoneNumber();
  }

  // Tải SĐT đã lưu
  _loadPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedPhone = prefs.getString('emergency_phone') ?? 'No phone number yet';
    });
    _controller.text = prefs.getString('emergency_phone') ?? '';
  }

  // Lưu SĐT mới
  _savePhoneNumber() async {
    if (_controller.text.isEmpty) {
      print("Phone number cannot be left blank");
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('emergency_phone', _controller.text);
    setState(() {
      _savedPhone = _controller.text;
    });
    
    // Hiển thị thông báo thành công
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Emergency number saved!'), backgroundColor: Colors.green),
    );
    FocusScope.of(context).unfocus(); // Ẩn bàn phím
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Emergency Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Current emergency phone number:\n$_savedPhone',
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Enter new phone number (e.g. +84912345678)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _savePhoneNumber,
              child: Text('Saved'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            Divider(height: 40),

            Consumer<AppSettingsProvider>(
            builder: (context, settings, child) {
                return SwitchListTile(
                title: Text('Support Mode'),
                subtitle: Text('High Contrast & Large Text'),
                value: settings.isAccessibilityMode,
                onChanged: (bool value) {
                    context.read<AppSettingsProvider>().toggleAccessibility();
                },
                );
            },
            ),
          ],
        ),
      ),
    );
  }
}