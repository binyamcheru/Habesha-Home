import 'package:flutter/material.dart';
import '../../services/listing_service.dart';
import '../../models/listing_model.dart';
import '../../services/favorite_service.dart';
import 'property_detail_screen.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/filter_chip_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/notification_service.dart';
import '../common/notifications_screen.dart';

class RenterHome extends StatefulWidget {
  const RenterHome({super.key});

  @override
  State<RenterHome> createState() => _RenterHomeState();
}

class _RenterHomeState extends State<RenterHome> {
  final _searchController = TextEditingController();
  final _listingService = ListingService();
  String _selectedPriceFilter = 'All';
  String _selectedTypeFilter = 'All';
  String _selectedLocationFilter = 'All';
  List<Listing> _allListings = []; // Cache for filter calculations

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _uniqueLocations {
    final locations = _allListings.map((l) => l.location).toSet().toList();
    locations.sort();
    return ['All', ...locations];
  }

  List<String> get _uniqueTypes {
    final types = _allListings.map((l) => l.type).toSet().toList();
    types.sort();
    return ['All', ...types];
  }

  List<Listing> _filterListings(List<Listing> listings) {
    return listings.where((listing) {
      // Price filter
      final matchesPrice = _selectedPriceFilter == 'All' ||
          (_selectedPriceFilter == 'Low' && listing.price < 10000) ||
          (_selectedPriceFilter == 'Medium' &&
              listing.price >= 10000 &&
              listing.price < 50000) ||
          (_selectedPriceFilter == 'High' && listing.price >= 50000);
      
      // Type filter
      final matchesType =
          _selectedTypeFilter == 'All' || listing.type == _selectedTypeFilter;
      
      // Location filter
      final matchesLocation = _selectedLocationFilter == 'All' ||
          listing.location == _selectedLocationFilter;

      // Search filter
      final searchQuery = _searchController.text.toLowerCase().trim();
      final matchesSearch = searchQuery.isEmpty ||
          listing.title.toLowerCase().contains(searchQuery) ||
          listing.location.toLowerCase().contains(searchQuery) ||
          listing.type.toLowerCase().contains(searchQuery) ||
          listing.description.toLowerCase().contains(searchQuery);

      return matchesPrice && matchesType && matchesLocation && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: StreamBuilder<List<Listing>>(
        stream: _listingService.getAllListings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text(
                    'Something went wrong',
                    style: TextStyle(
                      color: Color(0xFF1A1C1E),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final allListings = snapshot.data ?? [];
          _allListings = allListings;
          final filteredListings = _filterListings(allListings);
          final featuredListings = allListings.take(4).toList();

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                toolbarHeight: 90,
                floating: true,
                pinned: true,
                elevation: 0,
                backgroundColor: const Color(0xFFF0F4F8),
                surfaceTintColor: Colors.transparent,
                titleSpacing: 20,
                title: Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Text(
                            'Discover a Place\nYou\'ll Love',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                      StreamBuilder<int>(
                        stream: NotificationService().getUnreadCount(FirebaseAuth.instance.currentUser?.uid ?? ''),
                        builder: (context, snapshot) {
                          final unreadCount = snapshot.data ?? 0;
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                              );
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Icon(Icons.notifications_outlined, color: theme.colorScheme.primary),
                                ),
                                if (unreadCount > 0)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      child: Text(
                                        '$unreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              // Search Bar and Content
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Modern Search Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withOpacity(0.08),
                              blurRadius: 25,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                          decoration: InputDecoration(
                            hintText: 'Where would you like to live?',
                            hintStyle: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            prefixIcon: Container(
                              margin: const EdgeInsets.all(12),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.search_rounded,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear_rounded, color: Colors.grey[400]),
                                    onPressed: () {
                                      setState(() {
                                        _searchController.clear();
                                      });
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                          onChanged: (_) {
                            setState(() {}); // Trigger rebuild for search
                          },
                        ),
                      ),
                    ),

                    // Categories Horizontal Scroll (Modern Pills)
                    if (_uniqueTypes.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Text(
                          'Categories',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: Colors.grey[900],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 50,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _uniqueTypes.length,
                          itemBuilder: (context, index) {
                            final type = _uniqueTypes[index];
                            final isSelected = _selectedTypeFilter == type;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedTypeFilter = type),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                                decoration: BoxDecoration(
                                  color: isSelected ? theme.colorScheme.primary : Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: isSelected ? theme.colorScheme.primary : Colors.grey[200]!,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: theme.colorScheme.primary.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _getCategoryIcon(type),
                                      color: isSelected ? Colors.white : Colors.grey[600],
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      type,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.grey[700],
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Compact Filters (Price & Location)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModernSmallDropdown(
                              label: 'Price Range',
                              value: _selectedPriceFilter,
                              items: const ['All', 'Low', 'Medium', 'High'],
                              onChanged: (v) => setState(() => _selectedPriceFilter = v!),
                              theme: theme,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ModernSmallDropdown(
                              label: 'Location',
                              value: _selectedLocationFilter,
                              items: _uniqueLocations,
                              onChanged: (v) => setState(() => _selectedLocationFilter = v!),
                              theme: theme,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Featured Homes (Horizontal Scroll)
                    if (featuredListings.isNotEmpty) ...[ 
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Featured Homes',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 22,
                                    letterSpacing: -0.5,
                                    color: Colors.grey[900],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'HOT',
                                    style: TextStyle(
                                      color: Colors.amber,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                foregroundColor: theme.colorScheme.primary,
                              ),
                              child: const Text(
                                'See All',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 440,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: featuredListings.length,
                          itemBuilder: (context, index) {
                            final listing = featuredListings[index];
                            return Container(
                              width: 300,
                              margin: const EdgeInsets.only(right: 24, bottom: 20),
                              child: ListingCard(
                                listing: listing,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PropertyDetailScreen(listing: listing),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // All Homes (Vertical List)
                    Padding(
                      padding: const EdgeInsets.only(left: 20, top: 8, bottom: 16, right: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.home_work_rounded,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              allListings.isEmpty ? 'No Properties Available' : 'All Listings (${filteredListings.length})',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                                letterSpacing: -0.5,
                                color: Colors.grey[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Listings in Sliver
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: allListings.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.home_outlined,
                                    size: 64, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  'No Properties Available',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Properties added by owners will appear here',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : filteredListings.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.search_off,
                                        size: 64, color: Colors.grey[300]),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No listings match your filters',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _selectedPriceFilter = 'All';
                                          _selectedTypeFilter = 'All';
                                          _selectedLocationFilter = 'All';
                                          _searchController.clear();
                                        });
                                      },
                                      child: const Text('Clear Filters'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final listing = filteredListings[index];
                                return ListingCard(
                                  listing: listing,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            PropertyDetailScreen(listing: listing),
                                      ),
                                    );
                                  },
                                );
                              },
                              childCount: filteredListings.length,
                            ),
                          ),
              ),
              
              // Bottom spacing
              const SliverToBoxAdapter(
                child: SizedBox(height: 32),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ☀️';
    if (hour < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }
}

IconData _getCategoryIcon(String type) {
    type = type.toLowerCase();
    if (type.contains('apartment')) return Icons.apartment_rounded;
    if (type.contains('house')) return Icons.home_rounded;
    if (type.contains('studio')) return Icons.bungalow_rounded;
    if (type.contains('villa')) return Icons.vaping_rooms_rounded; // Or any suitable icon
    if (type.contains('condo')) return Icons.domain_rounded;
    return Icons.category_rounded;
  }

class _ModernSmallDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final Function(String?) onChanged;
  final ThemeData theme;

  const _ModernSmallDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: Colors.grey[500],
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: Icon(Icons.expand_more_rounded, size: 20, color: theme.colorScheme.primary),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.grey[900]),
              onChanged: onChanged,
              items: items.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// Helper widget for filter sections
class _FilterSection extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;
  final ThemeData theme;

  const _FilterSection({
    required this.label,
    required this.icon,
    required this.child,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.grey[800],
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
