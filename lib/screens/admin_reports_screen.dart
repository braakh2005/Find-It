import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AdminReportsScreen extends StatefulWidget {
  final String adminEmail;

  const AdminReportsScreen({
    super.key,
    required this.adminEmail,
  });

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _filter = 'ALL';

  static const Color primary = Color(0xFF2862E9);

  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.get(
        '/reports/admin/reports?adminEmail=${Uri.encodeComponent(widget.adminEmail.trim())}',
      );

      if (response['success'] != true) {
        throw Exception(
          response['message']?.toString() ?? 'Failed to load reports',
        );
      }

      final rawReports = response['reports'];

      if (rawReports is! List) {
        throw Exception('Invalid reports response from server');
      }

      final loadedReports = rawReports
          .whereType<Map>()
          .map((report) => Map<String, dynamic>.from(report))
          .toList();

      if (!mounted) return;

      setState(() {
        _reports = loadedReports;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _filteredReports() {
    if (_filter == 'ALL') {
      return _reports;
    }

    return _reports.where((report) {
      return report['type'].toString().toUpperCase() == _filter;
    }).toList();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _deleteReport(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Report'),
        content: const Text(
          'Are you sure you want to delete this report?',
        ),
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

    if (confirm != true) return;

    try {
      final reportId = int.tryParse(id);

      if (reportId == null) {
        _showMessage('Invalid report ID.');
        return;
      }

      final response = await ApiService.delete(
        '/reports/admin/reports/$reportId',
        {'adminEmail': widget.adminEmail.trim()},
      );

      if (response['success'] != true) {
        throw Exception(
          response['message']?.toString() ?? 'Could not delete report',
        );
      }

      await _loadReports();
      _showMessage('Report deleted successfully.');
    } catch (e) {
      _showMessage('Could not delete report: $e');
    }
  }

  Future<void> _changeStatus(String id, String status) async {
    const allowedStatuses = [
      'Active',
      'Hidden',
      'Rejected',
      'Returned',
      'Handed Over',
    ];

    if (!allowedStatuses.contains(status)) {
      _showMessage('Invalid report status.');
      return;
    }

    try {
      final reportId = int.tryParse(id);

      if (reportId == null) {
        _showMessage('Invalid report ID.');
        return;
      }

      final response = await ApiService.patch(
        '/reports/admin/reports/$reportId/status',
        {
          'adminEmail': widget.adminEmail.trim(),
          'status': status,
        },
      );

      if (response['success'] != true) {
        throw Exception(
          response['message']?.toString() ?? 'Could not update report',
        );
      }

      await _loadReports();
      _showMessage('Report status updated to $status.');
    } catch (e) {
      _showMessage('Could not update report: $e');
    }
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
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadReports,
            icon: const Icon(
              Icons.refresh,
              color: primary,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadReports,
        child: Column(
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
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : _errorMessage != null
                  ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 80),
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Could not load reports.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  Center(
                    child: ElevatedButton(
                      onPressed: _loadReports,
                      child: const Text('Try Again'),
                    ),
                  ),
                ],
              )
                  : _filteredReports().isEmpty
                  ? ListView(
                physics:
                const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 100),
                  Center(
                    child: Text('No reports available.'),
                  ),
                ],
              )
                  : ListView.builder(
                physics:
                const AlwaysScrollableScrollPhysics(),
                padding:
                const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filteredReports().length,
                itemBuilder: (context, index) {
                  final report = _filteredReports()[index];
                  final id = report['id'].toString();
                  final status =
                  (report['reportStatus'] ?? 'Active')
                      .toString();

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 13),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                const Color(0xFFE1E9FF),
                                child: Text(
                                  report['emoji']?.toString() ??
                                      '📦',
                                  style: const TextStyle(
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      report['title']
                                          ?.toString() ??
                                          '',
                                      style: const TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      '${report['type']} • ${report['category'] ?? 'Other'}',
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
                                itemBuilder: (context) =>
                                const [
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
                                    child:
                                    Text('Reject Report'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Returned',
                                    child: Text(
                                      'Mark as Returned',
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'Handed Over',
                                    child: Text(
                                      'Mark as Handed Over',
                                    ),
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
                            report['description']?.toString() ??
                                '',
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
                                  report['location']
                                      ?.toString() ??
                                      '',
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
                              Expanded(
                                child: Text(
                                  'By: ${report['reportedBy'] ?? 'Unknown'}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              Container(
                                padding:
                                const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusColor(status)
                                      .withValues(alpha: 0.10),
                                  borderRadius:
                                  BorderRadius.circular(20),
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
        ),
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
