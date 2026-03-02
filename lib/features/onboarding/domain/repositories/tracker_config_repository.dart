import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

/// Abstract tracker config repository
abstract class TrackerConfigRepository {
  Future<Either<Failure, Map<String, bool>>> getTrackerConfig(String userId);
  Future<Either<Failure, void>> saveTrackerConfig(
    String userId,
    Map<String, bool> config,
  );
}
