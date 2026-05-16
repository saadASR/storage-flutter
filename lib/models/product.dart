import 'category.dart';

class Product {
  final int id;
  final String name;
  final String? description;
  final Category? category;
  final int quantity;
  final double price;
  final String? supplier;
  final bool isLowStock;
  final String stockStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    this.description,
    this.category,
    required this.quantity,
    required this.price,
    this.supplier,
    required this.isLowStock,
    required this.stockStatus,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(dynamic json) {
    if (json is! Map) {
      return Product(
        id: 0,
        name: '',
        quantity: 0,
        price: 0,
        isLowStock: false,
        stockStatus: 'In Stock',
      );
    }
    
    // Handle price - might be int, double, or string
    double priceValue = 0;
    var priceField = json['price'];
    if (priceField is double) {
      priceValue = priceField;
    } else if (priceField is int) {
      priceValue = priceField.toDouble();
    } else if (priceField is String) {
      priceValue = double.tryParse(priceField) ?? 0;
    }
    
    return Product(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      quantity: json['quantity'] ?? 0,
      price: priceValue,
      supplier: json['supplier']?.toString(),
      isLowStock: json['is_low_stock'] ?? false,
      stockStatus: json['stock_status']?.toString() ?? 'In Stock',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category?.id,
      'quantity': quantity,
      'price': price,
      'supplier': supplier,
    };
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    Category? category,
    int? quantity,
    double? price,
    String? supplier,
    bool? isLowStock,
    String? stockStatus,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      supplier: supplier ?? this.supplier,
      isLowStock: isLowStock ?? this.isLowStock,
      stockStatus: stockStatus ?? this.stockStatus,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class ProductHistory {
  final int id;
  final int productId;
  final int quantity;
  final int previousQuantity;
  final int change;
  final DateTime timestamp;
  final ChangedBy? changedBy;

  ProductHistory({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.previousQuantity,
    required this.change,
    required this.timestamp,
    this.changedBy,
  });

  factory ProductHistory.fromJson(dynamic json) {
    if (json is! Map) {
      return ProductHistory(
        id: 0,
        productId: 0,
        quantity: 0,
        previousQuantity: 0,
        change: 0,
        timestamp: DateTime.now(),
      );
    }
    return ProductHistory(
      id: json['id'] ?? 0,
      productId: json['product'] ?? 0,
      quantity: json['quantity'] ?? 0,
      previousQuantity: json['previous_quantity'] ?? 0,
      change: json['change'] ?? 0,
      timestamp: json['timestamp'] != null ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now() : DateTime.now(),
      changedBy: json['changed_by'] != null ? ChangedBy.fromJson(json['changed_by']) : null,
    );
  }
}

class ChangedBy {
  final int id;
  final String username;

  ChangedBy({required this.id, required this.username});

  factory ChangedBy.fromJson(dynamic json) {
    if (json is! Map) {
      return ChangedBy(id: 0, username: '');
    }
    return ChangedBy(
      id: json['id'] ?? 0,
      username: json['username']?.toString() ?? '',
    );
  }
}