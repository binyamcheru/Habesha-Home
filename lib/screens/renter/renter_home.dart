import 'package:flutter/material.dart';
import '../../services/listing_service.dart';
import '../../models/listing_model.dart';
import 'property_detail_screen.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/filter_chip_widget.dart';
import '../../widgets/app_logo.dart';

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
          (_selectedPriceFilter == 'Low' && listing.price < 1000) ||
          (_selectedPriceFilter == 'Medium' &&
              listing.price >= 1000 &&
              listing.price < 2000) ||
          (_selectedPriceFilter == 'High' && listing.price >= 2000);
      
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
      backgroundColor: Colors.grey[50],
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
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading listings',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final allListings = snapshot.data ?? [];
          
          // Update cached listings for filter calculations
          _allListings = allListings;
          
          final filteredListings = _filterListings(allListings);
          
          // Featured listings: first 3 listings (or all if less than 3)
          final featuredListings = allListings.take(3).toList();

          return CustomScrollView(
            slivers: [
              // Modern App Bar with Gradient
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: theme.colorScheme.primary,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withOpacity(0.85),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.home_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Explore Homes',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Find your perfect place',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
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
              
              // Search Bar and Content
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Modern Search Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search by location, type, or price...',
                            hintStyle: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 15,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: theme.colorScheme.primary,
                              size: 24,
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

                    // Modern Filters Section
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Filter Header
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      theme.colorScheme.primary.withOpacity(0.15),
                                      theme.colorScheme.primary.withOpacity(0.08),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.tune_rounded,
                                  color: theme.colorScheme.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Filters',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey[900],
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const Spacer(),
                              if (_selectedPriceFilter != 'All' || 
                                  _selectedTypeFilter != 'All' || 
                                  _selectedLocationFilter != 'All')
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedPriceFilter = 'All';
                                      _selectedTypeFilter = 'All';
                                      _selectedLocationFilter = 'All';
                                    });
                                  },
                                  child: Text(
                                    'Clear All',
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          
                          // Price Range Filter
                          _FilterSection(
                            label: 'Price Range',
                            icon: Icons.payments_outlined,
                            theme: theme,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilterChipWidget(
                                  label: 'All',
                                  isSelected: _selectedPriceFilter == 'All',
                                  onTap: () => setState(() => _selectedPriceFilter = 'All'),
                                ),
                                FilterChipWidget(
                                  label: 'Low (<\$1k)',
                                  isSelected: _selectedPriceFilter == 'Low',
                                  onTap: () => setState(() => _selectedPriceFilter = 'Low'),
                                ),
                                FilterChipWidget(
                                  label: 'Medium (\$1k-\$2k)',
                                  isSelected: _selectedPriceFilter == 'Medium',
                                  onTap: () => setState(() => _selectedPriceFilter = 'Medium'),
                                ),
                                FilterChipWidget(
                                  label: 'High (>\$2k)',
                                  isSelected: _selectedPriceFilter == 'High',
                                  onTap: () => setState(() => _selectedPriceFilter = 'High'),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Property Type Filter
                          if (_uniqueTypes.isNotEmpty)
                            _FilterSection(
                              label: 'Property Type',
                              icon: Icons.home_outlined,
                              theme: theme,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _uniqueTypes.map((type) => FilterChipWidget(
                                  label: type,
                                  isSelected: _selectedTypeFilter == type,
                                  onTap: () => setState(() => _selectedTypeFilter = type),
                                )).toList(),
                              ),
                            ),
                          
                          if (_uniqueTypes.isNotEmpty)
                            const SizedBox(height: 20),
                          
                          // Location Filter
                          if (_uniqueLocations.isNotEmpty)
                            _FilterSection(
                              label: 'Location',
                              icon: Icons.location_on_outlined,
                              theme: theme,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _uniqueLocations.map((location) => FilterChipWidget(
                                  label: location,
                                  isSelected: _selectedLocationFilter == location,
                                  onTap: () => setState(() => _selectedLocationFilter = location),
                                )).toList(),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Featured Homes (Horizontal Scroll)
                    if (featuredListings.isNotEmpty) ...[ 
                      Padding(
                        padding: const EdgeInsets.only(left: 20, top: 8, bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    theme.colorScheme.primary.withOpacity(0.15),
                                    theme.colorScheme.primary.withOpacity(0.08),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.star_rounded,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Featured Homes',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                                letterSpacing: -0.5,
                                color: Colors.grey[900],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 320,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: featuredListings.length,
                          itemBuilder: (context, index) {
                            final listing = featuredListings[index];
                            return Container(
                              width: 300,
                              margin: const EdgeInsets.only(right: 16),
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
                      const SizedBox(height: 16),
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
