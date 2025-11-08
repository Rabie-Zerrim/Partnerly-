import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';
import 'partnership_form.dart';
import '../models/partnership.dart';
import '../models/company.dart';
import '../database/storage_helper.dart';
import '../service/pdf_service.dart';
import '../service/notification_service.dart';

class PartnershipDetails extends StatefulWidget {
  final Partnership partnership;

  const PartnershipDetails({
    super.key,
    required this.partnership,
  });

  @override
  State<PartnershipDetails> createState() => _PartnershipDetailsState();
}

class _PartnershipDetailsState extends State<PartnershipDetails> {
  late Partnership _partnership;
  List<Company> _associatedCompanies = [];
  bool _isLoading = true;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _partnership = widget.partnership;
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _loadAssociatedCompanies();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadAssociatedCompanies() async {
    if (_partnership.id != null) {
      final companies = await StorageHelper.instance.getCompaniesForPartnership(_partnership.id!);
      setState(() {
        _associatedCompanies = companies;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF4CAF50);
      case 'pending':
        return const Color(0xFFFF9800);
      default:
        return const Color(0xFFF44336);
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _partnership.partnerName,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) async {
              if (value == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PartnershipForm(partnership: _partnership),
                  ),
                );
                if (_partnership.id != null) {
                  final updated = await StorageHelper.instance.getPartnership(_partnership.id!);
                  if (updated != null) {
                    setState(() {
                      _partnership = updated;
                    });
                  }
                }
              } else if (value == 'archive') {
                _toggleArchiveStatus();
              } else if (value == 'export_pdf') {
                _exportToPdf();
              } else if (value == 'close') {
                _showCloseDialog();
              } else if (value == 'delete') {
                _showDeleteDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit Partnership')),
              PopupMenuItem(
                value: 'archive',
                child: Text(_partnership.isArchived ? 'Unarchive Partnership' : 'Archive Partnership'),
              ),
              const PopupMenuItem(value: 'export_pdf', child: Text('Export as PDF')),
              const PopupMenuItem(value: 'close', child: Text('Close Partnership')),
              const PopupMenuItem(value: 'delete', child: Text('Delete Partnership')),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6D3FAD), Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildPartnershipCard(),
              const SizedBox(height: 24),
              _buildCompaniesCard(),
            ],
          ),
        ),
      ),
    ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: pi / 2, // Downward
            emissionFrequency: 0.05,
            numberOfParticles: 30,
            gravity: 0.2,
            colors: const [
              Color(0xFF8B5CF6),
              Color(0xFF6366F1),
              Color(0xFF6D3FAD),
              Colors.white,
              Colors.purpleAccent,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPartnershipCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF8B5CF6),
                  radius: 30,
                  child: Text(
                    _partnership.partnerName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _partnership.partnerName,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (_partnership.isArchived)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.archive, size: 12, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'ARCHIVED',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _partnership.partnerType.toUpperCase(),
                          style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            // Partnership Status
            _buildInfoRow(Icons.info_outline, 'Status', _partnership.status, _getStatusColor(_partnership.status)),
            // Archive Status - Only show if archived
            if (_partnership.isArchived)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    const Icon(Icons.archive, color: Colors.orange),
                    const SizedBox(width: 8),
                    const Text('Archive Status:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'ARCHIVED',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            // Created Date
            _buildInfoRow(Icons.calendar_today, 'Created', _formatDate(_partnership.createdAt), null),
            // Expiry Date - Only show if set
            if (_partnership.expiryDate != null)
              _buildInfoRow(Icons.event_busy, 'Expires', _formatDate(_partnership.expiryDate!), null),
            if (_partnership.description?.isNotEmpty == true) 
              _buildInfoSection(Icons.description, 'Description', _partnership.description!),
            if (_partnership.email?.isNotEmpty == true)
              _buildInfoSection(Icons.email, 'Email', _partnership.email!),
            if (_partnership.phone?.isNotEmpty == true)
              _buildInfoSection(Icons.phone, 'Phone', _partnership.phone!),
            if (_partnership.address?.isNotEmpty == true)
              _buildInfoSection(Icons.location_on, 'Address', _partnership.address!),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color? statusColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1E293B)),
          const SizedBox(width: 8),
          Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          if (statusColor != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(value, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
            )
          else
            Text(value),
        ],
      ),
    );
  }

  Widget _buildInfoSection(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1E293B)),
              const SizedBox(width: 8),
              Text('$label:', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildCompaniesCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Associated Companies', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_associatedCompanies.isEmpty)
              const Text('No companies associated yet.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
            else
              ..._associatedCompanies.map((company) => ListTile(
                    leading: const Icon(Icons.business, color: Color(0xFF8B5CF6)),
                    title: Text(company.name),
                    subtitle: company.industry != null ? Text(company.industry!) : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                      onPressed: () => _removeCompany(company),
                    ),
                  )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _showAssociateCompanyDialog,
                icon: const Icon(Icons.add),
                label: const Text('Associate Company'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF8B5CF6)),
                  foregroundColor: const Color(0xFF8B5CF6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleArchiveStatus() async {
    // Determine the new archive status (opposite of current)
    final bool willBeArchived = !_partnership.isArchived;
    
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(willBeArchived ? 'Archive Partnership' : 'Unarchive Partnership'),
        content: Text(
          willBeArchived 
            ? 'Are you sure you want to archive "${_partnership.partnerName}"? It will be hidden from the main list.'
            : 'Are you sure you want to unarchive "${_partnership.partnerName}"? It will be visible in the main list again.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              willBeArchived ? 'Archive' : 'Unarchive',
              style: TextStyle(
                color: willBeArchived ? Colors.orange : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    // If user cancelled, do nothing
    if (confirm != true) return;

    try {
      // Determine the new status and previousStatus
      String newStatus;
      String? newPreviousStatus;
      
      if (willBeArchived) {
        // When archiving: save current status and set status to "Archived"
        newStatus = 'Archived';
        newPreviousStatus = _partnership.status;
      } else {
        // When unarchiving: restore previous status or default to "Active"
        newStatus = _partnership.previousStatus ?? 'Active';
        newPreviousStatus = null; // Clear previousStatus when unarchiving
      }

      // Create updated partnership with new archive status and updated status
      final updatedPartnership = Partnership(
        id: _partnership.id,
        partnerName: _partnership.partnerName,
        partnerType: _partnership.partnerType,
        status: newStatus,
        description: _partnership.description,
        email: _partnership.email,
        phone: _partnership.phone,
        address: _partnership.address,
        createdAt: _partnership.createdAt,
        expiryDate: _partnership.expiryDate,
        isArchived: willBeArchived,
        previousStatus: newPreviousStatus,
      );

      // Update in database
      await StorageHelper.instance.updatePartnership(updatedPartnership);

      // Update local state
      setState(() {
        _partnership = updatedPartnership;
      });

      // Send notification
      await NotificationService().showNotification(
        id: (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt(),
        title: willBeArchived ? 'Partnership Archived' : 'Partnership Unarchived',
        body: willBeArchived 
          ? '"${_partnership.partnerName}" has been archived.'
          : '"${_partnership.partnerName}" is now active again.',
      );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  willBeArchived ? Icons.archive : Icons.unarchive,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    willBeArchived 
                      ? 'Partnership archived successfully!' 
                      : 'Partnership unarchived successfully!',
                  ),
                ),
              ],
            ),
            backgroundColor: willBeArchived ? Colors.orange : Colors.green,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      // Show error message if something goes wrong
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating archive status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showCloseDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Partnership'),
        content: const Text('Are you sure you want to close this partnership?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await StorageHelper.instance.updatePartnership(_partnership.copyWith(status: 'Expired'));
              setState(() {
                _partnership = _partnership.copyWith(status: 'Expired');
              });
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Partnership closed successfully!'), backgroundColor: Colors.orange),
                );
              }
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Partnership'),
        content: const Text('Are you sure you want to delete this partnership?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (_partnership.id != null) {
                await StorageHelper.instance.deletePartnership(_partnership.id!);
              }
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Partnership deleted!'), backgroundColor: Colors.red),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAssociateCompanyDialog() async {
    final allCompanies = await StorageHelper.instance.getAllCompanies();
    if (!mounted) return;

    if (allCompanies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No companies available'), backgroundColor: Colors.orange),
      );
      return;
    }

    final availableCompanies = allCompanies
        .where((c) => !_associatedCompanies.any((a) => a.id == c.id))
        .toList();

    if (availableCompanies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All companies already associated'), backgroundColor: Colors.orange),
      );
      return;
    }

    Company? selected;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Associate Company'),
        content: StatefulBuilder(
          builder: (context, setState) => DropdownButtonFormField<Company>(
            initialValue: selected,
            decoration: const InputDecoration(labelText: 'Select Company', border: OutlineInputBorder()),
            items: availableCompanies.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
            onChanged: (value) => setState(() => selected = value),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (selected != null && _partnership.id != null && selected!.id != null) {
                await StorageHelper.instance.associateCompanyWithPartnership(_partnership.id!, selected!.id!);
                await _loadAssociatedCompanies();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('"${selected!.name}" associated!'), backgroundColor: Colors.green),
                  );
                  // Trigger confetti animation! 🎉
                  _confettiController.play();
                }
              }
            },
            child: const Text('Associate'),
          ),
        ],
      ),
    );
  }

  void _removeCompany(Company company) async {
    if (_partnership.id != null && company.id != null) {
      await StorageHelper.instance.removeCompanyFromPartnership(_partnership.id!, company.id!);
      await _loadAssociatedCompanies();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${company.name}" removed!'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  Future<void> _exportToPdf() async {
    try {
      // Get the first associated company if available
      Company? company;
      if (_associatedCompanies.isNotEmpty) {
        company = _associatedCompanies.first;
      }

      await PdfService.generatePartnershipContract(
        partnership: _partnership,
        company: company,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF contract exported successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
