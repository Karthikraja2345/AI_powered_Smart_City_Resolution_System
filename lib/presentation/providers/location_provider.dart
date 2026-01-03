import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/location_service.dart';
import '../../domain/entities/location_data.dart';

// Location Service Provider
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

// Current Location Provider
final currentLocationProvider = FutureProvider<LocationData>((ref) async {
  final locationService = ref.watch(locationServiceProvider);
  return await locationService.getCurrentLocation();
});

// Location State Provider (for manual refresh)
final locationStateProvider =
    StateNotifierProvider<LocationNotifier, AsyncValue<LocationData?>>((ref) {
  return LocationNotifier(ref.read(locationServiceProvider));
});

class LocationNotifier extends StateNotifier<AsyncValue<LocationData?>> {
  final LocationService _locationService;

  LocationNotifier(this._locationService) : super(const AsyncValue.data(null));

  Future<void> fetchCurrentLocation() async {
    state = const AsyncValue.loading();
    try {
      final location = await _locationService.getCurrentLocation();
      state = AsyncValue.data(location);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}
