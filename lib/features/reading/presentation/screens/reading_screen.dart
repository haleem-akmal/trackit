import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/themes/app_colors.dart';

/// Reading tracker screen placeholder
class ReadingScreen extends StatelessWidget {
  const ReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reading')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.book_1, size: 64, color: AppColors.readingColor),
            SizedBox(height: 16),
            Text(
              'Reading Tracker',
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
