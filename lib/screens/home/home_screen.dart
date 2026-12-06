import 'package:flutter/material.dart';
import 'package:friend_of_the_earth/screens/report/report_form_screen.dart';
import '../../widgets/custom_bottom_nav.dart';
import 'dashboard_screen.dart';
import 'chatbot_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      const DashboardScreen(),
      ReportFormScreen(
        onReportSubmitted: () {
          // Switch back to Home tab after successful submission
          setState(() => _currentIndex = 0);
        },
      ),
      const ChatbotScreen(),
      const ProfileScreen(),
    ]);
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // For the 'Home' tab (index 0), we might want a specific Home view, 
    // but for now reusing Dashboard or creating a simple landing.
    // Let's make index 0 a simple landing page with shortcuts.
    
    Widget currentScreen = _screens[_currentIndex];
    if (_currentIndex == 0) {
      currentScreen = const HomeLandingPage();
    }

    return Scaffold(
      body: currentScreen,
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

class HomeLandingPage extends StatelessWidget {
  const HomeLandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardScreen(); // Reusing Dashboard for now as per requirements "Main interface... Dashboard (bottom nav + home)"
  }
}
