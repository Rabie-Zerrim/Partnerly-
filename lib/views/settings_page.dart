import 'package:flutter/material.dart';
import '../service/backup_restore_service.dart';
import '../service/notification_service.dart';
import '../database/storage_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    final notificationService = NotificationService();
    await notificationService.initialize();
    final granted = await notificationService.requestPermissions();
    setState(() {
      _notificationsEnabled = granted;
    });
  }

  Future<void> _exportBackup() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final backupService = BackupRestoreService();
      final path = await backupService.exportBackup();

      // Send notification
      await NotificationService().showNotification(
        id: (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt(),
        title: 'Backup Created',
        body: 'Your data backup has been created successfully!',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup saved successfully!\n$path'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _importBackup() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Backup'),
        content: const Text(
          'This will restore data from a backup file. Your current data will be merged with the backup.\n\nContinue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final backupService = BackupRestoreService();
      final result = await backupService.importBackup();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Backup restored successfully!\n'
              '${result['partnerships']} partnerships, '
              '${result['companies']} companies',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testNotification() async {
    final notificationService = NotificationService();
    await notificationService.showNotification(
      id: 99999,
      title: '🔔 Test Notification',
      body: 'Notifications are working perfectly!',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Test notification sent!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _testWaaaaaSound() async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔊 Playing WAAAAAA sound... Listen carefully!'),
          backgroundColor: Color(0xFF8B5CF6),
          duration: Duration(seconds: 2),
        ),
      );
    }

    final notificationService = NotificationService();
    // Just play the sound without showing notification
    await notificationService.showNotification(
      id: 99998,
      title: '🎵 WAAAAAA!',
      body: 'Did you hear that? The WAAAAAA sound just played!',
    );

    // Wait a bit for the sound to play
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ WAAAAAA sound completed! Check emulator volume if you didn\'t hear it.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _testPendingReminder() async {
    // Get a pending partnership if available, or use sample data
    final partnerships = await StorageHelper.instance.getAllPartnerships();
    final pendingPartnership = partnerships.where((p) => p.status.toLowerCase() == 'pending').firstOrNull;
    
    final partnerName = pendingPartnership?.partnerName ?? 'Sample Partnership';
    
    final notificationService = NotificationService();
    await notificationService.showNotification(
      id: (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt(),
      title: '⏰ Pending Partnership Reminder',
      body: 'Don\'t forget to follow up on: $partnerName\nThis would normally be sent 7 days after marking as pending.',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('📅 Pending reminder sent for: $partnerName'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _testExpiryAlert() async {
    // Get an active partnership if available, or use sample data
    final partnerships = await StorageHelper.instance.getAllPartnerships();
    final activePartnership = partnerships.where((p) => p.status.toLowerCase() == 'active').firstOrNull;
    
    final partnerName = activePartnership?.partnerName ?? 'Sample Partnership';
    final daysRemaining = activePartnership != null 
        ? 365 - DateTime.now().difference(DateTime.parse(activePartnership.createdAt)).inDays
        : 30;
    
    final notificationService = NotificationService();
    await notificationService.showNotification(
      id: (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt(),
      title: '⚠️ Partnership Expiring Soon',
      body: '$partnerName expires in $daysRemaining days!\nThis would normally be sent 30 days before expiry.',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('📢 Expiry alert sent for: $partnerName'),
          backgroundColor: Colors.deepOrange,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _testDailyReview() async {
    // Count pending partnerships
    final partnerships = await StorageHelper.instance.getAllPartnerships();
    final pendingCount = partnerships.where((p) => p.status.toLowerCase() == 'pending').length;
    
    final notificationService = NotificationService();
    await notificationService.showNotification(
      id: (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt(),
      title: '📋 Daily Partnership Review',
      body: pendingCount > 0
          ? 'Good morning! You have $pendingCount pending partnership${pendingCount == 1 ? '' : 's'} to review.\nThis would normally be sent every day at 9:00 AM.'
          : 'Good morning! All partnerships are up to date.\nThis would normally be sent every day at 9:00 AM.',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('☀️ Daily review reminder sent ($pendingCount pending)'),
          backgroundColor: Colors.amber,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          '⚠️ WARNING: This will permanently delete all partnerships and companies.\n\n'
          'This action cannot be undone!\n\n'
          'Consider creating a backup first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Clear all data from storage
      final prefs = await StorageHelper.instance.getAllPartnerships();
      for (var p in prefs) {
        if (p.id != null) {
          await StorageHelper.instance.deletePartnership(p.id!);
        }
      }

      final companies = await StorageHelper.instance.getAllCompanies();
      for (var c in companies) {
        if (c.id != null) {
          await StorageHelper.instance.deleteCompany(c.id!);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data cleared successfully'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6D3FAD),
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Notifications Section
                  Card(
                    elevation: 4,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.notifications_active, color: Color(0xFF8B5CF6)),
                          title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: const Text('Manage notification settings'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.notifications),
                          title: const Text('Enable Notifications'),
                          subtitle: const Text('Receive partnership updates'),
                          trailing: Switch(
                            value: _notificationsEnabled,
                            onChanged: (value) async {
                              final notificationService = NotificationService();
                              if (value) {
                                final granted = await notificationService.requestPermissions();
                                setState(() {
                                  _notificationsEnabled = granted;
                                });
                              } else {
                                await notificationService.cancelAllNotifications();
                                setState(() {
                                  _notificationsEnabled = false;
                                });
                              }
                            },
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.send),
                          title: const Text('Test Notification'),
                          subtitle: const Text('Send a test notification'),
                          onTap: _notificationsEnabled ? _testNotification : null,
                          enabled: _notificationsEnabled,
                        ),
                        ListTile(
                          leading: const Icon(Icons.volume_up, color: Color(0xFF8B5CF6)),
                          title: const Text('Test WAAAAAA Sound'),
                          subtitle: const Text('Play the custom notification sound'),
                          onTap: _notificationsEnabled ? _testWaaaaaSound : null,
                          enabled: _notificationsEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Test Reminders Section (for Professor Demo)
                  Card(
                    elevation: 4,
                    color: Colors.amber.shade50,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.science, color: Colors.orange),
                          title: const Text(
                            '🎓 Test Scheduled Reminders',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.orange),
                          ),
                          subtitle: const Text(
                            'Demo mode - Trigger notifications instantly',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.pending_actions, color: Colors.orange),
                          title: const Text('Test Pending Reminder'),
                          subtitle: const Text('Simulate 7-day pending follow-up'),
                          trailing: ElevatedButton(
                            onPressed: _notificationsEnabled ? _testPendingReminder : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Send'),
                          ),
                          enabled: _notificationsEnabled,
                        ),
                        ListTile(
                          leading: const Icon(Icons.warning_amber, color: Colors.deepOrange),
                          title: const Text('Test Expiry Alert'),
                          subtitle: const Text('Simulate 30-day expiry warning'),
                          trailing: ElevatedButton(
                            onPressed: _notificationsEnabled ? _testExpiryAlert : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Send'),
                          ),
                          enabled: _notificationsEnabled,
                        ),
                        ListTile(
                          leading: const Icon(Icons.alarm, color: Colors.amber),
                          title: const Text('Test Daily Review'),
                          subtitle: const Text('Simulate 9 AM daily reminder'),
                          trailing: ElevatedButton(
                            onPressed: _notificationsEnabled ? _testDailyReview : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Send'),
                          ),
                          enabled: _notificationsEnabled,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            'ℹ️ These buttons send notifications immediately for demonstration purposes. In production, they trigger based on real time intervals.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange.shade800,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Backup & Restore Section
                  Card(
                    elevation: 4,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.backup, color: Color(0xFF8B5CF6)),
                          title: const Text('Backup & Restore', style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: const Text('Manage your data'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.upload_file),
                          title: const Text('Export Backup'),
                          subtitle: const Text('Save your data to a file'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _exportBackup,
                        ),
                        ListTile(
                          leading: const Icon(Icons.download),
                          title: const Text('Import Backup'),
                          subtitle: const Text('Restore data from a file'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _importBackup,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Data Management Section
                  Card(
                    elevation: 4,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.storage, color: Color(0xFF8B5CF6)),
                          title: const Text('Data Management', style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: const Text('Manage app data'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.delete_forever, color: Colors.red),
                          title: const Text('Clear All Data', style: TextStyle(color: Colors.red)),
                          subtitle: const Text('Permanently delete all data'),
                          trailing: const Icon(Icons.chevron_right, color: Colors.red),
                          onTap: _clearAllData,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // App Info
                  Card(
                    elevation: 4,
                    child: ListTile(
                      leading: const Icon(Icons.info_outline, color: Color(0xFF8B5CF6)),
                      title: const Text('App Version'),
                      subtitle: const Text('Best Jobs Clone v1.0.0'),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
