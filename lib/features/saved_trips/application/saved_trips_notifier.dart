import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/log_providers.dart';
import '../data/saved_trip_providers.dart';
import '../domain/saved_trip.dart';

final savedTripsProvider =
    AsyncNotifierProvider.autoDispose<SavedTripsNotifier, List<SavedTrip>>(SavedTripsNotifier.new);

class SavedTripsNotifier extends AutoDisposeAsyncNotifier<List<SavedTrip>> {
  @override
  Future<List<SavedTrip>> build() => ref.read(savedTripRepositoryProvider).getAll();

  Future<bool> remove(String id) async {
    final repository = ref.read(savedTripRepositoryProvider);
    try {
      await repository.delete(id);
      state = AsyncData(await repository.getAll());
      ref.read(appLoggerProvider).info('Perjalanan dihapus (id=$id)');
      return true;
    } catch (error) {
      ref.read(appLoggerProvider).error('Gagal menghapus perjalanan (id=$id)', error: error);
      return false;
    }
  }
}
