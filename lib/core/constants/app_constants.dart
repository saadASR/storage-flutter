import 'package:flutter_riverpod/flutter_riverpod.dart';

final baseUrlProvider = StateProvider<String>((ref) => 'http://192.168.100.94:8000/api');

class AppConstants {
  static const String localUrl = 'http://127.0.0.1:8000/api';

  static const String loginEndpoint = '/auth/login/';
  static const String logoutEndpoint = '/auth/logout/';
  static const String userProfileEndpoint = '/users/me/';
  static const String usersListEndpoint = '/users/';

  static const String productsEndpoint = '/products/';
  static const String categoriesEndpoint = '/categories/';
  static const String employeesEndpoint = '/employees/';
  static const String movementsEndpoint = '/movements/';

  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
}

class AppColors {
  static const int primary = 0xFF7C3AED;
  static const int primaryLight = 0xFFA78BFA;
  static const int secondary = 0xFFF97316;
  static const int error = 0xFFef4444;
  static const int success = 0xFF22c55e;
  static const int warning = 0xFFf59e0b;

  static const int lowStock = 0xFFf59e0b;
  static const int outOfStock = 0xFFef4444;
  static const int inStock = 0xFF22c55e;
}

class StockStatus {
  static const String inStock = 'En Stock';
  static const String lowStock = 'Stock Faible';
  static const String outOfStock = 'Rupture';
}