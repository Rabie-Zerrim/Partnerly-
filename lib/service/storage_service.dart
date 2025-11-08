import '../database/storage_helper.dart';
import '../models/partnership.dart';
import '../models/company.dart';

/// Service layer wrapper for storage operations
/// Provides a clean API interface similar to Best_jobs pref_services.dart structure
/// This abstracts the underlying storage implementation (SharedPreferences)
class StorageService {
  static final StorageService instance = StorageService._internal();
  
  StorageService._internal();
  
  // Delegate to StorageHelper for all operations
  final StorageHelper _storage = StorageHelper.instance;
  
  // ============ PARTNERSHIP OPERATIONS ============
  
  Future<Partnership> createPartnership(Partnership partnership) async {
    return await _storage.createPartnership(partnership);
  }
  
  Future<List<Partnership>> getAllPartnerships() async {
    return await _storage.getAllPartnerships();
  }
  
  Future<Partnership?> getPartnership(int id) async {
    return await _storage.getPartnership(id);
  }
  
  Future<void> updatePartnership(Partnership partnership) async {
    await _storage.updatePartnership(partnership);
  }
  
  Future<void> deletePartnership(int id) async {
    await _storage.deletePartnership(id);
  }
  
  // ============ COMPANY OPERATIONS ============
  
  Future<Company> createCompany(Company company) async {
    return await _storage.createCompany(company);
  }
  
  Future<List<Company>> getAllCompanies() async {
    return await _storage.getAllCompanies();
  }
  
  // ============ PARTNERSHIP-COMPANY ASSOCIATIONS ============
  
  Future<void> associateCompanyWithPartnership(int partnershipId, int companyId) async {
    await _storage.associateCompanyWithPartnership(partnershipId, companyId);
  }
  
  Future<void> removeCompanyFromPartnership(int partnershipId, int companyId) async {
    await _storage.removeCompanyFromPartnership(partnershipId, companyId);
  }
  
  Future<List<Company>> getCompaniesForPartnership(int partnershipId) async {
    return await _storage.getCompaniesForPartnership(partnershipId);
  }
}
