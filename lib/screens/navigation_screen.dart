// lib/screens/navigation_screen.dart
// FIXED ICON DIRECTION + OSRM ROUTING + MANUAL PLAY

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({Key? key}) : super(key: key);

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final Color kBrandOrange = const Color(0xFFF05023);
  final Color kDarkSurface = const Color(0xFF2B2B2B);

  // --- ĐIỂM ĐI & ĐẾN ---
  final LatLng _startPoint = const LatLng(10.80164, 106.71120); // Hàng Xanh
  final LatLng _endPoint = const LatLng(10.75549, 106.65545);   // BK Lý Thường Kiệt

  List<LatLng> _routePoints = [];
  bool _isLoading = true;

  // --- VARIABLES ---
  late LatLng _currentPos;
  int _pointIndex = 0;
  Timer? _simulationTimer;
  late AnimationController _pulseCtrl;
  
  bool _isFollowing = true;      
  bool _isSimulating = false;     
  double _currentBearing = 0.0;

  String _distanceText = "-- km";
  String _instruction = "Đang tải...";
  IconData _navIcon = Icons.location_on;

  @override
  void initState() {
    super.initState();
    _currentPos = _startPoint;
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _getRealRoute();
  }

  // --- API OSRM ---
  Future<void> _getRealRoute() async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${_startPoint.longitude},${_startPoint.latitude};'
      '${_endPoint.longitude},${_endPoint.latitude}'
      '?overview=full&geometries=geojson'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final geometry = data['routes'][0]['geometry']['coordinates'] as List;
        final distance = data['routes'][0]['distance'];

        List<LatLng> points = geometry.map((e) => LatLng(e[1].toDouble(), e[0].toDouble())).toList();

        if (mounted) {
          setState(() {
            _routePoints = points;
            _isLoading = false;
            _distanceText = "${(distance / 1000).toStringAsFixed(1)} km";
            _instruction = "Nhấn ▶ để bắt đầu"; 
            _navIcon = Icons.play_circle_outline;
          });
          _mapController.move(_startPoint, 16.0);
        }
      }
    } catch (e) {
      print("Lỗi API: $e");
      if (mounted) setState(() => _instruction = "Lỗi kết nối!");
    }
  }

  // --- SIMULATION LOGIC ---
  void _startSimulation() {
    if (_routePoints.isEmpty) return;
    _simulationTimer?.cancel();

    setState(() {
      _instruction = "Đi thẳng theo lộ trình";
      _navIcon = Icons.navigation;
    });

    _simulationTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!_isSimulating) {
        timer.cancel();
        return;
      }

      if (_pointIndex >= _routePoints.length - 1) {
        timer.cancel();
        setState(() {
          _instruction = "Đã đến Đại học Bách Khoa";
          _distanceText = "0 m";
          _isSimulating = false;
          _navIcon = Icons.flag;
        });
        return;
      }

      setState(() {
        _pointIndex++;
        _currentPos = _routePoints[_pointIndex];
        
        // Tính góc xoay bearing
        if (_pointIndex < _routePoints.length - 1) {
          _currentBearing = _calculateBearing(_currentPos, _routePoints[_pointIndex + 1]);
        }
        
        // Cập nhật khoảng cách demo
        if (_pointIndex % 20 == 0) { 
           double remainingPct = 1.0 - (_pointIndex / _routePoints.length);
           double initialDist = 5.0;
           _distanceText = "${(initialDist * remainingPct).toStringAsFixed(1)} km";
        }

        // Di chuyển map và XOAY map theo hướng xe
        if (_isFollowing) {
          _mapController.moveAndRotate(_currentPos, 17.5, -_currentBearing);
        }
      });
    });
  }

  void _toggleSimulation() {
    setState(() {
      _isSimulating = !_isSimulating;
    });

    if (_isSimulating) {
      _startSimulation(); 
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("▶️ Bắt đầu di chuyển"), duration: Duration(milliseconds: 500))
      );
    } else {
      _simulationTimer?.cancel();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⏸️ Đã tạm dừng"), duration: Duration(milliseconds: 500))
      );
    }
  }

  double _calculateBearing(LatLng start, LatLng end) {
    var lat1 = start.latitude * (math.pi / 180.0);
    var lon1 = start.longitude * (math.pi / 180.0);
    var lat2 = end.latitude * (math.pi / 180.0);
    var lon2 = end.longitude * (math.pi / 180.0);
    var dLon = lon2 - lon1;
    var y = math.sin(dLon) * math.cos(lat2);
    var x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    var brng = math.atan2(y, x);
    return (brng * 180.0 / math.pi + 360.0) % 360.0;
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _pulseCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. MAP LAYER
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _startPoint,
              initialZoom: 16.0,
              initialRotation: 0,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture) setState(() => _isFollowing = false);
              },
            ),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
              
              if (!_isLoading && _routePoints.isNotEmpty)
                PolylineLayer(polylines: [
                  Polyline(points: _routePoints, color: Colors.blueAccent.withOpacity(0.3), strokeWidth: 14.0),
                  Polyline(points: _routePoints, color: const Color(0xFF4285F4), strokeWidth: 7.0),
                ]),

              MarkerLayer(markers: [
                // ĐÍCH ĐẾN
                Marker(
                  point: _endPoint,
                  width: 60, height: 60,
                  child: const Column(
                    children: [
                      Icon(Icons.location_on, color: Colors.redAccent, size: 40),
                      Text("Đích", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.red)),
                    ],
                  ),
                ),
                
                // XE CỦA BẠN
                Marker(
                  point: _currentPos,
                  width: 100, height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Hiệu ứng Radar (Pulse) chỉ hiện khi xe chạy
                      if (_isSimulating) 
                        ScaleTransition(
                          scale: Tween(begin: 1.0, end: 2.0).animate(_pulseCtrl),
                          child: FadeTransition(
                            opacity: Tween(begin: 0.5, end: 0.0).animate(_pulseCtrl),
                            child: Container(decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.blue.withOpacity(0.3))),
                          ),
                        ),
                      
                      // MŨI TÊN ĐIỀU HƯỚNG (ĐÃ CHỈNH SỬA GÓC XOAY)
                      Transform.rotate(
                        // Icons.navigation mặc định chỉ hướng 45 độ (Đông Bắc).
                        // Ta xoay ngược lại 45 độ (-pi/4) để nó chỉ thẳng lên trên (Hướng Bắc/Trước mặt)
                        angle: -math.pi / 4, 
                        child: Container(
                          width: 46, height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle, color: Colors.white,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
                          ),
                          child: Center(
                            child: Icon(Icons.navigation, color: Colors.blue[700], size: 30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ],
          ),

          // LOADING
          if (_isLoading)
            const Center(child: Card(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))),

          // 2. HEADER INFO
          Positioned(
            top: 50, left: 15, right: 15,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(15),
              color: kDarkSurface,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  children: [
                    Icon(_navIcon, color: _isSimulating ? Colors.white : Colors.orange, size: 36),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_distanceText, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                          Text(_instruction, style: const TextStyle(color: Colors.white70, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),

          // 3. CONTROL BUTTONS
          Positioned(
            bottom: 120, right: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton(
                  heroTag: "btnPlayPause",
                  backgroundColor: _isSimulating ? Colors.amber[700] : Colors.green,
                  child: Icon(_isSimulating ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 35),
                  onPressed: _toggleSimulation,
                ),
                const SizedBox(height: 15),
                FloatingActionButton(
                  heroTag: "btnRecenter",
                  backgroundColor: Colors.white,
                  child: Icon(Icons.my_location, color: _isFollowing ? Colors.blue : Colors.grey),
                  onPressed: () {
                    setState(() => _isFollowing = true);
                    _mapController.moveAndRotate(_currentPos, 17.5, -_currentBearing);
                  },
                ),
              ],
            ),
          ),

          // 4. BOTTOM BAR
          Positioned(
            bottom: 30, left: 15, right: 15,
            child: Material(
              elevation: 10,
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
              child: Container(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Dự kiến: 15 phút", style: TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("Đường thoáng", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text("Thoát"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[50],
                        foregroundColor: Colors.red,
                        elevation: 0,
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}