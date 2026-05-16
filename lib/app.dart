import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/products/products_list_screen.dart';
import 'screens/products/product_detail_screen.dart';
import 'screens/products/product_form_screen.dart';
import 'screens/categories/categories_list_screen.dart';
import 'screens/employees/employees_list_screen.dart';
import 'screens/employees/employee_detail_screen.dart';
import 'screens/employees/employee_form_screen.dart';
import 'screens/inventory/stock_movement_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'products',
          builder: (context, state) => const ProductsListScreen(),
        ),
        GoRoute(
          path: 'products/new',
          builder: (context, state) => const ProductFormScreen(),
        ),
        GoRoute(
          path: 'products/edit/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return ProductFormScreen(productId: id);
          },
        ),
        GoRoute(
          path: 'products/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return ProductDetailScreen(productId: id);
          },
        ),
        GoRoute(
          path: 'categories',
          builder: (context, state) => const CategoriesListScreen(),
        ),
        GoRoute(
          path: 'employees',
          builder: (context, state) => const EmployeesListScreen(),
        ),
        GoRoute(
          path: 'employees/new',
          builder: (context, state) => const EmployeeFormScreen(),
        ),
        GoRoute(
          path: 'employees/edit/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return EmployeeFormScreen(employeeId: id);
          },
        ),
        GoRoute(
          path: 'employees/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return EmployeeDetailScreen(employeeId: id);
          },
        ),
        GoRoute(
          path: 'stock-movement',
          builder: (context, state) => const StockMovementScreen(),
        ),
      ],
    ),
  ],
);

class StorageApp extends ConsumerWidget {
  const StorageApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Gestion de Stock',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}