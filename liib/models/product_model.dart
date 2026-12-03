class ProductModel {
  final String id;
  final String name;
  final String category;
  final String specs;
  final double defaultPrice;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.specs,
    required this.defaultPrice,
  });

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    return ProductModel(
      id: id,
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      specs: (map['specs'] ?? map['features'] ?? '').toString(),
      defaultPrice: (map['defaultPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'specs': specs,
      'defaultPrice': defaultPrice,
    };
  }
}
