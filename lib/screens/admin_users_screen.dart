import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/user_model.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  static const Color primary = Color(0xFF2862E9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text(
          'Manage Students',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: AnimatedBuilder(
        animation: MockData.usersNotifier,
        builder: (context, child) {
          final students = MockData.getStudents();

          final activeCount = students
              .where((student) => student.isActive)
              .length;

          final disabledCount = students.length - activeCount;

          return Column(
            children: [
              // STUDENT STATISTICS
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        title: 'Total Students',
                        count: students.length,
                        color: primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: 'Active',
                        count: activeCount,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: 'Disabled',
                        count: disabledCount,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),

              // STUDENT LIST
              Expanded(
                child: students.isEmpty
                    ? const Center(child: Text('No students registered yet.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];

                          return _studentCard(context, student);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _studentCard(BuildContext context, UserModel student) {
    final active = student.isActive;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: const Color(0xFFE1E9FF),
              child: Text(
                student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student.email,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        active ? 'Active' : 'Disabled',
                        style: TextStyle(
                          color: active ? Colors.green : Colors.red,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Switch(
              value: active,
              activeThumbColor: primary,
              onChanged: (value) {
                _changeStudentStatus(context, student, value);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _changeStudentStatus(
    BuildContext context,
    UserModel student,
    bool isActive,
  ) {
    final updated = MockData.adminSetUserActive(
      email: student.email,
      isActive: isActive,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? '${student.name} account ${isActive ? "activated" : "disabled"}.'
              : 'Could not update student account.',
        ),
      ),
    );
  }
}
