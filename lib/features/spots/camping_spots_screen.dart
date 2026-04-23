import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:campingbuddy_mobile/core/api/api_client.dart';
import 'package:campingbuddy_mobile/core/api/api_config.dart';

class CampingSpot {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final double rating;

  CampingSpot({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    required this.rating,
  });

  factory CampingSpot.fromJson(Map<String, dynamic> json) => CampingSpot(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        latitude: (json['latitude'] ?? 0).toDouble(),
        longitude: (json['longitude'] ?? 0).toDouble(),
        imageUrl: json['imageUrl'] ?? json['imageUrls'],
        rating: (json['averageRating'] ?? json['rating'] ?? 0).toDouble(),
      );
}

final spotsProvider = FutureProvider<List<CampingSpot>>((ref) async {
  final res = await ApiClient.instance.get(ApiConfig.campingSpots);
  final data = res.data as List? ?? [];
  return data.map((j) => CampingSpot.fromJson(j as Map<String, dynamic>)).toList();
});

class CampingSpotsScreen extends ConsumerStatefulWidget {
  const CampingSpotsScreen({super.key});

  @override
  ConsumerState<CampingSpotsScreen> createState() => _CampingSpotsScreenState();
}

class _CampingSpotsScreenState extends ConsumerState<CampingSpotsScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  CampingSpot? _selectedSpot;

  // Default center (can be updated to user's location later)
  static const CameraPosition _defaultPos = CameraPosition(
    target: LatLng(40.7128, -74.0060), // New York as fallback
    zoom: 10,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final spotsAsync = ref.watch(spotsProvider);

    return Scaffold(
      body: Stack(
        children: [
          spotsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error loading spots: $e')),
            data: (spots) {
              final markers = spots.map((spot) {
                return Marker(
                  markerId: MarkerId(spot.id),
                  position: LatLng(spot.latitude, spot.longitude),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                  onTap: () {
                    setState(() => _selectedSpot = spot);
                  },
                );
              }).toSet();

              return GoogleMap(
                initialCameraPosition: spots.isNotEmpty
                    ? CameraPosition(target: LatLng(spots.first.latitude, spots.first.longitude), zoom: 8)
                    : _defaultPos,
                markers: markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                mapToolbarEnabled: false,
                zoomControlsEnabled: false,
                onMapCreated: (GoogleMapController controller) {
                  _controller.complete(controller);
                },
                onTap: (_) => setState(() => _selectedSpot = null),
              );
            },
          ),

          // Top Search Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search camping spots...',
                    prefixIcon: const Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ),
            ),
          ),

          // Bottom Details Card
          if (_selectedSpot != null)
            Positioned(
              bottom: 16, left: 16, right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        image: _selectedSpot!.imageUrl != null
                            ? DecorationImage(image: NetworkImage(ApiConfig.getImageUrl(_selectedSpot!.imageUrl)!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _selectedSpot!.imageUrl == null ? Icon(Icons.terrain, color: primary, size: 32) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_selectedSpot!.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text(_selectedSpot!.description, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.star, size: 14, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(_selectedSpot!.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () {}, // Navigate to spot details
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      style: IconButton.styleFrom(backgroundColor: primary.withValues(alpha: 0.1), foregroundColor: primary),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
