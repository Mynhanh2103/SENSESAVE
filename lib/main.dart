// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chame_app/providers/mqtt.dart';
import 'package:chame_app/providers/ai_provider.dart';
import 'package:chame_app/providers/alert_provider.dart';
import 'package:chame_app/providers/vehicle_provider.dart';
import 'package:chame_app/providers/user_provider.dart'; 
import 'package:chame_app/screens/main_screen.dart';
import 'package:chame_app/widgets/emergency_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AlertProvider()),
        ChangeNotifierProvider(create: (_) => VehicleProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()), 
        ChangeNotifierProvider(create: (_) => MqttProvider()), 

        /*ChangeNotifierProxyProvider<AlertProvider, AiProvider>(
          create: (context) => AiProvider(context.read<AlertProvider>()),
          update: (context, alert, ai) => AiProvider(alert),
        ),*/
      ],
      child: const AppLifecycleManager(), 
    );
  }
}

class AppLifecycleManager extends StatefulWidget {
  const AppLifecycleManager({super.key});

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mqtt = context.read<MqttProvider>();
      final alert = context.read<AlertProvider>();
      //final ai = context.read<AiProvider>();

      alert.setMqttProvider(mqtt); 
      //mqtt.updateAiProvider(ai);   
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SENSESAVE',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const MainScreen(),
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            Consumer<AlertProvider>(
              builder: (context, alert, _) {
                if (alert.isAlerting) {
                  return EmergencyOverlay(
                    reason: alert.alertReason,
                    countdown: alert.countdown,
                    onDismiss: () {
                      alert.stopAlert(); 
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        );
      },
    );
  }
}