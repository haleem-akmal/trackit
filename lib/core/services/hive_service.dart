import 'package:hive_flutter/hive_flutter.dart';

import '../../config/constants/app_constants.dart';
import '../utils/app_logger.dart';

/// Service for Hive local storage management
class HiveService {
  HiveService._();

  /// Initialize Hive with Flutter
  static Future<void> initialize() async {
    await Hive.initFlutter();
    AppLogger.info('Hive initialized successfully');
  }

  /// Open a box by name
  static Future<Box<T>> openBox<T>(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box<T>(name);
    }
    return await Hive.openBox<T>(name);
  }

  /// Get an already opened box
  static Box<T> getBox<T>(String name) {
    return Hive.box<T>(name);
  }

  /// Check if a box is open
  static bool isBoxOpen(String name) {
    return Hive.isBoxOpen(name);
  }

  /// Close a specific box
  static Future<void> closeBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      await Hive.box(name).close();
    }
  }

  /// Close all boxes
  static Future<void> closeAll() async {
    await Hive.close();
  }

  /// Clear all data from a box
  static Future<void> clearBox(String name) async {
    final box = await openBox(name);
    await box.clear();
  }

  /// Open all app boxes
  static Future<void> openAllBoxes() async {
    await openBox(AppConstants.hiveHabitsBox);
    await openBox(AppConstants.hiveExpensesBox);
    await openBox(AppConstants.hiveTodosBox);
    await openBox(AppConstants.hiveSettingsBox);
    await openBox(AppConstants.hiveProfileBox);
    await openBox(AppConstants.hiveCacheBox);
    AppLogger.info('All Hive boxes opened');
  }
}
