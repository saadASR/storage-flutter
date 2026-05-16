import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/print_service.dart';
import '../../providers/products_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

class ProductDetailScreen extends ConsumerWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productProvider(productId));
    final historyAsync = ref.watch(productHistoryProvider(productId));
    final isManager = ref.watch(isManagerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du produit'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/products'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {
              productAsync.whenData((product) {
                historyAsync.whenData((history) {
                  PrintService.printProductDetail(product, history);
                });
              });
            },
          ),
          if (isManager)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.go('/products/edit/$productId'),
            ),
        ],
      ),
      body: productAsync.when(
        loading: () => const LoadingWidget(),
        error: (error, _) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(productProvider(productId)),
        ),
        data: (product) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, product),
              const SizedBox(height: 24),
              _buildInfoSection(context, product),
              const SizedBox(height: 24),
              _buildStockSection(context, product),
              const SizedBox(height: 24),
              _buildHistorySection(context, ref, historyAsync),
            ],
          ),
        ),
      ),
      floatingActionButton: isManager
        ? FloatingActionButton(
            heroTag: 'detailFAB',
            onPressed: () => context.go('/stock-movement'),
            child: const Icon(Icons.swap_horiz),
          )
        : null,
    );
  }

  Widget _buildHeader(BuildContext context, product) {
    Color stockColor;
    if (product.quantity == 0) {
      stockColor = const Color(AppColors.outOfStock);
    } else if (product.isLowStock) {
      stockColor = const Color(AppColors.lowStock);
    } else {
      stockColor = const Color(AppColors.inStock);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: stockColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: stockColor),
                  ),
                  child: Text(
                    product.stockStatus,
                    style: TextStyle(
                      color: stockColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (product.category != null) ...[
              const SizedBox(height: 12),
              Chip(
                label: Text(product.category!.name),
                backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
              ),
            ],
            if (product.description != null && product.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                product.description!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, product) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _infoRow('Prix', '${product.price.toStringAsFixed(2)} DH'),
            _infoRow('Quantité', '${product.quantity} unités'),
            if (product.supplier != null && product.supplier!.isNotEmpty)
              _infoRow('Fournisseur', product.supplier!),
            if (product.createdAt != null)
              _infoRow(
                'Créé le',
                DateFormat('dd/MM/yyyy').format(product.createdAt!),
              ),
            if (product.updatedAt != null)
              _infoRow(
                'Modifié le',
                DateFormat('dd/MM/yyyy').format(product.updatedAt!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildStockSection(BuildContext context, product) {
    Color stockColor;
    if (product.quantity == 0) {
      stockColor = const Color(AppColors.outOfStock);
    } else if (product.isLowStock) {
      stockColor = const Color(AppColors.lowStock);
    } else {
      stockColor = const Color(AppColors.inStock);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'État du stock',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: product.quantity > 0 ? (product.quantity / 100).clamp(0.0, 1.0) : 0,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(stockColor),
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${product.quantity} unités',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: stockColor,
                  ),
                ),
                Icon(
                  product.quantity == 0
                      ? Icons.error
                      : product.isLowStock
                          ? Icons.warning
                          : Icons.check_circle,
                  color: stockColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(BuildContext context, WidgetRef ref, AsyncValue historyAsync) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historique',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.invalidate(productHistoryProvider(productId)),
                ),
              ],
            ),
            const Divider(),
            historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Erreur: $e'),
              data: (history) {
                if (history.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('Aucun historique disponible')),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final entry = history[index];
                    final isPositive = entry.change > 0;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isPositive
                            ? Colors.green.withValues(alpha: 0.2)
                            : Colors.red.withValues(alpha: 0.2),
                        child: Icon(
                          isPositive ? Icons.add : Icons.remove,
                          color: isPositive ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        '${isPositive ? '+' : ''}${entry.change} unités',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isPositive ? Colors.green : Colors.red,
                        ),
                      ),
                      subtitle: Text(
                        'Stock: ${entry.previousQuantity} → ${entry.quantity}',
                      ),
                      trailing: Text(
                        DateFormat('dd/MM HH:mm').format(entry.timestamp),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}