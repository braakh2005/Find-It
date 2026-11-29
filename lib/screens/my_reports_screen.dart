
import 'package:flutter/material.dart';

import '../repositories/report_repository.dart';
import 'item_details_screen.dart';

class MyReportsScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const MyReportsScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  static const Color blue = Color(0xFF2563EB);
  static const Color dark = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);

  final ReportRepository _reportRepository = ReportRepository();

  String _selectedType = 'ALL';

  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;

  static const List<String> _categories = [
    'Personal Items',
    'Books & Stationery',
    'Electronics',
    'Bags',
    'ID Cards',
    'Keys',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  // جلب تقارير المستخدم من قاعدة البيانات.
  Future<void> _loadReports() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final result =
      await _reportRepository.getReportsFromDatabaseByOwner(
        widget.userEmail,
      );

      final loadedReports = result.map((report) {
        return Map<String, dynamic>.from(report.toMap());
      }).toList();

      if (!mounted) return;

      setState(() {
        _reports = loadedReports;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Could not load your reports.');
    }
  }

  // التقارير حسب الفلتر المختار.
  List<Map<String, dynamic>> get _myReports {
    return _reports.where((report) {
      final type = (report['type'] ?? '').toString().toUpperCase();

      return _selectedType == 'ALL' || type == _selectedType;
    }).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // فتح تفاصيل التقرير.
  Future<void> _openDetails(Map<String, dynamic> report) async {
    final id = report['id']?.toString();

    if (id == null || id.isEmpty) {
      _showMessage('This report has an invalid ID.');
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailsScreen(
          reportId: id,
          currentUserEmail: widget.userEmail,
        ),
      ),
    );

    if (mounted) {
      await _loadReports();
    }
  }

  Widget _filterChip(String label, String value) {
    final selected = _selectedType == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: blue,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? blue : const Color(0xFFE2E8F0),
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : muted,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) {
          setState(() {
            _selectedType = value;
          });
        },
      ),
    );
  }

  Widget _statusBadge(String status) {
    final Color bg;
    final Color fg;

    switch (status) {
      case 'Returned':
      case 'Handed Over':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF166534);
        break;
      default:
        bg = const Color(0xFFDBEAFE);
        fg = blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // بطاقة التقرير.
  Widget _reportCard(Map<String, dynamic> report) {
    final title = (report['title'] ?? 'Untitled item').toString();
    final type = (report['type'] ?? 'LOST').toString().toUpperCase();
    final category = (report['category'] ?? 'Other').toString();
    final location = (report['location'] ?? 'Unknown location').toString();

    final status = (
        report['reportStatus'] ??
            report['status'] ??
            'Active'
    ).toString();

    final emoji = (report['emoji'] ?? '📦').toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(report),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 78,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 34),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _statusBadge(type),
                            _statusBadge(status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: const TextStyle(
                            color: dark,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category,
                          style: const TextStyle(
                            color: blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: muted,
                              size: 15,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: muted,
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editReport(report),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 18,
                      ),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: blue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _deleteReport(report),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                      ),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // تعديل التقرير في قاعدة البيانات.
  Future<void> _editReport(Map<String, dynamic> report) async {
    final titleController = TextEditingController(
      text: (report['title'] ?? '').toString(),
    );

    final descriptionController = TextEditingController(
      text: (report['description'] ?? '').toString(),
    );

    final locationController = TextEditingController(
      text: (report['location'] ?? '').toString(),
    );

    String category = (report['category'] ?? 'Other').toString();

    if (!_categories.contains(category)) {
      category = 'Other';
    }

    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Report'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Item name',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter an item name';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a description';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a location';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        items: _categories.map((item) {
                          return DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          if (newValue != null) {
                            setDialogState(() {
                              category = newValue;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      try {
        final success =
        await _reportRepository.updateReportInDatabase(
          reportId: report['id'].toString(),
          currentUserEmail: widget.userEmail,
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          location: locationController.text.trim(),
          category: category,
        );

        if (mounted) {
          if (success) {
            await _loadReports();
            _showMessage('Report updated.');
          } else {
            _showMessage('Could not update report.');
          }
        }
      } catch (e) {
        if (mounted) {
          _showMessage('An error occurred while updating the report.');
        }
      }
    }

    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
  }

  // حذف التقرير من قاعدة البيانات.
  Future<void> _deleteReport(Map<String, dynamic> report) async {
    final title = (report['title'] ?? 'this report').toString();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Report?'),
        content: Text('Do you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final success =
      await _reportRepository.deleteReportFromDatabase(
        reportId: report['id'].toString(),
        currentUserEmail: widget.userEmail,
      );

      if (mounted) {
        if (success) {
          await _loadReports();
          _showMessage('Report deleted.');
        } else {
          _showMessage('Could not delete report.');
        }
      }
    } catch (e) {
      if (mounted) {
        _showMessage('An error occurred while deleting the report.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reports = _myReports;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text(
          'My Reports',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${reports.length} report${reports.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 14,
                    ),
                  ),
                ),
                _filterChip('All', 'ALL'),
                _filterChip('Lost', 'LOST'),
                _filterChip('Found', 'FOUND'),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : reports.isEmpty
                ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 60,
                      color: Color(0xFF94A3B8),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'No reports found',
                      style: TextStyle(
                        color: dark,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Reports you create will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadReports,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  24,
                ),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  return _reportCard(reports[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
