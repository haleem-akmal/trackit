import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/themes/app_colors.dart';

/// Sleep tracker screen placeholder
class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sleep')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.moon, size: 64, color: AppColors.sleepColor),
            SizedBox(height: 16),
            Text(
              'Sleep Tracker',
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
