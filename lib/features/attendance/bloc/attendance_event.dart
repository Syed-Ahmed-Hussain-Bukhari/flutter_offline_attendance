
import 'package:equatable/equatable.dart';

import '../data/repositories/attendance_repository.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadAttendance extends AttendanceEvent {
  final DateTime date;

  const LoadAttendance(this.date);

  @override
  List<Object?> get props => [date];
}

class MarkAttendance extends AttendanceEvent {
  final String studentId;
  final String studentName;
  final String status;
  final DateTime date;

  const MarkAttendance({
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.date,
  });

  @override
  List<Object?> get props => [
        studentId,
        studentName,
        status,
        date,
      ];
}

class AttendanceUpdated extends AttendanceEvent {
  final AttendanceFeed feed;

  const AttendanceUpdated(this.feed);

  @override
  List<Object?> get props => [
        feed.records,
        feed.isFromCache,
      ];
}

class AttendanceError extends AttendanceEvent {
  final String message;

  const AttendanceError(this.message);

  @override
  List<Object?> get props => [message];
}
