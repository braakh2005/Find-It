
import 'dart:io';

import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../repositories/report_repository.dart';

class ItemDetailsScreen extends StatefulWidget {
  final String reportId;
  final String currentUserEmail;

  const ItemDetailsScreen({
    super.key,
    required this.reportId,
    required this.currentUserEmail,
  });

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final ReportRepository _repository = ReportRepository();

  ReportModel? _report;
  List<String> _foundEmails = [];
  List<String> _claimedEmails = [];
  Map<String, String> _userNames = {};

  bool _isLoading = true;
  String? _error;
  bool _isProcessing = false;

  bool get _isOwner {
    final report = _report;
    if (report == null) return false;

    return report.ownerEmail.trim().toLowerCase() ==
        widget.currentUserEmail.trim().toLowerCase();
  }

  bool get _isLost => _report?.type.toUpperCase() == 'LOST';

  bool get _isActive => _report?.reportStatus == 'Active';

  bool get _itemHasBeenFound => _foundEmails.isNotEmpty;

  bool get _alreadyClaimed {
    final email = widget.currentUserEmail.trim().toLowerCase();

    return _claimedEmails.any(
          (claimedEmail) => claimedEmail.trim().toLowerCase() == email,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  // تحميل التقرير وبيانات المطالبات من قاعدة البيانات.
  Future<void> _loadDetails() async {
    try {
      final report =
      await _repository.getReportFromDatabaseById(widget.reportId);

      if (report == null) {
        if (!mounted) return;

        setState(() {
          _report = null;
          _isLoading = false;
          _error = null;
        });
        return;
      }

      final foundEmails =
      await _repository.getFoundByEmails(widget.reportId);

      final claimedEmails =
      await _repository.getClaimedEmails(widget.reportId);

      final allEmails = {...foundEmails, ...claimedEmails};
      final names = <String, String>{};

      for (final email in allEmails) {
        names[email] = await _repository.getUserNameByEmail(email);
      }

      if (!mounted) return;

      setState(() {
        _report = report;
        _foundEmails = foundEmails;
        _claimedEmails = claimedEmails;
        _userNames = names;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = 'Could not load item details. Please try again.';
      });
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  // تحديث البيانات بعد أي عملية.
  Future<void> _refresh() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    await _loadDetails();
  }

  // تسجيل أن المستخدم وجد العنصر المفقود.
  Future<void> _onFoundLostItemPressed() async {
    if (_report == null || _isProcessing) return;

    if (_isOwner) {
      _showMessage('You cannot find your own reported item.');
      return;
    }

    if (!_isLost || !_isActive) {
      _showMessage('This item is not available.');
      return;
    }

    if (_itemHasBeenFound) {
      _showMessage('This item has already been found.');
      return;
    }

    if (widget.currentUserEmail.trim().isEmpty) {
      _showMessage('Invalid user account.');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final success = await _repository.markLostItemFound(
        reportId: widget.reportId,
        currentUserEmail: widget.currentUserEmail,
      );

      if (!mounted) return;

      if (success) {
        await _refresh();
        _showMessage('Thank you! The owner has been notified.');
      } else {
        _showMessage('Unable to update this report.');
      }
    } catch (e) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // صاحب البلاغ يحدد أن العنصر عاد إليه.
  Future<void> _onReturnedPressed() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final success = await _repository.markLostItemReturned(
        reportId: widget.reportId,
        currentUserEmail: widget.currentUserEmail,
      );

      if (!mounted) return;

      if (success) {
        await _refresh();
        _showMessage('Great! Your item has been marked as returned.');
      } else {
        _showMessage('Unable to update this report.');
      }
    } catch (e) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // المطالبة بعنصر موجود.
  Future<void> _onFoundItemPressed() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final success = await _repository.claimFoundItem(
        reportId: widget.reportId,
        currentUserEmail: widget.currentUserEmail,
      );

      if (!mounted) return;

      if (success) {
        await _refresh();
        _showMessage(
          'Thank you! The report owner can see that you claimed this item.',
        );
      } else {
        _showMessage('You cannot perform this action on this report.');
      }
    } catch (e) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // صاحب العنصر يختار الشخص الذي سيسلمه إليه.
  Future<void> _onHandOverPressed() async {
    if (_isProcessing) return;

    if (_claimedEmails.isEmpty) {
      _showMessage('No users have claimed this item yet.');
      return;
    }

    String selectedEmail = _claimedEmails.first;

    final recipientEmail = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Hand over item'),
              content: DropdownButtonFormField<String>(
                initialValue: selectedEmail,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Select recipient',
                  border: OutlineInputBorder(),
                ),
                items: _claimedEmails.map((email) {
                  final name = _userNames[email] ?? email;

                  return DropdownMenuItem<String>(
                    value: email,
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      selectedEmail = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, selectedEmail);
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );

    if (recipientEmail == null || !mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final success = await _repository.markFoundItemHandedOver(
        reportId: widget.reportId,
        currentUserEmail: widget.currentUserEmail,
        recipientEmail: recipientEmail,
      );

      if (!mounted) return;

      if (success) {
        await _refresh();
        _showMessage('The item has been marked as handed over.');
      } else {
        _showMessage('Unable to hand over this item.');
      }
    } catch (e) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // عرض صورة البلاغ داخل صفحة التفاصيل فقط.
  Widget _buildReportImage(ReportModel report) {
    final imagePath = report.imagePath;

    // إذا لم يوجد مسار للصورة، نعرض الرمز التعبيري.
    if (imagePath == null || imagePath.trim().isEmpty) {
      return _buildEmojiFallback(report.emoji);
    }

    final imageFile = File(imagePath);

    // التأكد من وجود الصورة على الجهاز.
    if (!imageFile.existsSync()) {
      return _buildEmojiFallback(report.emoji);
    }

    return Image.file(
      imageFile,
      width: double.infinity,
      height: 220,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildEmojiFallback(report.emoji);
      },
    );
  }

  // الصورة البديلة عند عدم توفر صورة البلاغ.
  Widget _buildEmojiFallback(String emoji) {
    return Container(
      width: double.infinity,
      height: 220,
      alignment: Alignment.center,
      color: Colors.white,
      child: Text(
        emoji.isEmpty ? '📦' : emoji,
        style: const TextStyle(fontSize: 90),
      ),
    );
  }

  // عرض الأشخاص الذين وجدوا العنصر المفقود.
  Widget _buildFoundBySection() {
    final finderNames = _foundEmails.map((email) {
      return _userNames[email] ?? email;
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F7ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFB7E7CA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Color(0xFF16856B),
              ),
              SizedBox(width: 8),
              Text(
                'Item Found!',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF137A4B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...finderNames.map((name) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    color: Color(0xFF16856B),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Found by: $name',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          const Text(
            'The owner can now contact the finder to arrange '
                'the return of the item.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: AppBar(
          title: const Text('Item Details'),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF3156A3),
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Item Details'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final report = _report;

    if (report == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Item Details'),
        ),
        body: const Center(
          child: Text('This report could not be found.'),
        ),
      );
    }

    final title = report.title.isEmpty
        ? 'Untitled item'
        : report.title;

    final description = report.description.isEmpty
        ? 'No description provided.'
        : report.description;

    final category = report.category.isEmpty
        ? 'Other'
        : report.category;

    final location = report.location.isEmpty
        ? 'Unknown location'
        : report.location;

    final date = report.date.isEmpty
        ? 'Not specified'
        : report.date;

    final time = report.time.isEmpty
        ? 'Not specified'
        : report.time;

    final type = report.type.toUpperCase();
    final status = report.reportStatus;

    final reportedBy = report.reportedBy.isEmpty
        ? 'Unknown'
        : report.reportedBy;

    final emoji = report.emoji.isEmpty
        ? '📦'
        : report.emoji;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Item Details'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172B4D),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // عرض صورة البلاغ هنا فقط.
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: _buildReportImage(report),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172B4D),
                  ),
                ),
              ),
              _tag(
                type,
                _isLost
                    ? const Color(0xFFFFE8E5)
                    : const Color(0xFFDDF6E9),
                _isLost
                    ? const Color(0xFFB93828)
                    : const Color(0xFF137A4B),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Text(
                'Status: ',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              _tag(
                status,
                status == 'Active'
                    ? const Color(0xFFE1E9FF)
                    : const Color(0xFFE8E8E8),
                status == 'Active'
                    ? const Color(0xFF3156A3)
                    : Colors.black54,
              ),
            ],
          ),

          const SizedBox(height: 24),

          _infoCard(
            icon: Icons.category_outlined,
            label: 'Category',
            value: category,
          ),

          _infoCard(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: location,
          ),

          _infoCard(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: date,
          ),

          _infoCard(
            icon: Icons.access_time,
            label: 'Time',
            value: time,
          ),

          _infoCard(
            icon: Icons.person_outline,
            label: 'Reported by',
            value: reportedBy,
          ),

          const SizedBox(height: 20),

          const Text(
            'Description',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (_isLost && _itemHasBeenFound)
            _buildFoundBySection(),

          const SizedBox(height: 20),

          // المستخدم الآخر يستطيع الإبلاغ عن العثور على العنصر.
          if (!_isOwner && _isLost && _isActive && !_itemHasBeenFound)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : _onFoundLostItemPressed,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('I Found This Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16856B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          // صاحب البلاغ يستطيع تحديد أن العنصر عاد إليه.
          if (_isOwner && _isLost && _isActive)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : _onReturnedPressed,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark as Returned'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16856B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          // المستخدم يستطيع المطالبة بعنصر موجود.
          if (!_isOwner && !_isLost && _isActive && !_alreadyClaimed)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : _onFoundItemPressed,
                icon: const Icon(Icons.front_hand_outlined),
                label: const Text('Claim This Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3156A3),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          if (!_isOwner && !_isLost && _isActive && _alreadyClaimed)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'You have already claimed this item.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),

          // صاحب البلاغ يستطيع تسليم العنصر لأحد المطالبين به.
          if (_isOwner && !_isLost && _isActive)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : _onHandOverPressed,
                icon: const Icon(Icons.handshake_outlined),
                label: const Text('Hand Over Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16856B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          if (!_isActive)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'This report is no longer active.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),

          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF3156A3),
                ),
              ),
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF3156A3),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(
      String label,
      Color background,
      Color foreground,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}
