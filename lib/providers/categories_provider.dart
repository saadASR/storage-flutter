import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/constants/app_constants.dart';
import '../models/category.dart';
import 'auth_provider.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.get(AppConstants.categoriesEndpoint);
    final data = response.data;
    
    List<dynamic> items = [];
    if (data is List) {
      items = data;
    } else if (data is Map && data.containsKey('results')) {
      items = data['results'] as List? ?? [];
    }
    
    return items.map((json) => Category.fromJson(json)).toList();
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

class CategoriesNotifier extends StateNotifier<AsyncValue<List<Category>>> {
  final ApiClient _apiClient;

  CategoriesNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
final response = await _apiClient.get(AppConstants.categoriesEndpoint);
    final data = response.data;
    
    List<dynamic> items = [];
    if (data is List) {
      items = data;
    } else if (data is Map && data.containsKey('results')) {
      items = data['results'] as List? ?? [];
    }
    
    state = AsyncValue.data(items.map((json) => Category.fromJson(json)).toList());
    } on ApiException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<bool> create(Category category) async {
    try {
      await _apiClient.post(
        AppConstants.categoriesEndpoint,
        data: category.toJson(),
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> update(Category category) async {
    try {
      await _apiClient.put(
        '${AppConstants.categoriesEndpoint}${category.id}/',
        data: category.toJson(),
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await _apiClient.delete('${AppConstants.categoriesEndpoint}$id/');
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }
}

final categoriesNotifierProvider = StateNotifierProvider<CategoriesNotifier, AsyncValue<List<Category>>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CategoriesNotifier(apiClient);
});