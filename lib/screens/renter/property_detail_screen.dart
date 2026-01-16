import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/listing_model.dart';
import '../../models/review_model.dart';
import '../../services/favorite_service.dart';
import '../../services/chat_service.dart';
import '../../services/review_service.dart';
import '../../services/booking_service.dart';
import '../../widgets/primary_button.dart';
import '../common/chat_detail_screen.dart';
import 'booking_screen.dart';
import 'write_review_screen.dart';

class PropertyDetailScreen extends StatelessWidget {
  final Listing listing;
  const PropertyDetailScreen({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Premium Hero Image with Gradient
              SliverAppBar(
                expandedHeight: 450,
                pinned: true,
                elevation: 0,
                backgroundColor: theme.colorScheme.primary,
                leading: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1A1C1E), size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                actions: [
                  StreamBuilder<Set<String>>(
                    stream: FavoriteService().getFavoriteListingIds(),
                    builder: (context, snapshot) {
                      final isFav = snapshot.data?.contains(listing.id) ?? false;
                      return Container(
                        margin: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                            color: isFav ? Colors.redAccent : const Color(0xFF1A1C1E),
                            size: 22,
                          ),
                          onPressed: () => FavoriteService().toggleFavorite(listing.id),
                        ),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'listing_image_${listing.id}',
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          listing.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: const Color(0xFFF1F5F9),
                            child: const Center(
                              child: Icon(Icons.broken_image_rounded, size: 64, color: Color(0xFFCBD5E1)),
                            ),
                          ),
                        ),
                        // Cinematic Gradient Overlay
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.4),
                                Colors.transparent,
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                              stops: const [0.0, 0.2, 0.7, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Content Container
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -30, 0),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 32, 28, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badge and Rating Row (Mock rating for UI)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                listing.type.toUpperCase(),
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.orange, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  listing.rating > 0 ? listing.rating.toStringAsFixed(1) : 'New',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[900],
                                  ),
                                ),
                                if (listing.reviewCount > 0)
                                  Text(
                                    ' (${listing.reviewCount} reviews)',
                                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Title
                        Text(
                          listing.title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.grey[900],
                            fontSize: 28,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Location
                        Row(
                          children: [
                            Icon(Icons.location_on_rounded, size: 18, color: theme.colorScheme.primary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                listing.location,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Quick Specs Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SpecCard(
                              icon: Icons.king_bed_rounded,
                              value: '${listing.bedrooms}',
                              label: 'Bedrooms',
                              theme: theme,
                            ),
                            _SpecCard(
                              icon: Icons.bathtub_rounded,
                              value: '${listing.bathrooms}',
                              label: 'Bathrooms',
                              theme: theme,
                            ),
                            _SpecCard(
                              icon: Icons.space_dashboard_rounded,
                              value: '${listing.size.toStringAsFixed(0)}',
                              label: 'Square Ft',
                              theme: theme,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Divider
                        Divider(color: Colors.grey[200], thickness: 1),
                        const SizedBox(height: 32),
                        // About Section
                        Text(
                          'About this place',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.grey[900],
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          listing.description,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                            height: 1.7,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Features Grid
                        if (listing.features.isNotEmpty) ...[
                          Text(
                            'Amenities',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey[900],
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 3.5,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            children: listing.features.map((feature) {
                              return _FeatureRow(
                                icon: _getAmenityIcon(feature),
                                label: feature,
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 32),
                        // Reviews Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Reviews',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.grey[900],
                                letterSpacing: -0.3,
                              ),
                            ),
                            // Write Review Button
                            if (FirebaseAuth.instance.currentUser != null)
                              FutureBuilder<List<bool>>(
                                future: Future.wait([
                                  BookingService().hasStayed(FirebaseAuth.instance.currentUser!.uid, listing.id),
                                  ReviewService().hasUserReviewed(FirebaseAuth.instance.currentUser!.uid, listing.id),
                                ]),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    final hasStayed = snapshot.data![0];
                                    final hasReviewed = snapshot.data![1];
                                    
                                    if (hasStayed && !hasReviewed) {
                                      return TextButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => WriteReviewScreen(
                                                listingId: listing.id,
                                                listingTitle: listing.title,
                                                listingImage: listing.imageUrl,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.rate_review_rounded, size: 18),
                                        label: const Text('Write Review', style: TextStyle(fontWeight: FontWeight.bold)),
                                      );
                                    }
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<List<Review>>(
                          stream: ReviewService().getReviews(listing.id),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            final reviews = snapshot.data ?? [];
                            if (reviews.isEmpty) {
                              return Text(
                                'No reviews yet. Be the first to stay!',
                                style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic),
                              );
                            }
                            // Limit to 3 for preview, or showing all? Let's show all for now as list is small
                            return ListView.separated(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: reviews.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                final review = reviews[index];
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            review.renterName,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                          ),
                                          Text(
                                            timeago.format(review.timestamp),
                                            style: TextStyle(color: Colors.grey[400], fontSize: 11),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: List.generate(5, (i) {
                                          return Icon(
                                            Icons.star_rounded,
                                            size: 14,
                                            color: i < review.rating ? Colors.amber : Colors.grey[300],
                                          );
                                        }),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        review.comment,
                                        style: TextStyle(color: Colors.grey[700], fontSize: 14, height: 1.4),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Floating Bottom Navigation Bar for Booking
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A1C1E).withOpacity(0.1),
                    blurRadius: 30,
                    offset: const Offset(0, -10),
                  ),
                ],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL PRICE',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${listing.price.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: theme.colorScheme.primary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'ETB',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Text(
                                '/mo',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Chat Button
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.chat_bubble_outline_rounded, color: theme.colorScheme.primary),
                      onPressed: () => _contactHost(context),
                      tooltip: 'Contact Host',
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 140,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingScreen(listing: listing),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 12,
                        shadowColor: theme.colorScheme.primary.withOpacity(0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text(
                        'BOOK NOW',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _contactHost(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to contact the host')),
      );
      return;
    }

    if (currentUser.uid == listing.ownerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot chat with yourself')),
      );
      return;
    }

    try {
      final chatId = await ChatService().startChat(
        ownerId: listing.ownerId,
        listingId: listing.id,
        listingTitle: listing.title,
        listingImage: listing.imageUrl,
      );

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              chatId: chatId,
              otherUserName: 'Host', // Ideally fetch owner name
              listingTitle: listing.title,
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting chat: $e')),
        );
      }
    }
  }
}

  IconData _getAmenityIcon(String feature) {
    feature = feature.toLowerCase();
    if (feature.contains('wifi')) return Icons.wifi_rounded;
    if (feature.contains('pool')) return Icons.pool_rounded;
    if (feature.contains('ac') || feature.contains('air conditioning')) return Icons.ac_unit_rounded;
    if (feature.contains('parking')) return Icons.local_parking_rounded;
    if (feature.contains('kitchen')) return Icons.kitchen_rounded;
    if (feature.contains('gym')) return Icons.fitness_center_rounded;
    if (feature.contains('laundry')) return Icons.local_laundry_service_rounded;
    if (feature.contains('tv')) return Icons.tv_rounded;
    if (feature.contains('pet')) return Icons.pets_rounded;
    return Icons.check_circle_outline_rounded;
  }

class _SpecCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final ThemeData theme;

  const _SpecCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.of(context).size.width - 76) / 3,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: Colors.grey[700]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
