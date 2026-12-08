
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String studentId;
  final String studentName;
  final String status;
  final String dateKey;
  final bool isPending;

  const AttendanceModel({
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.dateKey,
    this.isPending = false,
  });

  factory AttendanceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return AttendanceModel(
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      status: data['status'] ?? '',
      dateKey: data['dateKey'] ?? '',
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}
