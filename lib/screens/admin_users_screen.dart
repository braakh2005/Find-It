
import 'package:flutter/material.dart';

import '../repositories/report_repository.dart';

class AdminUsersScreen extends StatefulWidget {
  final String adminEmail;

  const AdminUsersScreen({
    super.key,
    required this.adminEmail,
  });

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  static const Color primary = Color(0xFF2862E9);

  final ReportRepository _repository = ReportRepository();

  List<Map<String, dynamic>> students = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  // جلب الطلاب من قاعدة البيانات
  Future<void> _loadStudents() async {
    try {
      final result = await _repository.getStudentsFromDatabase(
        adminEmail: widget.adminEmail,
      );

      if (!mounted) return;

      setState(() {
        students = result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // تغيير حالة حساب الطالب
  Future<void> _changeStudentStatus(
      Map<String, dynamic> student,
      bool isActive,
      ) async {
    final updated = await _repository.adminSetStudentActiveInDatabase(
      adminEmail: widget.adminEmail,
      studentEmail: student['email'].toString(),
      isActive: isActive,
    );

    if (!mounted) return;

    if (updated) {
      await _loadStudents();
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? '${student['name']} account ${isActive ? "activated" : "disabled"}.'
              : 'Could not update student account.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = students
        .where((student) => student['isActive'] == true)
        .length;

    final disabledCount = students.length - activeCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text(
          'Manage Students',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadStudents,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 10),
              const Text('Could not load students.'),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadStudents,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : Column(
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
                ? const Center(
              child: Text('No students registered yet.'),
            )
                : ListView.builder(
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];

                return _studentCard(student);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 8,
      ),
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
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentCard(Map<String, dynamic> student) {
    final active = student['isActive'] == true;

    final name = student['name'].toString();
    final email = student['email'].toString();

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
                name.isNotEmpty ? name[0].toUpperCase() : 'S',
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
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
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
                _changeStudentStatus(student, value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
