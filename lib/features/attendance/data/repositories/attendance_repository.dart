
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/attendance_model.dart';

class AttendanceFeed {
  final List<AttendanceModel> records;
  final bool isFromCache;

  const AttendanceFeed({
    required this.records,
    required this.isFromCache,
  });
}

class AttendanceRepository {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _attendance =>
      _firestore.collection('attendance');

  String getDateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Stream<AttendanceFeed> watchAttendance(DateTime date) {
    final dateKey = getDateKey(date);

    print('WATCHING ATTENDANCE DATE: $dateKey');

    return _attendance
        .where('dateKey', isEqualTo: dateKey)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      print('FIRESTORE SNAPSHOT RECEIVED');
      print('DOCUMENT COUNT: ${snapshot.docs.length}');
      print('FROM CACHE: ${snapshot.metadata.isFromCache}');

      final records = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();

      return AttendanceFeed(
        records: records,
        isFromCache: snapshot.metadata.isFromCache,
      );
    });
  }

  Future<void> markAttendance({
    required String studentId,
    required String studentName,
    required String status,
    required DateTime date,
  }) async {
    final dateKey = getDateKey(date);

    print('SAVING ATTENDANCE: $studentId');

    await _attendance.doc('${studentId}_$dateKey').set({
      'studentId': studentId,
      'studentName': studentName,
      'status': status,
      'dateKey': dateKey,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print('ATTENDANCE WRITE COMPLETED');
  }
}
