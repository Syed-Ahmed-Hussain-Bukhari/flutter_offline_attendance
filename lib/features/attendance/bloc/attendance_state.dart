
import 'package:equatable/equatable.dart';

import '../data/models/attendance_model.dart';

enum AttendanceStatus {
  initial,
  loading,
  loaded,
  error,
}

class AttendanceState extends Equatable {
  final AttendanceStatus status;
  final List<AttendanceModel> records;
  final bool isFromCache;
  final String errorMessage;

  const AttendanceState({
    this.status = AttendanceStatus.initial,
    this.records = const [],
    this.isFromCache = false,
    this.errorMessage = '',
  });

  AttendanceState copyWith({
    AttendanceStatus? status,
    List<AttendanceModel>? records,
    bool? isFromCache,
    String? errorMessage,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      records: records ?? this.records,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        records,
        isFromCache,
        errorMessage,
      ];
}
