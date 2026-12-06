import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/report_service.dart';
import '../../models/waste_report.dart';
import '../../config/colors.dart';
import '../../config/api_config.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _filter = 'all'; // all, pending, approved, rejected, resolved
  String _topicFilter = 'All Topics';

  final List<String> _topics = [
    'All Topics',
    'Hazardous Waste',
    'Construction Debris',
    'Waste Accumulation',
    'Visual Pollution',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final reportService = Provider.of<ReportService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Reports'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Pending', 'pending'),
                const SizedBox(width: 8),
                _buildFilterChip('Approved', 'approved'),
                const SizedBox(width: 8),
                _buildFilterChip('Rejected', 'rejected'),
                const SizedBox(width: 8),
                _buildFilterChip('Resolved', 'resolved'),
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<WasteReport>>(
        stream: reportService.getReports(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reports = snapshot.data ?? [];
          var filteredReports = _filter == 'all'
              ? reports
              : reports.where((r) => r.status == _filter).toList();

          if (_filter == 'pending' && _topicFilter != 'All Topics') {
            filteredReports =
                filteredReports.where((r) => r.topic == _topicFilter).toList();
          }

          if (filteredReports.isEmpty) {
            return Column(
              children: [
                if (_filter == 'pending') _buildTopicFilter(),
                const Expanded(child: Center(child: Text('No reports found.'))),
              ],
            );
          }

          return Column(
            children: [
              if (_filter == 'pending') _buildTopicFilter(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredReports.length,
                  itemBuilder: (context, index) {
                    final report = filteredReports[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/report_details',
                          arguments: report,
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: _getImageUrl(report.imagePath).startsWith('http')
                                  ? Image.network(
                                      _getImageUrl(report.imagePath),
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey,
                                        child: const Icon(Icons.error),
                                      ),
                                    )
                                  : Image.asset(
                                      report.imagePath,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey,
                                        child: const Icon(Icons.image),
                                      ),
                                    ),
                            ),
                            title: Text('Ticket #${report.ticketNumber}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Submitted: ${report.submittedAt.toString().split(' ')[0]}'),
                                if (report.classification != null) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.purple.withOpacity(0.3)),
                                    ),
                                    child: Text(
                                      '🏷 ${report.classification!.cnnPrediction.predictedClass}',
                                      style: const TextStyle(fontSize: 10, color: Colors.purple),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            trailing: _buildStatusBadge(report.status),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (report.status == 'pending')
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () => reportService
                                            .updateReportStatus(
                                                report.id, 'approved'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Approve'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () => reportService
                                            .updateReportStatus(
                                                report.id, 'rejected'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Reject'),
                                      ),
                                    ],
                                  ),
                                if (report.status == 'approved')
                                  ElevatedButton(
                                    onPressed: () => reportService
                                        .updateReportStatus(
                                            report.id, 'resolved'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Resolve'),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ));
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopicFilter() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: DropdownButtonFormField<String>(
        initialValue: _topicFilter,
        decoration: const InputDecoration(
          labelText: 'Filter by Topic',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: _topics.map((String topic) {
          return DropdownMenuItem<String>(
            value: topic,
            child: Text(topic),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _topicFilter = newValue!;
          });
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() {
          _filter = value;
        });
      },
      backgroundColor: Colors.grey[200],
      selectedColor: AppColors.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.black,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'approved':
        color = Colors.blue;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'resolved':
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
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
