import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/themes/app_colors.dart';

/// Mood tracker screen placeholder
class MoodScreen extends StatelessWidget {
  const MoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.emoji_happy, size: 64, color: AppColors.moodColor),
            SizedBox(height: 16),
            Text(
              'Mood Tracker',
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
