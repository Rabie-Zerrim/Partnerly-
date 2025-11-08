import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/partnership.dart';
import '../models/company.dart';

class StorageHelper {
  static final StorageHelper instance = StorageHelper._init();
  static const String _partnershipsKey = 'partnerships';
  static const String _companiesKey = 'companies';
  static const String _associationsKey = 'partnership_companies';
  static const String _partnershipIdKey = 'partnership_id_counter';
  static const String _companyIdKey = 'company_id_counter';
  static const String _initializedKey = 'data_initialized';
  
  StorageHelper._init();

  Future<void> _initializeSampleData() async {
    final prefs = await SharedPreferences.getInstance();
    final isInitialized = prefs.getBool(_initializedKey) ?? false;
    
    if (!isInitialized) {
      final now = DateTime.now().toIso8601String();
      
      // Sample partnerships - add directly without calling createPartnership to avoid recursion
      final samplePartnerships = [
        Partnership(
          id: 1,
          partnerName: 'TEKUP University',
          partnerType: 'Educational Institution',
          status: 'Active',
          description: 'Leading technology university in Tunisia',
          email: 'contact@tekup.tn',
          phone: '+216 70 123 456',
          address: 'Tunis, Tunisia',
          createdAt: now,
        ),
        Partnership(
          id: 2,
          partnerName: 'Microsoft Tunisia',
          partnerType: 'Enterprise',
          status: 'Pending',
          description: 'Technology and software solutions',
          email: 'contact@microsoft.tn',
          phone: '+216 71 234 567',
          address: 'Tunis, Tunisia',
          createdAt: now,
        ),
        Partnership(
          id: 3,
          partnerName: 'Tunisian Tech Hub',
          partnerType: 'Organization',
          status: 'Active',
          description: 'Innovation and technology center',
          email: 'info@techhub.tn',
          phone: '+216 72 345 678',
          address: 'Sfax, Tunisia',
          createdAt: now,
        ),
        Partnership(
          id: 4,
          partnerName: 'Digital Tunisia',
          partnerType: 'Government Agency',
          status: 'Expired',
          description: 'Government digital transformation agency',
          email: 'contact@digitaltunisia.gov.tn',
          phone: '+216 73 456 789',
          address: 'Tunis, Tunisia',
          createdAt: now,
        ),
      ];
      
      // Sample companies
      final sampleCompanies = [
        Company(
          id: 1,
          name: 'TechCorp Tunisia',
          description: 'Software development company',
          industry: 'Information Technology',
          email: 'info@techcorp.tn',
          phone: '+216 70 111 222',
          address: 'Tunis, Tunisia',
          website: 'www.techcorp.tn',
          createdAt: now,
        ),
        Company(
          id: 2,
          name: 'InnovateHub',
          description: 'Innovation and startup incubator',
          industry: 'Technology',
          email: 'contact@innovatehub.tn',
          phone: '+216 70 222 333',
          address: 'Sousse, Tunisia',
          website: 'www.innovatehub.tn',
          createdAt: now,
        ),
      ];
      
      // Save sample data directly
      await prefs.setStringList(
        _partnershipsKey,
        samplePartnerships.map((p) => jsonEncode(p.toMap())).toList(),
      );
      await prefs.setStringList(
        _companiesKey,
        sampleCompanies.map((c) => jsonEncode(c.toMap())).toList(),
      );
      await prefs.setInt(_partnershipIdKey, 5);
      await prefs.setInt(_companyIdKey, 3);
      await prefs.setBool(_initializedKey, true);
    }
  }

  // ============ PARTNERSHIP OPERATIONS ============

  Future<Partnership> createPartnership(Partnership partnership) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get next ID
    int nextId = prefs.getInt(_partnershipIdKey) ?? 1;
    final newPartnership = partnership.copyWith(id: nextId);
    
    // Get existing partnerships without triggering initialization
    final jsonList = prefs.getStringList(_partnershipsKey) ?? [];
    final partnerships = jsonList
        .map((json) => Partnership.fromMap(jsonDecode(json)))
        .toList();
    partnerships.add(newPartnership);
    
    // Save
    await prefs.setStringList(
      _partnershipsKey,
      partnerships.map((p) => jsonEncode(p.toMap())).toList(),
    );
    await prefs.setInt(_partnershipIdKey, nextId + 1);
    
    return newPartnership;
  }

  Future<List<Partnership>> getAllPartnerships() async {
    await _initializeSampleData();
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_partnershipsKey) ?? [];
    return jsonList
        .map((json) => Partnership.fromMap(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<Partnership?> getPartnership(int id) async {
    final partnerships = await getAllPartnerships();
    try {
      return partnerships.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> updatePartnership(Partnership partnership) async {
    final prefs = await SharedPreferences.getInstance();
    final partnerships = await getAllPartnerships();
    
    final index = partnerships.indexWhere((p) => p.id == partnership.id);
    if (index != -1) {
      partnerships[index] = partnership;
      await prefs.setStringList(
        _partnershipsKey,
        partnerships.map((p) => jsonEncode(p.toMap())).toList(),
      );
    }
  }

  Future<void> deletePartnership(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final partnerships = await getAllPartnerships();
    
    partnerships.removeWhere((p) => p.id == id);
    await prefs.setStringList(
      _partnershipsKey,
      partnerships.map((p) => jsonEncode(p.toMap())).toList(),
    );
    
    // Also remove associations
    final associations = await _getAssociations();
    associations.removeWhere((a) => a['partnershipId'] == id);
    await _saveAssociations(associations);
  }

  // ============ COMPANY OPERATIONS ============

  Future<Company> createCompany(Company company) async {
    final prefs = await SharedPreferences.getInstance();
    
    int nextId = prefs.getInt(_companyIdKey) ?? 1;
    final newCompany = Company(
      id: nextId,
      name: company.name,
      description: company.description,
      industry: company.industry,
      email: company.email,
      phone: company.phone,
      address: company.address,
      website: company.website,
      createdAt: company.createdAt,
    );
    
    final companies = await getAllCompanies();
    companies.add(newCompany);
    
    await prefs.setStringList(
      _companiesKey,
      companies.map((c) => jsonEncode(c.toMap())).toList(),
    );
    await prefs.setInt(_companyIdKey, nextId + 1);
    
    return newCompany;
  }

  Future<List<Company>> getAllCompanies() async {
    await _initializeSampleData();
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_companiesKey) ?? [];
    return jsonList
        .map((json) => Company.fromMap(jsonDecode(json)))
        .toList()
      ..sort((a, b) => (a.name).compareTo(b.name));
  }

  Future<Company?> getCompany(int id) async {
    final companies = await getAllCompanies();
    try {
      return companies.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<Company> updateCompany(Company company) async {
    final prefs = await SharedPreferences.getInstance();
    final companies = await getAllCompanies();
    
    final index = companies.indexWhere((c) => c.id == company.id);
    if (index != -1) {
      companies[index] = company;
      await prefs.setStringList(
        _companiesKey,
        companies.map((c) => jsonEncode(c.toMap())).toList(),
      );
    }
    
    return company;
  }

  Future<void> deleteCompany(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final companies = await getAllCompanies();
    
    companies.removeWhere((c) => c.id == id);
    
    await prefs.setStringList(
      _companiesKey,
      companies.map((c) => jsonEncode(c.toMap())).toList(),
    );
    
    // Also remove all associations with this company
    final associations = await _getAssociations();
    associations.removeWhere((a) => a['companyId'] == id);
    await _saveAssociations(associations);
  }

  // ============ PARTNERSHIP-COMPANY ASSOCIATION ============

  Future<List<Map<String, dynamic>>> _getAssociations() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_associationsKey) ?? [];
    return jsonList
        .map((json) => jsonDecode(json) as Map<String, dynamic>)
        .toList();
  }

  Future<void> _saveAssociations(List<Map<String, dynamic>> associations) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _associationsKey,
      associations.map((a) => jsonEncode(a)).toList(),
    );
  }

  Future<void> associateCompanyWithPartnership(int partnershipId, int companyId) async {
    final associations = await _getAssociations();
    
    // Check if already associated
    final exists = associations.any((a) => 
      a['partnershipId'] == partnershipId && a['companyId'] == companyId
    );
    
    if (!exists) {
      associations.add({
        'partnershipId': partnershipId,
        'companyId': companyId,
      });
      await _saveAssociations(associations);
    }
  }

  Future<void> removeCompanyFromPartnership(int partnershipId, int companyId) async {
    final associations = await _getAssociations();
    associations.removeWhere((a) => 
      a['partnershipId'] == partnershipId && a['companyId'] == companyId
    );
    await _saveAssociations(associations);
  }

  Future<List<Company>> getCompaniesForPartnership(int partnershipId) async {
    final associations = await _getAssociations();
    final allCompanies = await getAllCompanies();
    
    final companyIds = associations
        .where((a) => a['partnershipId'] == partnershipId)
        .map((a) => a['companyId'] as int)
        .toSet();
    
    return allCompanies.where((c) => companyIds.contains(c.id)).toList();
  }

  Future<List<Partnership>> getPartnershipsForCompany(int companyId) async {
    final associations = await _getAssociations();
    final allPartnerships = await getAllPartnerships();
    
    final partnershipIds = associations
        .where((a) => a['companyId'] == companyId)
        .map((a) => a['partnershipId'] as int)
        .toSet();
    
    return allPartnerships.where((p) => partnershipIds.contains(p.id)).toList();
  }
}
