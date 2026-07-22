class Product {
  final String id;
  final String name;
  final String sku;
  final double price;
  final double cost;
  int quantity;
  final int lowStockThreshold;
  final String imageUrl;
  final String categoryId;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.price,
    required this.cost,
    required this.quantity,
    required this.lowStockThreshold,
    required this.imageUrl,
    required this.categoryId,
  });

  bool get isLowStock => quantity <= lowStockThreshold;
  double get profitMargin => price - cost;

  Product copyWith({
    String? id,
    String? name,
    String? sku,
    double? price,
    double? cost,
    int? quantity,
    int? lowStockThreshold,
    String? imageUrl,
    String? categoryId,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      quantity: quantity ?? this.quantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'price': price,
      'cost': cost,
      'quantity': quantity,
      'lowStockThreshold': lowStockThreshold,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      sku: map['sku'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      quantity: map['quantity'] ?? 0,
      lowStockThreshold: map['lowStockThreshold'] ?? 0,
      imageUrl: map['imageUrl'] ?? '',
      categoryId: map['categoryId'] ?? '',
    );
  }
}
