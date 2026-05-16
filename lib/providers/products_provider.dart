import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/constants/app_constants.dart';
import '../models/product.dart';
import 'auth_provider.dart';

enum StockFilter { all, lowStock, outOfStock }

final stockFilterProvider = StateProvider<StockFilter>((ref) => StockFilter.all);

final searchQueryProvider = StateProvider<String>((ref) => '');

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final filter = ref.watch(stockFilterProvider);
  final search = ref.watch(searchQueryProvider);

  try {
    Map<String, dynamic> queryParams = {};

    if (filter == StockFilter.lowStock) {
      queryParams['stock_status'] = 'low';
    } else if (filter == StockFilter.outOfStock) {
      queryParams['stock_status'] = 'out';
    }

    if (search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final response = await apiClient.get(AppConstants.productsEndpoint, queryParameters: queryParams);
    final data = response.data;
    
    print('PRODUCTS RAW: $data');
    print('PRODUCTS TYPE: ${data.runtimeType}');
    
    List<dynamic> items = [];
    
    if (data is List) {
      items = data;
    } else if (data is Map && data.containsKey('results')) {
      // Paginated response
      items = data['results'] as List? ?? [];
    }
    
    print('PRODUCTS ITEMS: $items');
    
    if (items.isEmpty) {
      return [];
    }
    
    return items.map((json) => Product.fromJson(json)).toList();
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

final productProvider = FutureProvider.family<Product, int>((ref, id) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.get('${AppConstants.productsEndpoint}$id/');
    return Product.fromJson(response.data);
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

final productHistoryProvider = FutureProvider.family<List<ProductHistory>, int>((ref, productId) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.get('${AppConstants.productsEndpoint}$productId/history/');
    final data = response.data;
    
    if (data is! List) {
      return [];
    }
    
    return data.map((json) => ProductHistory.fromJson(json)).toList();
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final ApiClient _apiClient;

  ProductsNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiClient.get(AppConstants.productsEndpoint);
      final data = response.data;
      
      if (data is! List) {
        state = const AsyncValue.data([]);
        return;
      }
      
      state = AsyncValue.data(data.map((json) => Product.fromJson(json)).toList());
    } on ApiException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<bool> create(Product product) async {
    try {
      await _apiClient.post(
        AppConstants.productsEndpoint,
        data: product.toJson(),
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> update(Product product) async {
    try {
      await _apiClient.put(
        '${AppConstants.productsEndpoint}${product.id}/',
        data: product.toJson(),
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await _apiClient.delete('${AppConstants.productsEndpoint}$id/');
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> stockMovement(int productId, int quantity, String type, {String? notes}) async {
    try {
      await _apiClient.post(
        '${AppConstants.productsEndpoint}$productId/',
        data: {
          'quantity': quantity,
          'movement_type': type,
          'notes': notes,
        },
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }
}

final productsNotifierProvider = StateNotifierProvider<ProductsNotifier, AsyncValue<List<Product>>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductsNotifier(apiClient);
});

final lowStockCountProvider = Provider<int>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.when(
    data: (products) => products.where((p) => p.isLowStock || p.quantity == 0).length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

final totalProductsProvider = Provider<int>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.when(
    data: (products) => products.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});