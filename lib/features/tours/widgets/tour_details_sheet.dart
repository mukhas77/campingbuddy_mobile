import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:campingbuddy_mobile/features/tours/models/tour_models.dart';
import 'package:campingbuddy_mobile/features/auth/providers/auth_provider.dart';
import 'package:campingbuddy_mobile/core/api/api_client.dart';
import 'package:campingbuddy_mobile/core/api/api_config.dart';

class TourDetailsSheet extends ConsumerStatefulWidget {
  final TourResponse tour;
  const TourDetailsSheet({super.key, required this.tour});

  static Future<void> show(BuildContext context, TourResponse tour) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TourDetailsSheet(tour: tour),
    );
  }

  @override
  ConsumerState<TourDetailsSheet> createState() => _TourDetailsSheetState();
}

class _TourDetailsSheetState extends ConsumerState<TourDetailsSheet> {
  bool _isJoining = false;
  bool _isJoined = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isJoined = widget.tour.isJoined;
  }

  Future<void> _joinTour() async {
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated) {
      Navigator.pop(context);
      return;
    }
    setState(() { _isJoining = true; _error = null; });
    try {
      await ApiClient.instance.post(ApiConfig.joinTour(widget.tour.id), data: {});
      setState(() { _isJoined = true; _isJoining = false; });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isJoining = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final tour = widget.tour;
    final imageUrl = tour.imageUrl ?? 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800&q=80';

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40, height: 4,
                decoration: BoxDecoration(color: theme.dividerColor, borderRadius: BorderRadius.circular(2)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero image
                      Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              height: 220,
                              color: primary.withValues(alpha: 0.1),
                              child: Icon(Icons.terrain, size: 64, color: primary),
                            ),
                          ),
                          Positioned(
                            top: 16, left: 16,
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle),
                                child: const Icon(Icons.close, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                          if (tour.isCancelled)
                            Positioned(
                              top: 16, right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: theme.colorScheme.error, borderRadius: BorderRadius.circular(8)),
                                child: const Text('Cancelled', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title + price
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(tour.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: tour.isPaid ? primary.withValues(alpha: 0.1) : const Color(0xFF22C55E).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tour.isPaid ? '\$${tour.price.toStringAsFixed(0)}' : 'Free',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: tour.isPaid ? primary : const Color(0xFF22C55E),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Stat chips
                            Wrap(
                              spacing: 10, runSpacing: 10,
                              children: [
                                _StatChip(icon: Icons.location_on_outlined, label: tour.locationName),
                                _StatChip(icon: Icons.calendar_today_outlined, label: '${tour.formattedDate} • ${tour.formattedDuration}'),
                                _StatChip(icon: Icons.signal_cellular_alt, label: tour.difficulty.isNotEmpty ? '${tour.difficulty[0].toUpperCase()}${tour.difficulty.substring(1)}' : 'Moderate'),
                                _StatChip(icon: Icons.people_outline, label: '${tour.currentParticipants}/${tour.maxParticipants} joined'),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Guide
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: theme.dividerColor),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: primary.withValues(alpha: 0.15),
                                    backgroundImage: tour.creator.avatarUrl != null ? NetworkImage(tour.creator.avatarUrl!) : null,
                                    child: tour.creator.avatarUrl == null ? Icon(Icons.person, color: primary) : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(tour.creator.fullName.isNotEmpty ? tour.creator.fullName : tour.creator.username, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                                        Text('Tour Guide', style: theme.textTheme.bodySmall?.copyWith(color: primary)),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Description
                            Text('About This Tour', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(tour.description, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6, color: theme.colorScheme.onSurface.withValues(alpha: 0.75))),

                            if (tour.meetingPoint != null) ...[
                              const SizedBox(height: 20),
                              Text('Meeting Point', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.pin_drop_outlined, size: 16, color: primary),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(tour.meetingPoint!, style: theme.textTheme.bodyMedium)),
                                ],
                              ),
                            ],

                            if (tour.equipmentList != null && tour.equipmentList!.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Text('What to Bring', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...tour.equipmentList!.split(',').map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline, size: 16, color: primary),
                                    const SizedBox(width: 8),
                                    Text(item.trim(), style: theme.textTheme.bodyMedium),
                                  ],
                                ),
                              )),
                            ],

                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: theme.colorScheme.error.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                                child: Text(_error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 13)),
                              ),
                            ],
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom CTA
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4))],
                ),
                child: SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: tour.isCancelled || tour.isCreator || _isJoining ? null : _isJoined ? () {} : _joinTour,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isJoined ? const Color(0xFF22C55E) : primary,
                      disabledBackgroundColor: _isJoined ? const Color(0xFF22C55E) : null,
                    ),
                    child: _isJoining
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text(
                            tour.isCancelled ? 'Tour Cancelled' : tour.isCreator ? 'Your Tour' : _isJoined ? '✓ Joined' : 'Join Tour',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
