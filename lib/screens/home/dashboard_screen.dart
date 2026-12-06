import 'package:flutter/material.dart';
import '../../config/colors.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/animated_card.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../utils/level_utils.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  User? _user;

  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    final userId = _authService.currentUserId;
    if (userId != null) {
      try {
        final user = await _userService.getUser(userId);
        if (mounted) {
          setState(() {
            _user = user;
          });
        }
      } catch (e) {
        debugPrint('Error loading user: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadUser();
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Text(
                'Hello, ${_user!.name}!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Text('Here is your impact so far.'),
              const SizedBox(height: 24),

              // Stats Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.4,
                children: [
                  AnimatedCard(
                    delay: const Duration(milliseconds: 100),
                    child: StatCard(
                      title: 'Total Points',
                      value: _user!.points.toString(),
                      icon: Icons.stars,
                      color: Colors.amber,
                    ),
                  ),
                  AnimatedCard(
                    delay: const Duration(milliseconds: 200),
                    child: StatCard(
                      title: 'Reports',
                      value: _user!.reportsSubmitted.toString(),
                      icon: Icons.assignment_turned_in,
                      color: Colors.blue,
                    ),
                  ),
                  AnimatedCard(
                    delay: const Duration(milliseconds: 300),
                    child: StatCard(
                      title: 'Awareness',
                      value: LevelUtils.getLevelName(_user!.points),
                      icon: Icons.psychology,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              const SizedBox(height: 16),

              const SizedBox(height: 32),
              // Redeem Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF4CAF50)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Redeem Points',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Get vouchers for eco-friendly stores',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Show redeem modal
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                      ),
                      child: const Text('View'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
