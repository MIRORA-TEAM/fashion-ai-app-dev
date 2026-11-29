import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/api_client.dart';
import '../../../services/saved_tryon_service.dart';
import '../models/saved_try_on_model.dart';

final savedTryOnLoadingProvider = StateProvider<bool>((ref) => false);
final savedTryOnErrorProvider = StateProvider<String?>((ref) => null);

class SavedTryOnNotifier extends StateNotifier<List<SavedTryOn>> {
  SavedTryOnNotifier(this._service, this._ref) : super(const []) {
    loadSavedTryOns();
  }

  final SavedTryOnService _service;
  final Ref _ref;

  Future<void> loadSavedTryOns() async {
    _ref.read(savedTryOnLoadingProvider.notifier).state = true;
    _ref.read(savedTryOnErrorProvider.notifier).state = null;
    try {
      final items = await _service.getSavedTryOns();
      state = items;
      _ref.read(savedTryOnLoadingProvider.notifier).state = false;
    } on ApiException catch (e) {
      _ref.read(savedTryOnLoadingProvider.notifier).state = false;
      if (e.isUnauthorized) {
        state = const [];
      } else {
        _ref.read(savedTryOnErrorProvider.notifier).state = e.message;
      }
    } catch (e) {
      _ref.read(savedTryOnLoadingProvider.notifier).state = false;
      _ref.read(savedTryOnErrorProvider.notifier).state =
          e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<SavedTryOn> saveLook({
    required Uint8List imageBytes,
    String? productId,
    String? garmentName,
  }) async {
    final newItem = await _service.saveTryOn(
      imageBytes: imageBytes,
      productId: productId,
      garmentName: garmentName,
    );
    state = [newItem, ...state];
    return newItem;
  }

  Future<void> remove(String id) async {
    try {
      await _service.deleteSavedTryOn(id);
    } catch (_) {
      // Still remove locally if already deleted on backend
    }
    state = state.where((item) => item.id != id).toList();
  }

  Future<void> refresh() async {
    await loadSavedTryOns();
  }
}

final savedTryOnProvider =
    StateNotifierProvider<SavedTryOnNotifier, List<SavedTryOn>>(
  (ref) {
    final service = ref.watch(savedTryOnServiceProvider);
    return SavedTryOnNotifier(service, ref);
  },
);
