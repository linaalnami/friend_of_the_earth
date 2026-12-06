import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../services/report_service.dart';
import '../../models/waste_report.dart';
import '../../config/api_config.dart';

class AdminHeatMapScreen extends StatefulWidget {
  const AdminHeatMapScreen({super.key});

  @override
  State<AdminHeatMapScreen> createState() => _AdminHeatMapScreenState();
}

class _AdminHeatMapScreenState extends State<AdminHeatMapScreen> {
  final MapController _mapController = MapController();
  WasteReport? _selectedReport;

  @override
  Widget build(BuildContext context) {
    final reportService = Provider.of<ReportService>(context, listen: false);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Environmental Heat Map',
          style: TextStyle(fontWeight: FontWeight.bold, shadows: [
            Shadow(color: Colors.black54, blurRadius: 8),
          ]),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<WasteReport>>(
        stream: reportService.getReports(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading reports...'),
                ],
              ),
            );
          }

          final allReports = snapshot.data ?? [];
          final approvedReports =
              allReports.where((r) => r.status == 'approved').toList();

          final defaultCenter = approvedReports.isNotEmpty
              ? LatLng(
                  approvedReports.first.latitude,
                  approvedReports.first.longitude,
                )
              : const LatLng(24.7136, 46.6753);

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: defaultCenter,
                  initialZoom: 13.0,
                  onTap: (_, __) {
                    setState(() => _selectedReport = null);
                  },
                ),
                children: [
                  // Dark-styled map tiles
                  TileLayer(
                    urlTemplate:
                        'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png',
                    subdomains: const ['a', 'b', 'c', 'd'],
                    userAgentPackageName: 'com.example.friend_of_the_earth',
                    maxZoom: 20,
                  ),

                  // Heat map overlay
                  if (approvedReports.isNotEmpty)
                    _HeatMapLayer(reports: approvedReports),

                  // Small dot markers on top of heat blobs
                  MarkerLayer(
                    markers: approvedReports.map((report) {
                      final isSelected = _selectedReport?.id == report.id;
                      return Marker(
                        point: LatLng(report.latitude, report.longitude),
                        width: isSelected ? 20 : 14,
                        height: isSelected ? 20 : 14,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedReport = report);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.8),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.orangeAccent
                                    : Colors.redAccent,
                                width: isSelected ? 3 : 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withValues(alpha: 0.5),
                                  blurRadius: 6,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),

              // Legend
              Positioned(
                bottom: 100,
                right: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Intensity',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                      const SizedBox(height: 6),
                      _legendRow(Colors.red, 'High'),
                      _legendRow(Colors.orange, 'Medium'),
                      _legendRow(Colors.yellow, 'Low'),
                      _legendRow(Colors.green, 'Very Low'),
                    ],
                  ),
                ),
              ),

              // Stats chip
              Positioned(
                top: MediaQuery.of(context).padding.top + 56,
                left: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.redAccent, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '${approvedReports.length} Approved Reports',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

              // Selected report info card
              if (_selectedReport != null)
                Positioned(
                  bottom: 24,
                  left: 16,
                  right: 80,
                  child: _buildReportInfoCard(_selectedReport!),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _legendRow(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildReportInfoCard(WasteReport report) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      color: const Color(0xFF1E1E2C),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.warning,
                      color: Colors.redAccent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ticket: ${report.ticketNumber}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          report.status.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedReport = null),
                  child:
                      const Icon(Icons.close, color: Colors.white54, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Report uploaded image
            if (report.imagePath.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _getImageUrl(report.imagePath).startsWith('http')
                    ? Image.network(
                        _getImageUrl(report.imagePath),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 100,
                          color: Colors.white10,
                          child: const Center(
                            child: Icon(Icons.broken_image,
                                color: Colors.white38, size: 40),
                          ),
                        ),
                      )
                    : Image.asset(
                        report.imagePath,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 100,
                          color: Colors.white10,
                          child: const Center(
                            child: Icon(Icons.broken_image,
                                color: Colors.white38, size: 40),
                          ),
                        ),
                      ),
              ),
            if (report.imagePath.isNotEmpty) const SizedBox(height: 12),
            if (report.address != null)
              _infoRow(Icons.location_on, report.address!),
            if (report.description != null &&
                report.description!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _infoRow(Icons.description, report.description!),
            ],
            const SizedBox(height: 6),
            _infoRow(Icons.calendar_today,
                '${report.submittedAt.day}/${report.submittedAt.month}/${report.submittedAt.year}'),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white38, size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Converts a relative server path (e.g. /uploads/abc.jpg) to a full URL,
  /// or returns the original if it's already a full URL.
  String _getImageUrl(String path) {
    if (path.startsWith('/uploads/')) {
      return '${ApiConfig.aiServerBaseUrl}$path';
    }
    return path;
  }
}

// ──────────────────────────────────────────────────────────
// Custom Heat Map Layer using CustomPainter
// ──────────────────────────────────────────────────────────

class _HeatMapLayer extends StatelessWidget {
  final List<WasteReport> reports;

  const _HeatMapLayer({required this.reports});

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return CustomPaint(
      size: Size(camera.size.width, camera.size.height),
      painter: _HeatMapPainter(
        reports: reports,
        camera: camera,
      ),
    );
  }
}

class _HeatMapPainter extends CustomPainter {
  final List<WasteReport> reports;
  final MapCamera camera;

  _HeatMapPainter({required this.reports, required this.camera});

  @override
  void paint(Canvas canvas, Size size) {
    // Compute radius based on zoom level
    final baseRadius = 40.0 * pow(2, camera.zoom - 10).toDouble();
    final clampedRadius = baseRadius.clamp(30.0, 200.0);

    // Group nearby reports for intensity
    final weightedPoints = <_WeightedPoint>[];
    for (final report in reports) {
      final point = camera.getOffsetFromOrigin(
        LatLng(report.latitude, report.longitude),
      );
      // Check if already near an existing point
      bool merged = false;
      for (final wp in weightedPoints) {
        final ddx = wp.x - point.dx;
        final ddy = wp.y - point.dy;
        if (sqrt(ddx * ddx + ddy * ddy) < clampedRadius * 0.4) {
          wp.weight += 1.0;
          merged = true;
          break;
        }
      }
      if (!merged) {
        weightedPoints.add(_WeightedPoint(point.dx, point.dy, 1.0));
      }
    }

    // Normalize weights
    double maxWeight = 1.0;
    for (final wp in weightedPoints) {
      if (wp.weight > maxWeight) maxWeight = wp.weight;
    }

    // Draw each heat blob
    for (final wp in weightedPoints) {
      final intensity = (wp.weight / maxWeight).clamp(0.0, 1.0);
      final radius = clampedRadius * (0.6 + 0.4 * intensity);

      // Pick color based on intensity
      final Color centerColor;
      if (intensity > 0.7) {
        centerColor = Colors.red.withValues(alpha: 0.7);
      } else if (intensity > 0.4) {
        centerColor = Colors.orange.withValues(alpha: 0.6);
      } else if (intensity > 0.2) {
        centerColor = Colors.yellow.withValues(alpha: 0.5);
      } else {
        centerColor = Colors.green.withValues(alpha: 0.4);
      }

      final gradient = ui.Gradient.radial(
        Offset(wp.x, wp.y),
        radius,
        [
          centerColor,
          centerColor.withValues(alpha: centerColor.a * 0.6),
          centerColor.withValues(alpha: centerColor.a * 0.2),
          Colors.transparent,
        ],
        [0.0, 0.3, 0.7, 1.0],
      );

      final paint = Paint()
        ..shader = gradient
        ..blendMode = BlendMode.screen;

      canvas.drawCircle(Offset(wp.x, wp.y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeatMapPainter oldDelegate) {
    return true;
  }
}

class _WeightedPoint {
  final double x;
  final double y;
  double weight;

  _WeightedPoint(this.x, this.y, this.weight);
}
