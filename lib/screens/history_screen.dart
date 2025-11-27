// lib/screens/history_screen.dart
// FINAL VERSION: FIXED AXIS + BEST LABEL + LOGO

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:chame_app/providers/mqtt.dart';
import 'package:fl_chart/fl_chart.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedFilter = 1;

  // Màu sắc
  final Color kBgYellow = const Color(0xFFFFF8E1);
  final Color kBrandOrange = const Color(0xFFF05023);
  final Color kTextBlack = const Color(0xFF222222);
  
  // Màu trạng thái
  final Color kSafeColor = const Color(0xFF4CAF50);    // Xanh lá
  final Color kWarnColor = const Color(0xFFFF9800);    // Cam
  final Color kDangerColor = const Color(0xFFF44336);  // Đỏ

  @override
  Widget build(BuildContext context) {
    final mqttProvider = context.watch<MqttProvider>();
    double liveScore = 60 + (mqttProvider.currentData.trafficDensity * 20);
    if (liveScore > 100) liveScore = 100;

    return Scaffold(
      backgroundColor: kBgYellow,
      appBar: AppBar(
        backgroundColor: kBgYellow,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            // Icon khiên bảo vệ (Giữ lại hoặc bỏ tùy bạn)
            
            
            const SizedBox(width: 12),

            // --- 1. CHÈN LOGO Ở ĐÂY ---
            // Đảm bảo bạn đã khai báo ảnh trong pubspec.yaml
            Image.asset(
              'assets/images/logo.png', // Thay đường dẫn ảnh của bạn vào đây
              height: 24, // Chiều cao logo
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(); // Nếu lỗi ảnh thì ẩn đi, không vỡ layout
              },
            ),
            
            const SizedBox(width: 8),

            const Text("운행 이력 (Lịch sử)",
                style: TextStyle(
                    color: Color(0xFFF05023),
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === 1. TIÊU ĐỀ & ĐIỂM SỐ ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("안전 운전 점수 (Điểm An toàn)",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: kTextBlack)),
                    const SizedBox(height: 4),
                    const Text("진동 및 충돌 감지 기반 (Dựa trên cảm biến)", 
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 20),

            // === 2. BỘ LỌC ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ["24H", "일간 (Ngày)", "주간 (Tuần)", "월간 (Tháng)"]
                  .asMap()
                  .entries
                  .map((e) {
                bool isActive = e.key == _selectedFilter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isActive ? kBrandOrange : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: isActive 
                        ? [BoxShadow(color: kBrandOrange.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))] 
                        : [],
                      border: Border.all(
                          color: isActive ? kBrandOrange : Colors.grey[300]!),
                    ),
                    child: Text(e.value,
                        style: TextStyle(
                            color: isActive ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),

            // === 3. BIỂU ĐỒ (Đã nâng cấp) ===
            Container(
              height: 240, // Tăng chiều cao một chút để nhãn BEST không bị cắt
              width: double.infinity,
              padding: const EdgeInsets.only(right: 15, top: 20), // Thêm padding top
              child: Builder(builder: (context) {
                // A. Tạo dữ liệu
                final spots = _generateSpots(_selectedFilter, liveScore);
                
                // B. Tìm điểm cao nhất (Max)
                double maxY = 0;
                int maxIndex = 0;
                for (int i = 0; i < spots.length; i++) {
                  if (spots[i].y > maxY) {
                    maxY = spots[i].y;
                    maxIndex = i;
                  }
                }

                // C. Cấu hình đường Line
                final lineBarData = LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.35,
                  color: kBrandOrange,
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      bool isMax = index == maxIndex;
                      return FlDotCirclePainter(
                        radius: isMax ? 6 : (index == spots.length - 1 ? 5 : 0),
                        color: Colors.white,
                        strokeWidth: isMax ? 3 : 2,
                        strokeColor: isMax ? Colors.red : kBrandOrange,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true, 
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [kBrandOrange.withOpacity(0.3), kBrandOrange.withOpacity(0.0)],
                    )
                  ),
                );

                return LineChart(
                  LineChartData(
                    minX: spots.first.x, 
                    maxX: spots.last.x, 
                    minY: 0, 
                    maxY: 130, // Tăng MaxY để chừa chỗ cho nhãn BEST
                    gridData: FlGridData(show: false),
                    
                    // --- 2. SỬA LỖI TRỤC HOÀNH ---
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32, // <--- QUAN TRỌNG: Giữ chỗ cho text
                            interval: _selectedFilter == 3 ? 5 : 1,
                            getTitlesWidget: (v, m) => _getBottomTitles(v, _selectedFilter)),
                      ),
                    ),
                    borderData: FlBorderData(show: false),

                    // --- 3. GHIM NHÃN BEST ---
                    showingTooltipIndicators: [
                      ShowingTooltipIndicators([
                        LineBarSpot(lineBarData, 0, spots[maxIndex]),
                      ]),
                    ],

                    lineTouchData: LineTouchData(
                      enabled: true,
                      // Ẩn đường kẻ dọc khi chạm
                      getTouchedSpotIndicator: (barData, spotIndexes) {
                        return spotIndexes.map((spotIndex) {
                          return TouchedSpotIndicatorData(
                            FlLine(color: Colors.transparent),
                            FlDotData(show: false),
                          );
                        }).toList();
                      },
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (touchedSpot) {
                           // Màu đỏ cho Max, Xám cho điểm thường
                           return touchedSpot.spotIndex == maxIndex ? Colors.red : Colors.blueGrey;
                        },
                        tooltipBorderRadius: BorderRadius.circular(8),
                        tooltipPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        tooltipMargin: 16, // Khoảng cách từ chấm đến nhãn
                        
                        getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                          return touchedBarSpots.map((barSpot) {
                            final isMax = barSpot.spotIndex == maxIndex;
                            
                            if (isMax) {
                              // Nhãn đặc biệt cho BEST
                              return LineTooltipItem(
                                "👑 BEST\n",
                                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                                children: [
                                  TextSpan(
                                    text: "${barSpot.y.toInt()}",
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                                  ),
                                ],
                                textAlign: TextAlign.center,
                              );
                            }
                            
                            // Nhãn thường
                            return LineTooltipItem(
                              '${barSpot.y.toInt()}',
                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: [lineBarData],
                  ),
                );
              }),
            ),

            const SizedBox(height: 30),
            Text("운행 일지 (Nhật ký hành trình)",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kTextBlack)),
            const SizedBox(height: 15),

            // === 4. MINI MAP ===
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: const LatLng(10.7769, 106.7009),
                      initialZoom: 14.0,
                      interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                    ),
                    children: [
                      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
                      PolylineLayer(
                        polylines: [
                          Polyline(points: _getTripRoute(), color: Colors.white, strokeWidth: 8.0),
                          Polyline(points: _getTripRoute(), color: kBrandOrange, strokeWidth: 4.0),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _getTripRoute().first,
                            width: 16, height: 16,
                            child: Container(decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.grey, width: 4))),
                          ),
                          Marker(
                            point: _getTripRoute().last,
                            width: 40, height: 40,
                            child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 10, right: 10,
                    child: Material(
                      color: Colors.white, borderRadius: BorderRadius.circular(30), elevation: 4,
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(context, '/navigation'),
                        borderRadius: BorderRadius.circular(30),
                        child: Container(padding: const EdgeInsets.all(8), child: const Icon(Icons.fullscreen, color: Colors.black87)),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 15, left: 15,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                      child: const Row(
                        children: [
                          Icon(Icons.history, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text("오늘 (Hôm nay), 10:30 AM", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // === 5. DANH SÁCH CHUYẾN ĐI ===
            _buildTrip("14/11", "ĐH Bách Khoa - CS2", "14.5 km", "안전 (An toàn)", kSafeColor, Icons.check_circle),
            _buildTrip("13/11", "Aeon Mall Bình Tân", "8.2 km", "미세 진동 (Rung lắc)", kWarnColor, Icons.warning_amber_rounded),
            _buildTrip("12/11", "Sân bay Tân Sơn Nhất", "22.0 km", "급정거 (Phanh gấp)", kDangerColor, Icons.error_outline),
            _buildTrip("10/11", "Landmark 81", "5.4 km", "안전 (An toàn)", kSafeColor, Icons.check_circle),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ====================== LOGIC & WIDGETS ======================

  List<LatLng> _getTripRoute() {
    return [
      const LatLng(10.7769, 106.7009),
      const LatLng(10.7800, 106.6950),
      const LatLng(10.7750, 106.6900),
    ];
  }

  List<FlSpot> _generateSpots(int filter, double liveScore) {
    switch (filter) {
      case 0: return const [FlSpot(0, 40), FlSpot(4, 60), FlSpot(8, 85), FlSpot(12, 70), FlSpot(16, 90), FlSpot(20, 65), FlSpot(24, 80)];
      case 1: return const [FlSpot(0, 50), FlSpot(6, 40), FlSpot(12, 85), FlSpot(18, 70), FlSpot(24, 60)];
      case 2: return [const FlSpot(0, 65), const FlSpot(1, 78), const FlSpot(2, 62), const FlSpot(3, 85), const FlSpot(4, 68), const FlSpot(5, 92), FlSpot(6, liveScore)];
      case 3: return const [FlSpot(1, 60), FlSpot(5, 75), FlSpot(10, 50), FlSpot(15, 88), FlSpot(20, 65), FlSpot(25, 80), FlSpot(30, 70)];
      default: return [];
    }
  }

  Widget _getBottomTitles(double value, int filter) {
    String text = '';
    TextStyle style = TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500);
    switch (filter) {
      case 0: if (value % 4 == 0) text = '${value.toInt()}h'; break;
      case 1: if (value % 6 == 0) text = '${value.toInt()}h'; break;
      case 2: const days = ['월(Mon)', '화', '수', '목', '금', '토', '일(Sun)']; if (value.toInt() >= 0 && value.toInt() < days.length) text = days[value.toInt()]; break;
      case 3: if (value % 5 == 0 && value != 0) text = '${value.toInt()}'; break;
    }
    // Không cần Padding top ở đây nữa vì đã có reservedSize xử lý layout
    return text.isNotEmpty ? Text(text, style: style) : const SizedBox.shrink();
  }

  Widget _buildTrip(String time, String location, String distance, String statusText, Color statusColor, IconData statusIcon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(time, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[600], fontSize: 12)),
              const SizedBox(height: 5),
              Container(width: 10, height: 10, decoration: BoxDecoration(color: kBrandOrange, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
              Container(width: 2, height: 55, color: Colors.grey[200]),
            ],
          ),
          const SizedBox(width: 15),
          
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(location, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 10),
                  
                  Row(
                    children: [
                      Icon(Icons.directions_car, size: 16, color: Colors.grey[500]),
                      const SizedBox(width: 6),
                      Text("거리(QĐ): $distance", style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                    ],
                  ),
                  
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text("출발 (Xuất phát)", style: TextStyle(fontSize: 11, color: Colors.amber[900], fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 12, color: statusColor),
                            const SizedBox(width: 4),
                            Text(statusText, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}