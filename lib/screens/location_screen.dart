// lib/screens/location_screen.dart
// FINAL VERSION 2.0 – TÌM KIẾM ĐỊA ĐIỂM THẬT (NOMINATIM API)

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:chame_app/constants.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http; // Cần thêm package này: flutter pub add http

class LocationScreen extends StatefulWidget {
  const LocationScreen({Key? key}) : super(key: key);

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  FollowOnLocationUpdate _followOnLocationUpdate = FollowOnLocationUpdate.never;
  Stream<LocationMarkerPosition?>? _positionStream;
  LatLng? _currentPosition;
  final MapController _mapController = MapController();
  
  // --- BIẾN CHO TÌM KIẾM ---
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  // --- 1. LOGIC ĐỊNH VỊ (GIỮ NGUYÊN) ---
  Future<void> _startLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // Chỉ cập nhật nếu chưa có vị trí (để tránh giật khi đang tìm kiếm)
      if (_currentPosition == null) {
        setState(() {
          _currentPosition = LatLng(position.latitude, position.longitude);
        });
        _mapController.move(_currentPosition!, 17.5);
      }

      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).map((pos) => LocationMarkerPosition(
        latitude: pos.latitude,
        longitude: pos.longitude,
        accuracy: pos.accuracy,
      ));

      setState(() {
        _followOnLocationUpdate = FollowOnLocationUpdate.always;
      });
    } catch (e) {
      print("Lỗi GPS: $e");
    }
  }

  // --- 2. LOGIC TÌM KIẾM ĐỊA ĐIỂM (MỚI) ---
  Future<void> _performSearch() async {
    String query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isSearching = true;
      _followOnLocationUpdate = FollowOnLocationUpdate.never; // Tắt follow để tự do di chuyển
    });
    _searchFocusNode.unfocus(); // Ẩn bàn phím

    try {
      // Gọi API miễn phí của OpenStreetMap (Nominatim)
      // Lưu ý: Cần User-Agent để không bị chặn
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1&addressdetails=1');
      
      final response = await http.get(url, headers: {
        'User-Agent': 'ChameApp/1.0 (flutter_project)', 
      });

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]['lat']);
          final lon = double.parse(data[0]['lon']);
          final displayName = data[0]['display_name'];

          // Di chuyển bản đồ đến nơi tìm thấy
          _mapController.move(LatLng(lat, lon), 16.0);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Đã tìm thấy: ${displayName.split(',')[0]}"),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Không tìm thấy địa điểm này!"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi tìm kiếm: $e")),
      );
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Cho phép map tràn màn hình, kể cả status bar
      body: Stack(
        children: [
          // --- LỚP 1: BẢN ĐỒ ---
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition ?? const LatLng(10.7769, 106.7009), // Mặc định HCM
              initialZoom: 17.0,
              onTap: (_, __) {
                // Chạm vào bản đồ thì ẩn bàn phím & tắt follow
                _searchFocusNode.unfocus();
                setState(() {
                  _followOnLocationUpdate = FollowOnLocationUpdate.never;
                });
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate, // Tắt xoay để đỡ rối
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.chame_app',
              ),

              // Vị trí hiện tại (Chấm xanh)
              if (_positionStream != null)
                CurrentLocationLayer(
                  positionStream: _positionStream,
                  followOnLocationUpdate: _followOnLocationUpdate,
                  style: LocationMarkerStyle(
                    markerSize: const Size(20, 20),
                    accuracyCircleColor: AppColors.brandOrange.withOpacity(0.2),
                    headingSectorColor: AppColors.brandOrange.withOpacity(0.8),
                  ),
                ),
            ],
          ),

          // --- LỚP 2: THANH TÌM KIẾM (REAL) ---
          Positioned(
            top: 50, // Cách top để tránh tai thỏ
            left: 15,
            right: 15,
            child: Material(
              elevation: 8,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(30),
              color: Colors.white,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _performSearch(), // Enter để tìm
                decoration: InputDecoration(
                  hintText: "Tìm đường, quán ăn...",
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: _isSearching
                      ? Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.brandOrange,
                          ),
                        )
                      : Icon(Icons.search, color: AppColors.brandOrange),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {}); // Update icon state
                          },
                        )
                      : IconButton(
                          icon: const Icon(Icons.directions, color: Colors.blue),
                          onPressed: () {
                            // Tính năng mở rộng sau này
                          },
                        ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
                onChanged: (val) {
                  setState(() {}); // Để hiện/ẩn nút X
                },
              ),
            ),
          ),

          // --- LỚP 3: NÚT VỀ VỊ TRÍ CỦA TÔI ---
          Positioned(
            right: 15,
            bottom: 120, // Nằm trên các nút khác nếu có
            child: FloatingActionButton(
              heroTag: "btnMyLocation",
              backgroundColor: Colors.white,
              child: Icon(
                Icons.my_location, 
                color: _followOnLocationUpdate == FollowOnLocationUpdate.always 
                    ? Colors.blue 
                    : Colors.grey
              ),
              onPressed: () {
                setState(() {
                  _followOnLocationUpdate = FollowOnLocationUpdate.always;
                });
                if (_currentPosition != null) {
                  _mapController.move(_currentPosition!, 17.5);
                } else {
                   _startLocationTracking();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}