import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/themes/app_colors.dart';

/// Profile screen placeholder
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.user, size: 64, color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Profile',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text('Coming Soon', style: TextStyle(color: AppColors.grey500)),
          ],
        ),
      ),
    );
  }
}
