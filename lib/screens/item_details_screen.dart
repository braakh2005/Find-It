import 'package:flutter/material.dart';

import '../data/mock_data.dart';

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
  Map<String, dynamic>? get _report {
    return MockData.getReportById(widget.reportId);
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _isOwner {
    final report = _report;
    if (report == null) return false;

    final ownerEmail = (report['ownerEmail'] ?? '')
        .toString()
        .trim()
        .toLowerCase();

    return ownerEmail == widget.currentUserEmail.trim().toLowerCase();
  }

  // Get users who found the lost item.
  List<String> _getFoundByEmails() {
    final report = _report;
    if (report == null) return [];

    final value = report['foundByEmails'];

    if (value is List) {
      return value.map((email) => email.toString()).toList();
    }

    return [];
  }

  // Yousef or another user marks a LOST item as found.
  void _onFoundLostItemPressed() {
    final report = _report;

    if (report == null) return;

    if (_isOwner) {
      _showMessage('You cannot find your own reported item.');
      return;
    }

    if (report['type'] != 'LOST' || report['reportStatus'] != 'Active') {
      _showMessage('This item is not available.');
      return;
    }

    final email = widget.currentUserEmail.trim().toLowerCase();

    final foundEmails = _getFoundByEmails();

    if (foundEmails.isNotEmpty) {
      _showMessage('This item has already been found.');
      return;
    }

    if (email.isEmpty) {
      _showMessage('Invalid user account.');
      return;
    }

    foundEmails.add(email);

    report['foundByEmails'] = foundEmails;

    // Notify other screens that the report has changed.
    MockData.reportsNotifier.value++;

    _refresh();

    final user = MockData.getUserByEmail(email);
    final finderName = user?.name ?? 'Unknown User';

    _showMessage('Thank you $finderName! The owner has been notified.');
  }

  // Owner marks the lost item as returned.
  void _onReturnedPressed() {
    final success = MockData.markLostItemReturned(
      reportId: widget.reportId,
      currentUserEmail: widget.currentUserEmail,
    );

    _refresh();

    _showMessage(
      success
          ? 'Great! Your item has been marked as returned.'
          : 'Unable to update this report.',
    );
  }

  // Claim an existing item listed as FOUND.
  void _onFoundItemPressed() {
    final success = MockData.claimFoundItem(
      reportId: widget.reportId,
      currentUserEmail: widget.currentUserEmail,
    );

    _refresh();

    _showMessage(
      success
          ? 'Thank you! The report owner can see that you claimed this item.'
          : 'You cannot perform this action on this report.',
    );
  }

  // The owner of a FOUND report hands the item to a claimant.
  Future<void> _onHandOverPressed() async {
    final claimedEmails = MockData.getClaimedEmails(widget.reportId);

    if (claimedEmails.isEmpty) {
      _showMessage('No users have claimed this item yet.');
      return;
    }

    String selectedEmail = claimedEmails.first;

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
                items: claimedEmails.map((email) {
                  return DropdownMenuItem<String>(
                    value: email,
                    child: Text(email, overflow: TextOverflow.ellipsis),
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

    final success = MockData.markFoundItemHandedOver(
      reportId: widget.reportId,
      currentUserEmail: widget.currentUserEmail,
      recipientEmail: recipientEmail,
    );

    _refresh();

    _showMessage(
      success
          ? 'The item has been marked as handed over.'
          : 'Unable to hand over this item.',
    );
  }

  Widget _buildFoundBySection(List<String> foundEmails) {
    final finderNames = foundEmails.map((email) {
      final user = MockData.getUserByEmail(email);
      return user?.name ?? email;
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F7ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB7E7CA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF16856B)),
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
                  const Icon(Icons.person_outline, color: Color(0xFF16856B)),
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
            style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;

    if (report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Item Details')),
        body: const Center(child: Text('This report could not be found.')),
      );
    }

    final title = (report['title'] ?? 'Untitled item').toString();

    final description = (report['description'] ?? 'No description provided.')
        .toString();

    final category = (report['category'] ?? 'Other').toString();

    final location = (report['location'] ?? 'Unknown location').toString();

    final date = (report['date'] ?? 'Not specified').toString();

    final time = (report['time'] ?? 'Not specified').toString();

    final type = (report['type'] ?? 'LOST').toString().toUpperCase();

    final status = (report['reportStatus'] ?? 'Active').toString();

    final reportedBy = (report['reportedBy'] ?? 'Unknown').toString();

    final emoji = (report['emoji'] ?? '📦').toString();

    final isLost = type == 'LOST';
    final isActive = status == 'Active';

    final foundEmails = _getFoundByEmails();
    final itemHasBeenFound = foundEmails.isNotEmpty;

    final claimedEmails = MockData.getClaimedEmails(widget.reportId);

    final alreadyClaimed = claimedEmails.any(
      (email) =>
          email.trim().toLowerCase() ==
          widget.currentUserEmail.trim().toLowerCase(),
    );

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
          Container(
            height: 190,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 90)),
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
                isLost ? 'LOST' : 'FOUND',
                isLost ? const Color(0xFFFFE8E5) : const Color(0xFFDDF6E9),
                isLost ? const Color(0xFFB93828) : const Color(0xFF137A4B),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Text(
                'Status: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              _tag(
                status,
                status == 'Active'
                    ? const Color(0xFFE1E9FF)
                    : const Color(0xFFE8E8E8),
                status == 'Active' ? const Color(0xFF3156A3) : Colors.black54,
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

          _infoCard(icon: Icons.access_time, label: 'Time', value: time),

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
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ),

          const SizedBox(height: 16),

          // Show the name of the person who found the lost item.
          if (isLost && itemHasBeenFound) _buildFoundBySection(foundEmails),

          const SizedBox(height: 20),

          // Finder action for LOST reports.
          if (!_isOwner && isLost && isActive && !itemHasBeenFound)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _onFoundLostItemPressed,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('I Found This Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16856B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          // Owner can mark the item as returned.
          if (_isOwner && isLost && isActive)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _onReturnedPressed,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark as Returned'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16856B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          // Claim action for FOUND reports.
          if (!_isOwner && !isLost && isActive && !alreadyClaimed)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _onFoundItemPressed,
                icon: const Icon(Icons.front_hand_outlined),
                label: const Text('Claim This Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3156A3),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          if (!_isOwner && !isLost && isActive && alreadyClaimed)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'You have already claimed this item.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),

          // Owner action for FOUND reports.
          if (_isOwner && !isLost && isActive)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _onHandOverPressed,
                icon: const Icon(Icons.handshake_outlined),
                label: const Text('Hand Over Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16856B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

          if (!isActive)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'This report is no longer active.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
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
          Icon(icon, color: const Color(0xFF3156A3)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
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

  Widget _tag(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
