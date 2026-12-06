import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../services/report_service.dart';
import '../../services/user_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/animated_card.dart';
import '../../models/waste_report.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final reportService = Provider.of<ReportService>(context, listen: false);
    final userService = Provider.of<UserService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (route) => false);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.4,
              children: [
                // Pending Reports
                StreamBuilder<List<WasteReport>>(
                  stream: reportService.getReports(),
                  builder: (context, snapshot) {
                    final count = snapshot.hasData
                        ? snapshot.data!
                            .where((r) => r.status == 'pending')
                            .length
                        : 0;
                    return AnimatedCard(
                      delay: const Duration(milliseconds: 100),
                      child: StatCard(
                        title: 'Pending Reports',
                        value: count.toString(),
                        icon: Icons.report_problem,
                        color: Colors.orange,
                      ),
                    );
                  },
                ),
                // Total Users
                FutureBuilder<int>(
                    future: userService.getUserCount(),
                    builder: (context, snapshot) {
                      return AnimatedCard(
                        delay: const Duration(milliseconds: 200),
                        child: StatCard(
                          title: 'Total Users',
                          value: (snapshot.data ?? 0).toString(),
                          icon: Icons.people,
                          color: Colors.blue,
                        ),
                      );
                    }),
                // Approved Reports
                StreamBuilder<List<WasteReport>>(
                  stream: reportService.getReports(),
                  builder: (context, snapshot) {
                    final count = snapshot.hasData
                        ? snapshot.data!
                            .where((r) => r.status == 'approved')
                            .length
                        : 0;
                    return AnimatedCard(
                      delay: const Duration(milliseconds: 300),
                      child: StatCard(
                        title: 'Approved Reports',
                        value: count.toString(),
                        icon: Icons.map,
                        color: Colors.green,
                      ),
                    );
                  },
                ),
                // Resolved Reports
                StreamBuilder<List<WasteReport>>(
                  stream: reportService.getReports(),
                  builder: (context, snapshot) {
                    final count = snapshot.hasData
                        ? snapshot.data!
                            .where((r) => r.status == 'resolved')
                            .length
                        : 0;
                    return AnimatedCard(
                      delay: const Duration(milliseconds: 400),
                      child: StatCard(
                        title: 'Resolved Reports',
                        value: count.toString(),
                        icon: Icons.check_circle,
                        color: Colors.teal,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              'Management',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            _buildManagementCard(
              context,
              'Manage Reports',
              'Review and validate user submitted reports',
              Icons.assignment,
              () => Navigator.pushNamed(context, '/admin_reports'),
            ),
            const SizedBox(height: 16),
            _buildManagementCard(
              context,
              'Environmental Heat Map',
              'View approved reports on an interactive map',
              Icons.map,
              () => Navigator.pushNamed(context, '/admin_heat_map'),
            ),
            const SizedBox(height: 16),
            _buildManagementCard(
              context,
              'Manage Users',
              'View registered users and their stats',
              Icons.people_alt,
              () => Navigator.pushNamed(context, '/admin_users'),
            ),
            const SizedBox(height: 32),
            Text(
              'Waste Category Distribution (AI)',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<WasteReport>>(
              stream: reportService.getReports(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                
                final reportsWithAI = snapshot.data!.where((r) => r.classification != null).toList();
                if (reportsWithAI.isEmpty) {
                  return const Text('No AI classification data available yet.');
                }
                
                final Map<String, int> distribution = {};
                for (var r in reportsWithAI) {
                  final cat = r.classification!.cnnPrediction.predictedClass;
                  distribution[cat] = (distribution[cat] ?? 0) + 1;
                }
                
                final sortedCats = distribution.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                final totalCount = reportsWithAI.length;
                
                return Card(
                  child: Column(
                    children: sortedCats.map((entry) {
                      final percentage = entry.value / totalCount;
                      return ListTile(
                        title: Text(entry.key),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: LinearProgressIndicator(
                            value: percentage,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                        trailing: Text(
                          '${entry.value} (${(percentage * 100).toStringAsFixed(1)}%)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementCard(BuildContext context, String title,
      String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
