import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/datasources/tracker_config_datasource.dart';
import '../../domain/repositories/tracker_config_repository.dart';

class TrackerConfigRepositoryImpl implements TrackerConfigRepository {
  final TrackerConfigDataSource dataSource;

  const TrackerConfigRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, Map<String, bool>>> getTrackerConfig(
    String userId,
  ) async {
    try {
      final config = await dataSource.getTrackerConfig(userId);
      return Right(config);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveTrackerConfig(
    String userId,
    Map<String, bool> config,
  ) async {
    try {
      await dataSource.saveTrackerConfig(userId, config);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
