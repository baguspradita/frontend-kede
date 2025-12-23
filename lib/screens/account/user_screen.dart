import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'package:uts_kelompok1/screens/account/profile_screen.dart';
import 'package:uts_kelompok1/screens/chat/messages_screen.dart';
import 'package:uts_kelompok1/screens/notifications/notification_screen.dart';
import 'package:uts_kelompok1/widgets/bottom_nav_bar.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({Key? key}) : super(key: key);

  static const Color _primaryGreen = Color(0xFF39B54A);

  static const List<UserMenuItem> _menuItems = [
    UserMenuItem('MY PROFILE', Icons.person_outline),
    UserMenuItem('NOTIFICATIONS', Icons.star_border),
    UserMenuItem('MESSAGE', Icons.message_outlined),
    UserMenuItem('ELEMENTS', Icons.grid_view_sharp),
    UserMenuItem('COLOR SKINS', Icons.palette_outlined),
    UserMenuItem('LOGOUT', Icons.logout),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE6F4E7), width: 1.4),
              ),
              child: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
            ),
          ),
        ),
        title: const Text(
          'User',
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        itemBuilder: (context, index) {
          return _buildMenuItem(context, _menuItems[index], index);
        },
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemCount: _menuItems.length,
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4),
    );
  }

  Widget _buildMenuItem(BuildContext context, UserMenuItem item, int index) {
    return Container(
      decoration: BoxDecoration(
        color: _primaryGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _handleMenuTap(context, index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.icon, color: _primaryGreen, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleMenuTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        );
        break;
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NotificationScreen()),
        );
        break;
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MessagesScreen()),
        );
        break;
      case 5: // LOGOUT
        _showLogoutDialog(context);
        break;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/welcome',
                  (route) => false,
                );
              }
            },
            child: const Text('LOGOUT', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class UserMenuItem {
  final String title;
  final IconData icon;

  const UserMenuItem(this.title, this.icon);
}
