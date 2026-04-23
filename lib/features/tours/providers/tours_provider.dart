import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../models/tour_models.dart';

class ToursState {
  final List<TourResponse> tours;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasMore;

  const ToursState({
    this.tours = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  ToursState copyWith({
    List<TourResponse>? tours,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasMore,
  }) {
    return ToursState(
      tours: tours ?? this.tours,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class ToursNotifier extends Notifier<ToursState> {
  @override
  ToursState build() {
    Future.microtask(() => loadTours());
    return const ToursState();
  }

  Future<void> loadTours({bool refresh = false}) async {
    if (state.isLoading) return;
    if (!refresh && !state.hasMore) return;

    final page = refresh ? 1 : state.page;
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient.instance.get(
        '${ApiConfig.tours}?page=$page&pageSize=20',
      );
      final List<dynamic> data = response.data is List ? response.data : [];
      final tours = data.map((j) => TourResponse.fromJson(j as Map<String, dynamic>)).toList();

      state = state.copyWith(
        tours: refresh ? tours : [...state.tours, ...tours],
        isLoading: false,
        page: page + 1,
        hasMore: tours.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> refresh() => loadTours(refresh: true);
}

final toursProvider = NotifierProvider<ToursNotifier, ToursState>(() {
  return ToursNotifier();
});
