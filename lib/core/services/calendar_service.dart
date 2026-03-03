import 'package:dartz/dartz.dart';
import 'package:device_calendar/device_calendar.dart';
import '../error/failures.dart';

abstract class CalendarService {
  /// Request or verify calendar permissions safely without crashing.
  Future<Either<Failure, bool>> requestPermissions();

  /// Get a list of calendars that the user has write access to.
  Future<Either<Failure, List<Calendar>>> getWritableCalendars();

  /// Create an event in the specified calendar ID. Returns the Event ID.
  Future<Either<Failure, String>> createEvent(String calendarId, Event event);

  /// Update an existing event in the specified calendar ID.
  /// The passed [event] MUST contain the existing `eventId`.
  Future<Either<Failure, bool>> updateEvent(String calendarId, Event event);

  /// Delete an event from the specified calendar ID.
  Future<Either<Failure, bool>> deleteEvent(String calendarId, String eventId);
}
