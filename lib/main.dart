import 'package:flutter/material.dart';
import 'items/partnership_card.dart';
import 'items/top_bar.dart';
import 'views/partnership_form.dart';
import 'views/company_list.dart';
import 'views/partnership_analytics.dart';
import 'views/settings_page.dart';
import 'database/storage_helper.dart';
import 'models/partnership.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: true,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF8B5CF6), // Purple accent
          secondary: Color(0xFF6366F1), // Purple-blue
          surface: Color(0xFFFFFFFF), // Pure white for cards
          onSurface: Color(0xFF1E293B), // Dark blue-gray text
          outline: Color(0xFFE2E8F0), // Light gray for borders
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          actionsIconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      routes: {
        '/partnership-form': (context) => const PartnershipForm(),
      },
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    PartnershipsPage(),
    CompaniesPage(),
    AnalyticsPage(),
    SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6D3FAD), // Top: deep purple
            Colors.white, // Bottom: white
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const TopBar(),
        body: _widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            unselectedItemColor: Colors.grey[600],
            selectedItemColor: Theme.of(context).colorScheme.primary,
            showUnselectedLabels: true,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            elevation: 0,
            selectedFontSize: 13,
            unselectedFontSize: 12,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.handshake_outlined),
                activeIcon: Icon(Icons.handshake),
                label: 'Partnerships'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.business_outlined),
                activeIcon: Icon(Icons.business),
                label: 'Companies',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.analytics_outlined),
                activeIcon: Icon(Icons.analytics),
                label: 'Analytics',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        ),
        floatingActionButton: _selectedIndex == 0 
            ? AnimatedScale(
                scale: 1.0,
                duration: const Duration(milliseconds: 200),
                child: FloatingActionButton.extended(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  elevation: 6,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/partnership-form'),
                  tooltip: 'Add Partnership',
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'Add Partnership',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class PartnershipsPage extends StatefulWidget {
  const PartnershipsPage({super.key});

  @override
  State<PartnershipsPage> createState() => _PartnershipsPageState();
}

class _PartnershipsPageState extends State<PartnershipsPage> {
  List<Partnership> _partnerships = [];
  List<Partnership> _filteredPartnerships = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedStatus;
  String? _selectedType;
  bool _showArchived = false; // New: toggle for showing archived partnerships

  final List<String> _statuses = ['Active', 'Pending', 'Expired'];
  final List<String> _types = [
    'Educational Institution',
    'Enterprise',
    'Organization',
    'Government Agency',
  ];

  @override
  void initState() {
    super.initState();
    _loadPartnerships();
  }

  Future<void> _loadPartnerships() async {
    setState(() {
      _isLoading = true;
    });
    
    final partnerships = await StorageHelper.instance.getAllPartnerships();
    
    // Auto-archive expired partnerships
    final now = DateTime.now();
    for (var partnership in partnerships) {
      if (partnership.expiryDate != null && !partnership.isArchived) {
        try {
          final expiryDate = DateTime.parse(partnership.expiryDate!);
          // If partnership has expired, archive it automatically
          if (expiryDate.isBefore(now)) {
            final archivedPartnership = partnership.copyWith(
              isArchived: true,
              previousStatus: partnership.status,
            );
            await StorageHelper.instance.updatePartnership(archivedPartnership);
            // Update the partnership in the list
            final index = partnerships.indexOf(partnership);
            if (index != -1) {
              partnerships[index] = archivedPartnership;
            }
          }
        } catch (e) {
          // If date parsing fails, skip this partnership
          continue;
        }
      }
    }
    
    setState(() {
      _partnerships = partnerships;
      _filteredPartnerships = partnerships;
      _isLoading = false;
    });
    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      _filteredPartnerships = _partnerships.where((partnership) {
        // Archive filter - hide archived by default
        final matchesArchiveFilter = _showArchived || !partnership.isArchived;

        // Search filter
        final matchesSearch = _searchQuery.isEmpty ||
            partnership.partnerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            partnership.partnerType.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (partnership.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

        // Status filter
        final matchesStatus = _selectedStatus == null ||
            partnership.status.toLowerCase() == _selectedStatus!.toLowerCase();

        // Type filter
        final matchesType = _selectedType == null ||
            partnership.partnerType == _selectedType;

        return matchesArchiveFilter && matchesSearch && matchesStatus && matchesType;
      }).toList();
    });
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _selectedType = null;
      _showArchived = false;
      _filteredPartnerships = _partnerships.where((p) => !p.isArchived).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters = _searchQuery.isNotEmpty || 
                            _selectedStatus != null || 
                            _selectedType != null || 
                            _showArchived;

    return Column(
      children: [
        // Search and Filter Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF6D3FAD),
                Color(0xFF8B5CF6),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Search Bar
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (value) {
                    _searchQuery = value;
                    _applyFilters();
                  },
                  decoration: InputDecoration(
                    hintText: 'Search partnerships...',
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white70),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                              });
                              _applyFilters();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              const SizedBox(height: 14),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Status Filter
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        setState(() {
                          _selectedStatus = value == _selectedStatus ? null : value;
                        });
                        _applyFilters();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedStatus != null
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _selectedStatus != null ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ] : [],
                          border: Border.all(
                            color: _selectedStatus != null
                                ? const Color(0xFF8B5CF6).withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.filter_list,
                              size: 18,
                              color: _selectedStatus != null
                                  ? const Color(0xFF8B5CF6)
                                  : Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedStatus ?? 'Status',
                              style: TextStyle(
                                color: _selectedStatus != null
                                    ? const Color(0xFF8B5CF6)
                                    : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      itemBuilder: (context) => _statuses
                          .map((status) => PopupMenuItem(
                                value: status,
                                child: Row(
                                  children: [
                                    if (_selectedStatus == status)
                                      const Icon(Icons.check, size: 18),
                                    if (_selectedStatus == status)
                                      const SizedBox(width: 8),
                                    Text(status),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(width: 10),
                    // Type Filter
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        setState(() {
                          _selectedType = value == _selectedType ? null : value;
                        });
                        _applyFilters();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedType != null
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _selectedType != null ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ] : [],
                          border: Border.all(
                            color: _selectedType != null
                                ? const Color(0xFF8B5CF6).withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.category,
                              size: 18,
                              color: _selectedType != null
                                  ? const Color(0xFF8B5CF6)
                                  : Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedType ?? 'Type',
                              style: TextStyle(
                                color: _selectedType != null
                                    ? const Color(0xFF8B5CF6)
                                    : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      itemBuilder: (context) => _types
                          .map((type) => PopupMenuItem(
                                value: type,
                                child: Row(
                                  children: [
                                    if (_selectedType == type)
                                      const Icon(Icons.check, size: 18),
                                    if (_selectedType == type)
                                      const SizedBox(width: 8),
                                    Text(type, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(width: 10),
                    // Show Archived Toggle
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showArchived = !_showArchived;
                        });
                        _applyFilters();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: _showArchived
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _showArchived ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ] : [],
                          border: Border.all(
                            color: _showArchived
                                ? const Color(0xFF8B5CF6).withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _showArchived ? Icons.archive : Icons.archive_outlined,
                              size: 18,
                              color: _showArchived
                                  ? const Color(0xFF8B5CF6)
                                  : Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Show Archived',
                              style: TextStyle(
                                color: _showArchived
                                    ? const Color(0xFF8B5CF6)
                                    : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (hasActiveFilters) ...[
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _clearFilters,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close, size: 18, color: Colors.red),
                              SizedBox(width: 6),
                              Text(
                                'Clear',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Results count
              if (hasActiveFilters)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${_filteredPartnerships.length} of ${_partnerships.length} partnerships',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Partnership List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadPartnerships,
            color: const Color(0xFF8B5CF6),
            backgroundColor: Colors.white,
            strokeWidth: 3,
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 4,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Loading partnerships...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : _filteredPartnerships.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              hasActiveFilters
                                  ? Icons.search_off
                                  : Icons.handshake_outlined,
                              size: 80,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              hasActiveFilters
                                  ? 'No matching partnerships'
                                  : 'No partnerships yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              hasActiveFilters
                                  ? 'Try adjusting your filters'
                                  : 'Tap + to add your first partnership',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.handshake,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Partnerships',
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    '${_filteredPartnerships.length}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF8B5CF6),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ..._filteredPartnerships.map((partnership) => PartnershipCard(
                                partnership: partnership,
                                onUpdate: _loadPartnerships,
                              )),
                        ],
                      ),
          ),
        ),
      ],
    );
  }
}

class CompaniesPage extends StatelessWidget {
  const CompaniesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CompanyList();
  }
}

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PartnershipAnalytics();
  }
}
