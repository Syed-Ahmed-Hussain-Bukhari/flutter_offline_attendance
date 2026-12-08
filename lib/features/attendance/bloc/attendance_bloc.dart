
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/attendance_repository.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc
    extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository repository;

  StreamSubscription<AttendanceFeed>? _subscription;

  AttendanceBloc(this.repository)
      : super(const AttendanceState()) {
    on<LoadAttendance>(_onLoadAttendance);
    on<MarkAttendance>(_onMarkAttendance);
    on<AttendanceUpdated>(_onAttendanceUpdated);
    on<AttendanceError>(_onAttendanceError);
  }

  Future<void> _onLoadAttendance(
    LoadAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(
      status: AttendanceStatus.loading,
      errorMessage: '',
    ));

    await _subscription?.cancel();

    try {
      _subscription = repository
          .watchAttendance(event.date)
          .listen(
        (feed) {
          add(AttendanceUpdated(feed));
        },
        onError: (Object error) {
          print('FIRESTORE STREAM ERROR: $error');
          add(AttendanceError(error.toString()));
        },
      );
    } catch (error) {
      print('LOAD ATTENDANCE ERROR: $error');

      emit(state.copyWith(
        status: AttendanceStatus.error,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> _onMarkAttendance(
    MarkAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    try {
      await repository.markAttendance(
        studentId: event.studentId,
        studentName: event.studentName,
        status: event.status,
        date: event.date,
      );
    } catch (error) {
      print('MARK ATTENDANCE ERROR: $error');

      add(AttendanceError(error.toString()));
    }
  }

  void _onAttendanceUpdated(
    AttendanceUpdated event,
    Emitter<AttendanceState> emit,
  ) {
    emit(state.copyWith(
      status: AttendanceStatus.loaded,
      records: event.feed.records,
      isFromCache: event.feed.isFromCache,
      errorMessage: '',
    ));
  }

  void _onAttendanceError(
    AttendanceError event,
    Emitter<AttendanceState> emit,
  ) {
    emit(state.copyWith(
      status: AttendanceStatus.error,
      errorMessage: event.message,
    ));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
