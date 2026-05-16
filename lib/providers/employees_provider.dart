import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/constants/app_constants.dart';
import '../models/employee.dart';
import 'auth_provider.dart';

final employeeSearchProvider = StateProvider<String>((ref) => '');

final positionFilterProvider = StateProvider<String?>((ref) => null);

final employeesProvider = FutureProvider<List<Employee>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final search = ref.watch(employeeSearchProvider);
  final position = ref.watch(positionFilterProvider);

  try {
    Map<String, dynamic> queryParams = {};

    if (search.isNotEmpty) {
      queryParams['search'] = search;
    }

    if (position != null && position.isNotEmpty) {
      queryParams['position'] = position;
    }

    final response = await apiClient.get(AppConstants.employeesEndpoint, queryParameters: queryParams);
    final data = response.data;
    
    List<dynamic> items = [];
    
    if (data is List) {
      items = data;
    } else if (data is Map && data.containsKey('results')) {
      items = data['results'] as List? ?? [];
    }
    
    return items.map((json) => Employee.fromJson(json)).toList();
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

final employeeProvider = FutureProvider.family<Employee, int>((ref, id) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.get('${AppConstants.employeesEndpoint}$id/');
    return Employee.fromJson(response.data);
  } on ApiException catch (e) {
    throw Exception(e.message);
  }
});

class EmployeesNotifier extends StateNotifier<AsyncValue<List<Employee>>> {
  final ApiClient _apiClient;

  EmployeesNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiClient.get(AppConstants.employeesEndpoint);
      final data = response.data;
      
      if (data is! List) {
        state = const AsyncValue.data([]);
        return;
      }
      
      state = AsyncValue.data(data.map((json) => Employee.fromJson(json)).toList());
    } on ApiException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<bool> create(Employee employee) async {
    try {
      await _apiClient.post(
        AppConstants.employeesEndpoint,
        data: employee.toJson(),
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> update(Employee employee) async {
    try {
      await _apiClient.put(
        '${AppConstants.employeesEndpoint}${employee.id}/',
        data: employee.toJson(),
      );
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await _apiClient.delete('${AppConstants.employeesEndpoint}$id/');
      await load();
      return true;
    } on ApiException catch (e) {
      return false;
    }
  }
}

final employeesNotifierProvider = StateNotifierProvider<EmployeesNotifier, AsyncValue<List<Employee>>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return EmployeesNotifier(apiClient);
});

final totalEmployeesProvider = Provider<int>((ref) {
  final employeesAsync = ref.watch(employeesProvider);
  return employeesAsync.when(
    data: (employees) => employees.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

final uniquePositionsProvider = Provider<List<String>>((ref) {
  final employeesAsync = ref.watch(employeesProvider);
  return employeesAsync.when(
    data: (employees) {
      final positions = employees.map((e) => e.position).where((p) => p.isNotEmpty).toSet().toList();
      positions.sort();
      return positions;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});