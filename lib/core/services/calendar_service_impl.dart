import 'package:dartz/dartz.dart';
import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../error/failures.dart';
import '../utils/app_logger.dart';
import 'calendar_service.dart';

class CalendarServiceImpl implements CalendarService {
  final DeviceCalendarPlugin _deviceCalendarPlugin;

  CalendarServiceImpl({DeviceCalendarPlugin? plugin})
    : _deviceCalendarPlugin = plugin ?? DeviceCalendarPlugin();

  @override
  Future<Either<Failure, bool>> requestPermissions() async {
    try {
      // 1. Check current status
      var status = await Permission.calendarFullAccess.status;

      if (status.isGranted) {
        return const Right(true);
      }

      // 2. Request permission if not granted
      status = await Permission.calendarFullAccess.request();

      if (status.isGranted) {
        return const Right(true);
      } else if (status.isPermanentlyDenied) {
        // Here you would typically show a dialog to open app settings
        return const Left(
          CacheFailure(
            message:
                'Calendar permission is permanently denied. Please enable it in app settings.',
          ),
        );
      } else {
        return const Left(CacheFailure(message: 'Calendar permission denied.'));
      }
    } on PlatformException catch (e) {
      AppLogger.error(
        'Failed to request calendar permissions PlatformException',
        e,
      );
      return Left(
        CacheFailure(message: e.message ?? 'Unknown PlatformException'),
      );
    } catch (e, stacktrace) {
      AppLogger.error('Failed to request calendar permissions', e, stacktrace);
      return const Left(
        CacheFailure(message: 'Failed to request permissions.'),
      );
    }
  }

  @override
  Future<Either<Failure, List<Calendar>>> getWritableCalendars() async {
    try {
      final hasPermissions = await requestPermissions();
      return hasPermissions.fold((failure) => Left(failure), (_) async {
        final result = await _deviceCalendarPlugin.retrieveCalendars();

        if (result.isSuccess && result.data != null) {
          // Filter out read-only calendars
          final writableCalendars = result.data!
              .where((c) => c.isReadOnly == false)
              .toList();
          return Right(writableCalendars);
        } else {
          final errorMsg = result.errors.isNotEmpty
              ? result.errors.first.errorMessage
              : 'Unknown error retrieving calendars';
          return Left(CacheFailure(message: errorMsg));
        }
      });
    } catch (e, stacktrace) {
      AppLogger.error('Failed to retrieve calendars', e, stacktrace);
      return const Left(
        CacheFailure(message: 'Unexpected error retrieving calendars.'),
      );
    }
  }

  @override
  Future<Either<Failure, String>> createEvent(
    String calendarId,
    Event event,
  ) async {
    try {
      final hasPermissions = await requestPermissions();
      return hasPermissions.fold((failure) => Left(failure), (_) async {
        final result = await _deviceCalendarPlugin.createOrUpdateEvent(event);
        if (result!.isSuccess && result.data != null) {
          return Right(result.data!); // Returns event ID
        } else {
          final errorMsg = result.errors.isNotEmpty
              ? result.errors.first.errorMessage
              : 'Failed to create event.';
          return Left(CacheFailure(message: errorMsg));
        }
      });
    } catch (e, stacktrace) {
      AppLogger.error('Failed to create event', e, stacktrace);
      return const Left(
        CacheFailure(message: 'Unexpected error creating event.'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> updateEvent(
    String calendarId,
    Event event,
  ) async {
    assert(event.eventId != null, 'Event must have an ID to be updated');
    try {
      final result = await createEvent(calendarId, event);
      return result.fold(
        (failure) => Left(failure),
        (eventId) => const Right(true),
      );
    } catch (e, stacktrace) {
      AppLogger.error('Failed to update event', e, stacktrace);
      return const Left(
        CacheFailure(message: 'Unexpected error updating event.'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> deleteEvent(
    String calendarId,
    String eventId,
  ) async {
    try {
      final hasPermissions = await requestPermissions();
      return hasPermissions.fold((failure) => Left(failure), (_) async {
        final result = await _deviceCalendarPlugin.deleteEvent(
          calendarId,
          eventId,
        );
        if (result.isSuccess && result.data == true) {
          return const Right(true);
        } else {
          final errorMsg = result.errors.isNotEmpty
              ? result.errors.first.errorMessage
              : 'Failed to delete event.';
          return Left(CacheFailure(message: errorMsg));
        }
      });
    } catch (e, stacktrace) {
      AppLogger.error('Failed to delete event', e, stacktrace);
      return const Left(
        CacheFailure(message: 'Unexpected error deleting event.'),
      );
    }
  }
}
