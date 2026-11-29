class Product {
  final int id;
  final String name;
  final double price;
  final String category;
  final String description;                                   // ① champ

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,                                // ② constructeur
  });

  // JSON → objet Dart
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      description: json['description'] as String? ?? '',      // ③ fromJson
    );
  }

  // objet Dart → JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'category': category,
    'description': description,                               // ④ toJson
  };
}