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
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppLogo(),
        ),
        title: const Text('Explore Homes'),
        elevation: 0,
      ),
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

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by location, type, or price...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) {
                      setState(() {}); // Trigger rebuild for search
                    },
                  ),
                ),

                // Filter Chips
                SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      // Price Filters
                      const Text(
                        'Price:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChipWidget(
                        label: 'All',
                        isSelected: _selectedPriceFilter == 'All',
                        onTap: () => setState(() => _selectedPriceFilter = 'All'),
                      ),
                      const SizedBox(width: 8),
                      FilterChipWidget(
                        label: 'Low (<\$1k)',
                        isSelected: _selectedPriceFilter == 'Low',
                        onTap: () => setState(() => _selectedPriceFilter = 'Low'),
                      ),
                      const SizedBox(width: 8),
                      FilterChipWidget(
                        label: 'Medium',
                        isSelected: _selectedPriceFilter == 'Medium',
                        onTap: () => setState(() => _selectedPriceFilter = 'Medium'),
                      ),
                      const SizedBox(width: 8),
                      FilterChipWidget(
                        label: 'High (>\$2k)',
                        isSelected: _selectedPriceFilter == 'High',
                        onTap: () => setState(() => _selectedPriceFilter = 'High'),
                      ),
                      const SizedBox(width: 16),
                      // Type Filters
                      const Text(
                        'Type:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ..._uniqueTypes.map((type) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChipWidget(
                              label: type,
                              isSelected: _selectedTypeFilter == type,
                              onTap: () => setState(() => _selectedTypeFilter = type),
                            ),
                          )),
                      const SizedBox(width: 16),
                      // Location Filters
                      const Text(
                        'Location:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ..._uniqueLocations.map((location) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChipWidget(
                              label: location,
                              isSelected: _selectedLocationFilter == location,
                              onTap: () =>
                                  setState(() => _selectedLocationFilter = location),
                            ),
                          )),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Featured Homes (Horizontal Scroll)
                if (featuredListings.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
                    child: Text(
                      'Featured Homes',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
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
                        return SizedBox(
                          width: 300,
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
                  const SizedBox(height: 8),
                ],

                // All Homes (Vertical List)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 8, bottom: 16),
                  child: Text(
                    allListings.isEmpty ? 'No Properties Available' : 'All Listings (${filteredListings.length})',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: allListings.isEmpty
                      ? Padding(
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
                        )
                      : filteredListings.isEmpty
                          ? Padding(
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
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredListings.length,
                              itemBuilder: (context, index) {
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
                            ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
