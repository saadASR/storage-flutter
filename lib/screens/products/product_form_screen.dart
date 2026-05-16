import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../providers/products_provider.dart';
import '../../providers/categories_provider.dart';
import '../../widgets/loading_widget.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final int? productId;

  const ProductFormScreen({super.key, this.productId});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _supplierController = TextEditingController();

  Category? _selectedCategory;
  int _selectedCategoryIndex = -1;
  bool _isLoading = false;

  bool get isEditing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadProduct();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    setState(() => _isLoading = true);
    try {
      final product = await ref.read(productProvider(widget.productId!).future);
      _nameController.text = product.name;
      _descriptionController.text = product.description ?? '';
      _quantityController.text = product.quantity.toString();
      _priceController.text = product.price.toString();
      _supplierController.text = product.supplier ?? '';
      _selectedCategory = product.category;
      if (_selectedCategory != null) {
        final categories = ref.read(categoriesProvider).value ?? [];
        final idx = categories.indexWhere((c) => c.id == _selectedCategory!.id);
        if (idx != -1) {
          _selectedCategoryIndex = idx;
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final product = Product(
      id: widget.productId ?? 0,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      quantity: int.parse(_quantityController.text),
      price: double.parse(_priceController.text),
      supplier: _supplierController.text.trim(),
      isLowStock: int.parse(_quantityController.text) <= 5,
      stockStatus: int.parse(_quantityController.text) == 0
          ? 'Out of Stock'
          : int.parse(_quantityController.text) <= 5
              ? 'Low Stock'
              : 'In Stock',
    );

    bool success;
    if (isEditing) {
      success = await ref.read(productsNotifierProvider.notifier).update(product);
    } else {
      success = await ref.read(productsNotifierProvider.notifier).create(product);
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      ref.invalidate(productsProvider);
      context.go('/products');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Produit modifié!' : 'Produit créé!'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la sauvegarde'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    if (_isLoading && isEditing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier')),
        body: const LoadingWidget(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier' : 'Nouveau'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/products'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCard(
                icon: Icons.inventory_2_outlined,
                color: AppTheme.accentColor,
                title: 'Informations du produit',
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Nom du produit',
                    hint: 'Entrez le nom',
                    prefix: Icons.inventory_2_outlined,
                    validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Décrivez le produit',
                    prefix: Icons.description_outlined,
                    maxLines: 3,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildCard(
                icon: Icons.category_outlined,
                color: AppTheme.infoColor,
                title: 'Catégorie',
                children: [
                  categoriesAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => Text('Erreur', style: TextStyle(color: Colors.red)),
                    data: (categories) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButton<int>(
                        value: _selectedCategoryIndex >= 0 && _selectedCategoryIndex < categories.length 
                            ? _selectedCategoryIndex 
                            : null,
                        isExpanded: true,
                        underline: const SizedBox(),
                        hint: Text('Sélectionner', style: TextStyle(color: Colors.grey.shade500)),
                        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
                        items: List.generate(categories.length, (i) {
                          return DropdownMenuItem<int>(
                            key: ValueKey(categories[i].id),
                            value: i,
                            child: Row(
                              children: [
                                Icon(Icons.folder_outlined, size: 18, color: Colors.grey.shade600),
                                const SizedBox(width: 8),
                                Text(categories[i].name),
                              ],
                            ),
                          );
                        }),
                        onChanged: (index) {
                          if (index != null) {
                            setState(() {
                              _selectedCategoryIndex = index;
                              _selectedCategory = categories[index];
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildCard(
                icon: Icons.attach_money,
                color: AppTheme.successColor,
                title: 'Prix et quantité',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _quantityController,
                          label: 'Quantité',
                          hint: '0',
                          prefix: Icons.inventory_outlined,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v?.isEmpty ?? true) return 'Requis';
                            if (int.tryParse(v!) == null) return 'Nombre';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          controller: _priceController,
                          label: 'Prix (DH)',
                          hint: '0.00',
                          prefix: Icons.attach_money,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            if (v?.isEmpty ?? true) return 'Requis';
                            if (double.tryParse(v!) == null) return 'Nombre';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _supplierController,
                    label: 'Fournisseur',
                    hint: 'Nom du fournisseur',
                    prefix: Icons.local_shipping_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(isEditing ? Icons.save : Icons.add_circle_outline),
                            const SizedBox(width: 8),
                            Text(
                              isEditing ? 'Enregistrer' : 'Créer le produit',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color color,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefix,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefix, color: Colors.grey.shade600),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.accentColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.dangerColor),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
    );
  }
}