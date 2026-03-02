import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/datasources/dashboard_datasource.dart';
import '../../domain/entities/dashboard_data.dart';

/// Dashboard repository
abstract class DashboardRepository {
  Future<Either<Failure, DashboardData>> getDashboardData(String userId);
}

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardDataSource dataSource;

  const DashboardRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, DashboardData>> getDashboardData(String userId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T').first;

      final results = await Future.wait([
        dataSource.getUserProfile(userId), // 0
        dataSource.getEnabledTrackers(userId), // 1
        dataSource.getHabitStats(userId, today), // 2
        dataSource.getTodayExpenses(userId, today), // 3
        dataSource.getTaskStats(userId, today), // 4
        dataSource.getTodayStudyMinutes(userId, today), // 5
        dataSource.getTodayWaterMl(userId, today), // 6
        dataSource.getTodayMood(userId, today), // 7
        dataSource.getTodaySleepMinutes(userId, today), // 8
      ]);

      final profile = results[0] as Map<String, dynamic>;
      final trackers = results[1] as Map<String, bool>;
      final habitStats = results[2] as Map<String, int>;
      final expenses = results[3] as double;
      final taskStats = results[4] as Map<String, int>;
      final studyMin = results[5] as int;
      final waterMl = results[6] as int;
      final mood = results[7] as String?;
      final sleepMin = results[8] as int;

      return Right(
        DashboardData(
          userName: profile['full_name'] as String? ?? 'User',
          avatarUrl: profile['avatar_url'] as String?,
          streak: (profile['total_streak'] as num?)?.toInt() ?? 0,
          enabledTrackers: trackers,
          habitsTotal: habitStats['total'] ?? 0,
          habitsCompleted: habitStats['completed'] ?? 0,
          todayExpenses: expenses,
          tasksTotal: taskStats['total'] ?? 0,
          tasksCompleted: taskStats['completed'] ?? 0,
          studyMinutes: studyMin,
          waterMl: waterMl,
          moodEmoji: mood,
          sleepMinutes: sleepMin,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
