class Category {
  final String id;
  final String name;
  final String description;
  final int productCount;
  final double valuation;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.productCount,
    required this.valuation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'productCount': productCount,
      'valuation': valuation,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      productCount: map['productCount'] ?? 0,
      valuation: (map['valuation'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
