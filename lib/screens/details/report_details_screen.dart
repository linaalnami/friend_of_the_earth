import 'package:flutter/material.dart';
import '../../models/waste_report.dart';
import '../../widgets/classification_result_card.dart';
import '../../config/api_config.dart';

class ReportDetailsScreen extends StatelessWidget {
  final WasteReport report;

  const ReportDetailsScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ticket #${report.ticketNumber}')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _getImageUrl(report.imagePath).startsWith('http')
                ? Image.network(
                    _getImageUrl(report.imagePath),
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      height: 250,
                      color: Colors.grey,
                      child: const Icon(Icons.error),
                    ),
                  )
                : Image.asset(
                    report.imagePath,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(report.status),
                  const SizedBox(height: 16),
                  _buildInfoRow('Submitted', report.submittedAt.toString().split('.')[0]),
                  if (report.municipalityResponseAt != null)
                    _buildInfoRow('Response', report.municipalityResponseAt.toString().split('.')[0]),
                  const SizedBox(height: 24),
                  const Text(
                    'Location',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('${report.latitude}, ${report.longitude}'),
                  
                  if (report.classification != null) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'AI Classification',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ClassificationResultCard(result: report.classification),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'pending': color = Colors.orange; break;
      case 'approved': color = Colors.blue; break;
      case 'rejected': color = Colors.red; break;
      case 'resolved': color = Colors.green; break;
      default: color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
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
