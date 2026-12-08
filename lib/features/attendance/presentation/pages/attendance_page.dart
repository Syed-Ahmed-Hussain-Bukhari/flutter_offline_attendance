
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/attendance_bloc.dart';
import '../../bloc/attendance_event.dart';
import '../../bloc/attendance_state.dart';
import '../../data/models/attendance_model.dart';
import '../../data/repositories/attendance_repository.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  static final List<Map<String, String>> students = [
    {'id': 'ST-001', 'name': 'Ahmed Ali'},
    {'id': 'ST-002', 'name': 'Usman Khan'},
    {'id': 'ST-003', 'name': 'Hamza Ahmed'},
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AttendanceBloc(
        AttendanceRepository(),
      )..add(LoadAttendance(DateTime.now())),
      child: const AttendanceView(),
    );
  }
}

class AttendanceView extends StatelessWidget {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Attendance Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: BlocBuilder<AttendanceBloc, AttendanceState>(
        builder: (context, state) {
          if (state.status == AttendanceStatus.initial ||
              state.status == AttendanceStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.status == AttendanceStatus.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load attendance',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.errorMessage,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<AttendanceBloc>().add(
                              LoadAttendance(DateTime.now()),
                            );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final present = state.records
              .where((e) => e.status == 'present')
              .length;

          final absent = state.records
              .where((e) => e.status == 'absent')
              .length;

          final pending = state.records
              .where((e) => e.isPending)
              .length;

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: state.isFromCache
                      ? Colors.orange.shade50
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      state.isFromCache
                          ? Icons.cloud_off
                          : Icons.cloud_done,
                      color: state.isFromCache
                          ? Colors.orange
                          : Colors.green,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.isFromCache
                            ? 'Showing locally cached data'
                            : 'Firestore server data received',
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _summaryCard('Present', present, Colors.green),
                    _summaryCard('Absent', absent, Colors.red),
                    _summaryCard(
                      'Total',
                      AttendancePage.students.length,
                      Colors.blue,
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Student Attendance',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: AttendancePage.students.length,
                  itemBuilder: (context, index) {
                    final student =
                        AttendancePage.students[index];

                    final record = _findRecord(
                      state.records,
                      student['id']!,
                    );

                    final currentStatus =
                        record?.status ?? 'not marked';

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  child: Text(
                                    student['name']![0],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        student['name']!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(student['id']!),
                                    ],
                                  ),
                                ),
                                Text(
                                  currentStatus.toUpperCase(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: currentStatus == 'present'
                                        ? Colors.green
                                        : currentStatus == 'absent'
                                            ? Colors.red
                                            : Colors.grey,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      _mark(
                                        context,
                                        student,
                                        'present',
                                      );
                                    },
                                    child: const Text('Present'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      _mark(
                                        context,
                                        student,
                                        'absent',
                                      );
                                    },
                                    child: const Text('Absent'),
                                  ),
                                ),
                              ],
                            ),

                            if (record?.isPending == true)
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Waiting for server sync...',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static AttendanceModel? _findRecord(
    List<AttendanceModel> records,
    String studentId,
  ) {
    for (final record in records) {
      if (record.studentId == studentId) {
        return record;
      }
    }
    return null;
  }

  static void _mark(
    BuildContext context,
    Map<String, String> student,
    String status,
  ) {
    context.read<AttendanceBloc>().add(
          MarkAttendance(
            studentId: student['id']!,
            studentName: student['name']!,
            status: status,
            date: DateTime.now(),
          ),
        );
  }

  Widget _summaryCard(
    String title,
    int count,
    Color color,
  ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 8,
          ),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}
