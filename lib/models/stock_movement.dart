class StockMovement {
  final int id;
  final int product;
  final String? productName;
  final int quantity;
  final String movementType;
  final DateTime date;
  final int? performedBy;
  final String? performedByUsername;
  final String? notes;

  StockMovement({
    required this.id,
    required this.product,
    this.productName,
    required this.quantity,
    required this.movementType,
    required this.date,
    this.performedBy,
    this.performedByUsername,
    this.notes,
  });

  String get movementTypeDisplay => movementType == 'IN' ? 'Entrée' : 'Sortie';

  String get quantityDisplay => movementType == 'IN' ? '+$quantity' : '-$quantity';

  factory StockMovement.fromJson(dynamic json) {
    if (json is! Map) {
      return StockMovement(
        id: 0,
        product: 0,
        quantity: 0,
        movementType: 'IN',
        date: DateTime.now(),
      );
    }
    return StockMovement(
      id: json['id'] ?? 0,
      product: json['product'] ?? 0,
      productName: json['product_name']?.toString(),
      quantity: json['quantity'] ?? 0,
      movementType: json['movement_type']?.toString() ?? 'IN',
      date: json['date'] != null ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now() : DateTime.now(),
      performedBy: json['performed_by'],
      performedByUsername: json['performed_by_username']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product,
      'quantity': quantity,
      'movement_type': movementType,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}