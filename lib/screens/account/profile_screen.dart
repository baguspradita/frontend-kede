import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);



  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.user;
        
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Please login to view profile')),
          );
        }

        final details = [
          MapEntry('Full Name', user.name),
          MapEntry('Email Address', user.email),
        ];

        return Scaffold(
          backgroundColor: Colors.white,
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
              'Profile',
              style: TextStyle(
                color: Color(0xFF2C3E50),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.red),
                onPressed: () async {
                  await auth.logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildProfileAvatar(),
                const SizedBox(height: 18),
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Color(0xFF2C3E50),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Member',
                  style: TextStyle(
                    color: Color(0xFF8C9AAE),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Fresh foods and organic groceries delivered to your doorstep. Member of Kede Grocery Community.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF7F8C8D),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                _buildDetailsSection(details),
                const SizedBox(height: 24),
                _buildAddressButton(context),
                const SizedBox(height: 12),
                _buildOrdersButton(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar() {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Icon(
        Icons.person,
        size: 70,
        color: Color(0xFFB0BEC5),
      ),
    );
  }

  Widget _buildDetailsSection(List<MapEntry<String, String>> details) {
    return Column(
      children: [
        for (var i = 0; i < details.length; i++)
          _buildInfoRow(
            details[i],
            showDivider: i != details.length - 1,
          ),
      ],
    );
  }

  Widget _buildInfoRow(
    MapEntry<String, String> field, {
    bool showDivider = true,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: showDivider ? 16 : 0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  field.key,
                  style: const TextStyle(
                    color: Color(0xFF8C9AAE),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  field.value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF2C3E50),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (showDivider) const SizedBox(height: 12),
          if (showDivider)
            const Divider(
              color: Color(0xFFE5E7EB),
              thickness: 1,
              height: 0,
            ),
          if (showDivider) const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildAddressButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(context, '/addresses');
        },
        icon: const Icon(Icons.location_on),
        label: const Text('Manage Addresses'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildOrdersButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(context, '/orders');
        },
        icon: const Icon(Icons.shopping_bag),
        label: const Text('My Orders'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF6BBE3D),
          side: const BorderSide(color: Color(0xFF6BBE3D), width: 2),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
    );
  }
}
