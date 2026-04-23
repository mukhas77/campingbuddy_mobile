import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:campingbuddy_mobile/features/tours/models/tour_models.dart';
import 'package:campingbuddy_mobile/features/tours/providers/tours_provider.dart';
import 'package:campingbuddy_mobile/features/auth/providers/auth_provider.dart';
import 'package:campingbuddy_mobile/features/tours/widgets/tour_details_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _difficultyFilter;
  bool? _freeOnly;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      ref.read(toursProvider.notifier).loadTours();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final toursState = ref.watch(toursProvider);
    final user = ref.watch(authProvider).user;

    final filteredTours = toursState.tours.where((t) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!t.title.toLowerCase().contains(q) && !t.locationName.toLowerCase().contains(q)) return false;
      }
      if (_difficultyFilter != null && t.difficulty.toLowerCase() != _difficultyFilter) return false;
      if (_freeOnly == true && t.isPaid) return false;
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // App Bar
            SliverAppBar(
              pinned: true,
              floating: true,
              elevation: 0,
              backgroundColor: theme.scaffoldBackgroundColor,
              title: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.explore, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text('CampingBuddy', style: TextStyle(fontWeight: FontWeight.bold, color: primary, fontSize: 17)),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
                if (user?.avatarUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: CircleAvatar(radius: 16, backgroundImage: NetworkImage(user!.avatarUrl!)),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: CircleAvatar(radius: 16, backgroundColor: primary.withOpacity(0.15), child: Icon(Icons.person, size: 18, color: primary)),
                  ),
              ],
            ),

            // Greeting
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user != null ? 'Hello, ${user.firstName}! 👋' : 'Discover Adventures',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('Find your next outdoor experience', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
                    const SizedBox(height: 16),
                    // Search bar
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Search tours, locations...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); })
                            : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(label: 'All', selected: _difficultyFilter == null && _freeOnly == null, onTap: () => setState(() { _difficultyFilter = null; _freeOnly = null; })),
                          const SizedBox(width: 8),
                          _FilterChip(label: 'Free', selected: _freeOnly == true, onTap: () => setState(() => _freeOnly = _freeOnly == true ? null : true)),
                          const SizedBox(width: 8),
                          _FilterChip(label: 'Easy', selected: _difficultyFilter == 'easy', onTap: () => setState(() => _difficultyFilter = _difficultyFilter == 'easy' ? null : 'easy')),
                          const SizedBox(width: 8),
                          _FilterChip(label: 'Moderate', selected: _difficultyFilter == 'moderate', onTap: () => setState(() => _difficultyFilter = _difficultyFilter == 'moderate' ? null : 'moderate')),
                          const SizedBox(width: 8),
                          _FilterChip(label: 'Hard', selected: _difficultyFilter == 'hard', onTap: () => setState(() => _difficultyFilter = _difficultyFilter == 'hard' ? null : 'hard')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Available Tours', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text('${filteredTours.length} tours', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Loading initial
            if (toursState.isLoading && filteredTours.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),

            // Error
            if (toursState.error != null && filteredTours.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
                        const SizedBox(height: 16),
                        Text(toursState.error!, textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.error)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: () => ref.read(toursProvider.notifier).refresh(), child: const Text('Retry')),
                      ],
                    ),
                  ),
                ),
              ),

            // Empty state
            if (!toursState.isLoading && filteredTours.isEmpty && toursState.error == null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.terrain, size: 64, color: theme.colorScheme.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No tours found', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
                    ],
                  ),
                ),
              ),

            // Tour cards
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    if (i == filteredTours.length) {
                      if (toursState.isLoading) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
                      return const SizedBox(height: 80);
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TourCard(tour: filteredTours[i]),
                    );
                  },
                  childCount: filteredTours.length + 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? primary : theme.dividerColor),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: selected ? Colors.white : theme.colorScheme.onSurface)),
      ),
    );
  }
}

class TourCard extends StatelessWidget {
  final TourResponse tour;
  const TourCard({super.key, required this.tour});

  Color _difficultyColor(String d) {
    switch (d.toLowerCase()) {
      case 'easy': return const Color(0xFF22C55E);
      case 'hard': return const Color(0xFFEF4444);
      default: return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final imageUrl = tour.imageUrl ?? 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800&q=80';

    return GestureDetector(
      onTap: () => TourDetailsSheet.show(context, tour),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: theme.colorScheme.onSurface.withOpacity(0.05)),
                  errorWidget: (_, __, ___) => Container(color: primary.withOpacity(0.1), child: Icon(Icons.terrain, color: primary, size: 48)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(tour.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  // Location & Date row
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 3),
                      Expanded(child: Text(tour.locationName, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55)), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 8),
                      Icon(Icons.calendar_today_outlined, size: 12, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 3),
                      Text(tour.formattedDate, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Tags row
                  Row(
                    children: [
                      // Difficulty badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _difficultyColor(tour.difficulty).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tour.difficulty.isNotEmpty ? '${tour.difficulty[0].toUpperCase()}${tour.difficulty.substring(1)}' : '',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _difficultyColor(tour.difficulty)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Duration
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: theme.colorScheme.onSurface.withOpacity(0.07), borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 11, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                            const SizedBox(width: 3),
                            Text(tour.formattedDuration, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.6))),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Price
                      Text(
                        tour.isPaid ? '\$${tour.price.toStringAsFixed(0)}' : 'Free',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: tour.isPaid ? primary : const Color(0xFF22C55E)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Host + Participants
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: primary.withOpacity(0.15),
                        backgroundImage: tour.creator.avatarUrl != null ? NetworkImage(tour.creator.avatarUrl!) : null,
                        child: tour.creator.avatarUrl == null ? Icon(Icons.person, size: 14, color: primary) : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tour.creator.fullName.isNotEmpty ? tour.creator.fullName : tour.creator.username,
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.people_outline, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.4)),
                      const SizedBox(width: 4),
                      Text(
                        '${tour.currentParticipants}/${tour.maxParticipants}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.55)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
