
import 'package:flutter/material.dart';

import '../repositories/report_repository.dart';

class AdminClaimsScreen extends StatefulWidget {
  final String adminEmail;

  const AdminClaimsScreen({
    super.key,
    required this.adminEmail,
  });

  @override
  State<AdminClaimsScreen> createState() =>
      _AdminClaimsScreenState();
}

class _AdminClaimsScreenState extends State<AdminClaimsScreen> {
  final ReportRepository _repository = ReportRepository();

  static const Color primary = Color(0xFF2862E9);

  List<Map<String, dynamic>> _claims = [];

  String _filter = 'ALL';

  bool _isLoading = true;
  String? _error;
  String? _processingId;

  @override
  void initState() {
    super.initState();
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final claims = await _repository.getAllClaimsFromDatabase(
        adminEmail: widget.adminEmail,
      );

      if (!mounted) return;

      setState(() {
        _claims = claims;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = 'Could not load claims. Please try again.';
      });
    }
  }

  List<Map<String, dynamic>> get _filteredClaims {
    if (_filter == 'ALL') return _claims;

    return _claims.where((claim) {
      return claim['claim_status'] == _filter;
    }).toList();
  }

  Future<void> _updateClaim(
      String claimId,
      String status,
      ) async {
    if (_processingId != null) return;

    setState(() {
      _processingId = claimId;
    });

    try {
      final success = await _repository.adminUpdateClaimStatus(
        adminEmail: widget.adminEmail,
        claimId: claimId,
        newStatus: status,
      );

      if (!mounted) return;

      if (success) {
        await _loadClaims();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Claim $status successfully.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not update this claim. It may already be processed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingId = null;
        });
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? primary : Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? primary : Colors.grey.shade300,
            ),
          ),
          child: Text(
            value == 'ALL' ? 'All' : value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClaimCard(Map<String, dynamic> claim) {
    final id = claim['claim_id'].toString();
    final status = claim['claim_status'].toString();
    final type = claim['claim_type'].toString();

    final isPending = status == 'Pending';
    final isFoundReport = type == 'FOUND';

    final studentName =
        claim['student_name']?.toString() ?? 'Unknown Student';

    final studentEmail =
        claim['student_email']?.toString() ?? '';

    final reportTitle =
        claim['report_title']?.toString() ?? 'Unknown Item';

    final processing = _processingId == id;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE1E9FF),
                  child: Icon(
                    isFoundReport
                        ? Icons.search
                        : Icons.front_hand_outlined,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reportTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Claim #$id',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: _statusColor(status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            _infoRow('Student', studentName),
            _infoRow('Email', studentEmail),
            _infoRow(
              'Request type',
              isFoundReport
                  ? 'Found a lost item'
                  : 'Claimed a found item',
            ),
            _infoRow(
              'Report type',
              claim['report_type']?.toString() ?? '',
            ),

            const SizedBox(height: 15),

            if (isPending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: processing
                          ? null
                          : () => _updateClaim(id, 'Rejected'),
                      icon: const Icon(Icons.close, size: 17),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: processing
                          ? null
                          : () => _updateClaim(id, 'Approved'),
                      icon: const Icon(Icons.check, size: 17),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

            if (processing)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claims = _filteredClaims;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text(
          'Manage Claims',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadClaims,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loadClaims,
              child: const Text('Try Again'),
            ),
          ],
        ),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _filterButton('ALL'),
                const SizedBox(width: 6),
                _filterButton('Pending'),
                const SizedBox(width: 6),
                _filterButton('Approved'),
                const SizedBox(width: 6),
                _filterButton('Rejected'),
              ],
            ),
          ),
          Expanded(
            child: claims.isEmpty
                ? const Center(
              child: Text('No claims available.'),
            )
                : RefreshIndicator(
              onRefresh: _loadClaims,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                ),
                itemCount: claims.length,
                itemBuilder: (context, index) {
                  return _buildClaimCard(claims[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
