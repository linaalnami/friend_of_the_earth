import 'package:flutter/material.dart';
import '../../config/colors.dart';

import '../../models/user.dart';
import '../../widgets/primary_button.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  User? _user;
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();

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
            if (_user != null) {
              _nameController.text = _user!.name;
              _locationController.text = _user!.location;
            }
          });
        }
      } catch (e) {
        debugPrint('Error loading user profile: $e');
      }
    }
  }

  void _toggleEdit() async {
    if (_isEditing) {
      // Save changes
      if (_user != null) {
        final updatedUser = User(
          id: _user!.id,
          name: _nameController.text,
          email: _user!.email,
          location: _locationController.text,
          role: _user!.role,
          joinedAt: _user!.joinedAt,
          points: _user!.points,
          imagesUploaded: _user!.imagesUploaded,
          reportsSubmitted: _user!.reportsSubmitted,
        );

        try {
          await _userService.updateUser(updatedUser);
          setState(() {
            _user = updatedUser;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to update profile: $e')),
            );
          }
        }
      }
    }
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _logout() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: _toggleEdit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 24),

            _buildProfileField('Name', _nameController, _isEditing),
            const SizedBox(height: 16),
            _buildProfileField(
                'Email',
                TextEditingController(text: _user!.email),
                false), // Email not editable
            const SizedBox(height: 16),
            _buildProfileField('Location', _locationController, _isEditing),

            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              trailing: const Text('English'),
              onTap: () {
                // Toggle language
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              trailing: Switch(value: true, onChanged: (val) {}),
            ),

            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Logout',
              onTap: _logout,
              icon: Icons.logout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileField(
      String label, TextEditingController controller, bool isEditable) {
    return TextField(
      controller: controller,
      enabled: isEditable,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary),

        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary),
        ),
        
        filled: !isEditable,
        fillColor: Colors.transparent,
      ),
    );
  }
}
