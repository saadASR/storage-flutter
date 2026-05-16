import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/constants/app_constants.dart';
import '../models/stock_movement.dart';
import 'auth_provider.dart';

final movementsProvider = FutureProvider<List<StockMovement>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.get(AppConstants.movementsEndpoint);
    final data = response.data;

    if (data is! List) {
      return [];
    }

    return data.map((json) => StockMovement.fromJson(json)).toList();
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

final movementsByProductProvider = FutureProvider.family<List<StockMovement>, int>((ref, productId) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.get(
      AppConstants.movementsEndpoint,
      queryParameters: {'product': productId},
    );
    final data = response.data;

    if (data is! List) {
      return [];
    }

    return data.map((json) => StockMovement.fromJson(json)).toList();
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

class MovementsNotifier extends StateNotifier<AsyncValue<List<StockMovement>>> {
  final ApiClient _apiClient;

  MovementsNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiClient.get(AppConstants.movementsEndpoint);
      final data = response.data;

      if (data is! List) {
        state = const AsyncValue.data([]);
        return;
      }

      state = AsyncValue.data(data.map((json) => StockMovement.fromJson(json)).toList());
    } on ApiException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<bool> createMovement(int productId, int quantity, String movementType, {String? notes}) async {
    try {
      await _apiClient.post(
        AppConstants.movementsEndpoint,
        data: {
          'product': productId,
          'quantity': quantity,
          'movement_type': movementType,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }
}

final movementsNotifierProvider = StateNotifierProvider<MovementsNotifier, AsyncValue<List<StockMovement>>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MovementsNotifier(apiClient);
});