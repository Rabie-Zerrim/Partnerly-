import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../database/storage_helper.dart';
import '../models/partnership.dart';
import '../models/company.dart';

class BackupRestoreService {
  static final BackupRestoreService _instance = BackupRestoreService._internal();
  factory BackupRestoreService() => _instance;
  BackupRestoreService._internal();

  /// Create backup of all data
  Future<File> createBackup() async {
    try {
      // Get all data
      final partnerships = await StorageHelper.instance.getAllPartnerships();
      final companies = await StorageHelper.instance.getAllCompanies();

      // Create backup data structure
      final backupData = {
        'version': '1.0',
        'timestamp': DateTime.now().toIso8601String(),
        'partnerships': partnerships.map((p) => p.toMap()).toList(),
        'companies': companies.map((c) => c.toMap()).toList(),
      };

      // Convert to JSON
      final jsonString = jsonEncode(backupData);

      // Generate filename with timestamp
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'best_jobs_backup_$timestamp.json';

      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');

      // Write to file
      await file.writeAsString(jsonString);

      return file;
    } catch (e) {
      print('Error creating backup: $e');
      rethrow;
    }
  }

  /// Save backup to user-selected location
  Future<String> exportBackup() async {
    try {
      // Create backup file
      final backupFile = await createBackup();

      // Read file content
      final fileBytes = await backupFile.readAsBytes();

      // Let user choose save location
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'best_jobs_backup_$timestamp.json';

      // This will open a save dialog
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Backup',
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: fileBytes,
      );

      if (result != null) {
        return result;
      } else {
        throw Exception('Backup cancelled by user');
      }
    } catch (e) {
      print('Error exporting backup: $e');
      rethrow;
    }
  }

  /// Restore data from backup file
  Future<Map<String, int>> restoreFromBackup(File backupFile) async {
    try {
      // Read file content
      final jsonString = await backupFile.readAsString();
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Validate backup version
      final version = backupData['version'] as String?;
      if (version != '1.0') {
        throw Exception('Unsupported backup version: $version');
      }

      // Parse partnerships
      final partnershipsList = backupData['partnerships'] as List;
      final partnerships = partnershipsList
          .map((p) => Partnership.fromMap(p as Map<String, dynamic>))
          .toList();

      // Parse companies
      final companiesList = backupData['companies'] as List;
      final companies = companiesList
          .map((c) => Company.fromMap(c as Map<String, dynamic>))
          .toList();

      // Clear existing data (optional - you might want to ask user first)
      // await StorageHelper.instance.clearAllData();

      // Restore partnerships
      int partnershipsRestored = 0;
      for (var partnership in partnerships) {
        await StorageHelper.instance.createPartnership(partnership);
        partnershipsRestored++;
      }

      // Restore companies
      int companiesRestored = 0;
      for (var company in companies) {
        await StorageHelper.instance.createCompany(company);
        companiesRestored++;
      }

      return {
        'partnerships': partnershipsRestored,
        'companies': companiesRestored,
      };
    } catch (e) {
      print('Error restoring backup: $e');
      rethrow;
    }
  }

  /// Import backup from user-selected file
  Future<Map<String, int>> importBackup() async {
    try {
      // Let user pick a file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        throw Exception('No file selected');
      }

      final filePath = result.files.single.path;
      if (filePath == null) {
        throw Exception('Invalid file path');
      }

      final file = File(filePath);
      return await restoreFromBackup(file);
    } catch (e) {
      print('Error importing backup: $e');
      rethrow;
    }
  }

  /// Get backup info without restoring
  Future<Map<String, dynamic>> getBackupInfo(File backupFile) async {
    try {
      final jsonString = await backupFile.readAsString();
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;

      final partnershipsList = backupData['partnerships'] as List;
      final companiesList = backupData['companies'] as List;

      return {
        'version': backupData['version'],
        'timestamp': backupData['timestamp'],
        'partnershipsCount': partnershipsList.length,
        'companiesCount': companiesList.length,
      };
    } catch (e) {
      print('Error reading backup info: $e');
      rethrow;
    }
  }

  /// Auto-backup (can be called periodically)
  Future<void> autoBackup() async {
    try {
      final backupFile = await createBackup();
      print('Auto-backup created: ${backupFile.path}');
    } catch (e) {
      print('Auto-backup failed: $e');
    }
  }

  /// Get list of available backups
  Future<List<File>> getAvailableBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory
          .listSync()
          .whereType<File>()
          .where((file) =>
              file.path.endsWith('.json') &&
              file.path.contains('best_jobs_backup'))
          .toList();

      // Sort by date (newest first)
      files.sort((a, b) => b.path.compareTo(a.path));

      return files;
    } catch (e) {
      print('Error getting backups: $e');
      return [];
    }
  }

  /// Delete old backups (keep only last N backups)
  Future<void> cleanOldBackups({int keepCount = 5}) async {
    try {
      final backups = await getAvailableBackups();

      if (backups.length > keepCount) {
        final toDelete = backups.skip(keepCount);
        for (var file in toDelete) {
          await file.delete();
          print('Deleted old backup: ${file.path}');
        }
      }
    } catch (e) {
      print('Error cleaning old backups: $e');
    }
  }
}
