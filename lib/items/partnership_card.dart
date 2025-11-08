import 'package:flutter/material.dart';
import '../views/partnership_details.dart';
import '../views/partnership_form.dart';
import '../models/partnership.dart';
import '../database/storage_helper.dart';

class PartnershipCard extends StatelessWidget {
  final Partnership partnership;
  final VoidCallback onUpdate;

  const PartnershipCard({
    super.key,
    required this.partnership,
    required this.onUpdate,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF4CAF50); // Material Green
      case 'pending':
        return const Color(0xFFFF9800); // Material Orange
      case 'expired':
        return const Color(0xFFF44336); // Material Red
      default:
        return Colors.grey;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'educational institution':
        return const Color(0xFF2196F3); // Material Blue
      case 'enterprise':
        return const Color(0xFFF44336); // Material Red
      case 'organization':
        return const Color(0xFF4CAF50); // Material Green
      default:
        return const Color(0xFF9575CD); // Light Purple
    }
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'partnership-${partnership.id}',
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PartnershipDetails(
                  partnership: partnership,
                ),
              ),
            );
            onUpdate(); // Refresh the list when returning
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 3,
            shadowColor: Colors.black.withValues(alpha: 0.1),
            surfaceTintColor: Colors.white,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.grey.withValues(alpha: 0.02),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    // Left side - Enhanced Circle avatar with gradient
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF8B5CF6),
                            const Color(0xFF6366F1),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        backgroundColor: Colors.transparent,
                        radius: 24,
                        child: Text(
                          partnership.partnerName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Middle - Name and type
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partnership.partnerName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getTypeColor(partnership.partnerType).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _getTypeColor(partnership.partnerType).withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              partnership.partnerType.toUpperCase(),
                              style: TextStyle(
                                color: _getTypeColor(partnership.partnerType),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Right side - Status and menu
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getStatusColor(partnership.status).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _getStatusColor(partnership.status).withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                partnership.status.toLowerCase() == 'active' ? Icons.check_circle :
                                partnership.status.toLowerCase() == 'pending' ? Icons.pending :
                                Icons.error_outline,
                                size: 16,
                                color: _getStatusColor(partnership.status),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                partnership.status,
                                style: TextStyle(
                                  color: _getStatusColor(partnership.status),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert,
                            color: Colors.grey[600],
                          ),
                          onSelected: (value) async {
                            switch (value) {
                              case 'edit':
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PartnershipForm(
                                      partnership: partnership,
                                    ),
                                  ),
                                );
                                onUpdate(); // Refresh after edit
                                break;
                              case 'archive':
                                await StorageHelper.instance.updatePartnership(
                                  partnership.copyWith(status: 'Archived'),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${partnership.partnerName} archived'),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                }
                                onUpdate();
                                break;
                              case 'delete':
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Partnership'),
                                    content: Text(
                                        'Are you sure you want to delete ${partnership.partnerName}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true && partnership.id != null) {
                                  await StorageHelper.instance.deletePartnership(partnership.id!);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${partnership.partnerName} deleted'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                  onUpdate();
                                }
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            const PopupMenuItem(
                              value: 'archive',
                              child: Text('Archive'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
        ),
      ),
    );
  }
}
