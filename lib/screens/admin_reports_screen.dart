import 'package:flutter/material.dart';

import '../data/mock_data.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _filter = 'ALL';

  static const Color primary = Color(0xFF2862E9);

  List<Map<String, dynamic>> _filteredReports() {
    if (_filter == 'ALL') {
      return MockData.reports.reversed.toList();
    }

    return MockData.reports
        .where((report) {
          return report['type'] == _filter;
        })
        .toList()
        .reversed
        .toList();
  }

  Future<void> _deleteReport(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Report'),
        content: const Text('Are you sure you want to delete this report?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final deleted = MockData.adminDeleteReport(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted
                ? 'Report deleted successfully.'
                : 'Could not delete report.',
          ),
        ),
      );
    }
  }

  void _changeStatus(String id, String status) {
    final updated = MockData.adminUpdateReportStatus(
      reportId: id,
      newStatus: status,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Report status updated to $status.'
              : 'Could not update report.',
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return Colors.green;
      case 'Hidden':
        return Colors.orange;
      case 'Rejected':
        return Colors.red;
      case 'Returned':
      case 'Handed Over':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text(
          'Manage Reports',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: AnimatedBuilder(
        animation: MockData.reportsNotifier,
        builder: (context, child) {
          final reports = _filteredReports();

          return Column(
            children: [
              // FILTER BUTTONS
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _filterButton('ALL'),
                    const SizedBox(width: 8),
                    _filterButton('LOST'),
                    const SizedBox(width: 8),
                    _filterButton('FOUND'),
                  ],
                ),
              ),

              // REPORT LIST
              Expanded(
                child: reports.isEmpty
                    ? const Center(child: Text('No reports available.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          final report = reports[index];

                          final id = report['id'].toString();
                          final status = (report['reportStatus'] ?? 'Active')
                              .toString();

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 13),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: const Color(
                                          0xFFE1E9FF,
                                        ),
                                        child: Text(
                                          report['emoji'] ?? '📦',
                                          style: const TextStyle(fontSize: 20),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              report['title'] ?? '',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              '${report['type']} • ${report['category']}',
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'DELETE') {
                                            _deleteReport(id);
                                          } else {
                                            _changeStatus(id, value);
                                          }
                                        },
                                        itemBuilder: (context) => const [
                                          PopupMenuItem(
                                            value: 'Active',
                                            child: Text('Activate'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Hidden',
                                            child: Text('Hide Report'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Rejected',
                                            child: Text('Reject Report'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Returned',
                                            child: Text('Mark as Returned'),
                                          ),
                                          PopupMenuItem(
                                            value: 'Handed Over',
                                            child: Text('Mark as Handed Over'),
                                          ),
                                          PopupMenuDivider(),
                                          PopupMenuItem(
                                            value: 'DELETE',
                                            child: Text(
                                              'Delete Report',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  Text(
                                    report['description'] ?? '',
                                    style: const TextStyle(fontSize: 12),
                                  ),

                                  const SizedBox(height: 8),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          report['location'] ?? '',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'By: ${report['reportedBy'] ?? 'Unknown'}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _statusColor(status)
                                              .withValues(alpha: 0.10),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          status,
                                          style: TextStyle(
                                            color: _statusColor(status),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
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

  Widget _filterButton(String value) {
    final selected = _filter == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filter = value;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? primary : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? primary : Colors.grey.shade300,
            ),
          ),
          child: Text(
            value == 'ALL' ? 'All' : value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
