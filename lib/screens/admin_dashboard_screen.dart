
import 'package:flutter/material.dart';

import '../db/database_service.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';
import 'admin_claims_screen.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String adminName;
  final String adminEmail;

  const AdminDashboardScreen({
    super.key,
    required this.adminName,
    required this.adminEmail,
  });

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const Color primary = Color(0xFF2862E9);
  static const Color background = Color(0xFFF7F8FC);

  bool _isLoading = true;
  String? _errorMessage;

  Map<String, int> _statistics = {
    'totalReports': 0,
    'students': 0,
    'lost': 0,
    'found': 0,
    'active': 0,
    'hidden': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  int _toInt(dynamic value) {
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> _loadStatistics() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    dynamic conn;

    try {
      conn = await DatabaseService.getConnection();

      final safeEmail = widget.adminEmail
          .trim()
          .toLowerCase()
          .replaceAll("'", "''");

      // التحقق من أن الحساب الحالي أدمن ونشط.
      final adminResult = await conn.execute('''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$safeEmail'
          AND role = 'admin'
          AND is_active = 1
        LIMIT 1
      ''');

      if (adminResult.rows.isEmpty) {
        throw StateError(
          'Admin account was not found or is inactive.',
        );
      }

      // جلب إحصائيات التقارير من قاعدة البيانات.
      final reportsResult = await conn.execute('''
        SELECT
          COUNT(*) AS total_reports,

          COALESCE(
            SUM(CASE WHEN type = 'LOST' THEN 1 ELSE 0 END),
            0
          ) AS lost_count,

          COALESCE(
            SUM(CASE WHEN type = 'FOUND' THEN 1 ELSE 0 END),
            0
          ) AS found_count,

          COALESCE(
            SUM(CASE WHEN status = 'Active' THEN 1 ELSE 0 END),
            0
          ) AS active_count,

          COALESCE(
            SUM(CASE WHEN status = 'Hidden' THEN 1 ELSE 0 END),
            0
          ) AS hidden_count

        FROM reports
      ''');

      // جلب عدد الطلاب.
      final studentsResult = await conn.execute('''
        SELECT COUNT(*) AS students_count
        FROM users
        WHERE role = 'student'
      ''');

      final reportData = reportsResult.rows.first.assoc();
      final studentData = studentsResult.rows.first.assoc();

      final loadedStatistics = <String, int>{
        'totalReports': _toInt(reportData['total_reports']),
        'students': _toInt(studentData['students_count']),
        'lost': _toInt(reportData['lost_count']),
        'found': _toInt(reportData['found_count']),
        'active': _toInt(reportData['active_count']),
        'hidden': _toInt(reportData['hidden_count']),
      };

      if (!mounted) return;

      setState(() {
        _statistics = loadedStatistics;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    } finally {
      if (conn != null) {
        await conn.close();
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to log out?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'FindIt Admin',
          style: TextStyle(
            color: Color(0xFF172033),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh statistics',
            onPressed: _isLoading ? null : _loadStatistics,
            icon: const Icon(
              Icons.refresh,
              color: primary,
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(
              Icons.logout,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _loadStatistics,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            // ADMIN WELCOME
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          widget.adminName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 19,
                          ),
                        ),
                        Text(
                          widget.adminEmail,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Dashboard Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 35),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_errorMessage != null)
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Could not load dashboard statistics.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _loadStatistics,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
                // STATISTICS
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        title: 'Total Reports',
                        value: _statistics['totalReports']!,
                        icon: Icons.inventory_2_outlined,
                        color: primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: 'Students',
                        value: _statistics['students']!,
                        icon: Icons.people_outline,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        title: 'Lost Items',
                        value: _statistics['lost']!,
                        icon: Icons.search_off,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: 'Found Items',
                        value: _statistics['found']!,
                        icon: Icons.inventory_outlined,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        title: 'Active',
                        value: _statistics['active']!,
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: 'Hidden',
                        value: _statistics['hidden']!,
                        icon: Icons.visibility_off_outlined,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ],

            const SizedBox(height: 28),

            const Text(
              'Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            // MANAGE REPORTS
            _managementTile(
              icon: Icons.inventory_2_outlined,
              title: 'Manage Reports',
              subtitle: 'View, hide, reject or delete reports',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminReportsScreen(
                      adminEmail: widget.adminEmail,
                    ),
                  ),
                ).then((_) => _loadStatistics());
              },
            ),

            const SizedBox(height: 12),

            // MANAGE CLAIMS
            _managementTile(
              icon: Icons.assignment_outlined,
              title: 'Manage Claims',
              subtitle: 'Review, approve or reject student claims',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminClaimsScreen(
                      adminEmail: widget.adminEmail,
                    ),
                  ),
                ).then((_) => _loadStatistics());
              },
            ),

            const SizedBox(height: 12),

            // MANAGE STUDENTS
            _managementTile(
              icon: Icons.people_outline,
              title: 'Manage Students',
              subtitle: 'View and manage student accounts',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminUsersScreen(
                      adminEmail: widget.adminEmail,
                    ),
                  ),
                ).then((_) => _loadStatistics());
              },
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'FindIt Administration Panel',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(height: 13),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _managementTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE1E9FF),
          child: Icon(icon, color: primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
