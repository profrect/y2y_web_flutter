class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final String imageUrl;
  final List<String> imageUrls;
  final String category;
  final int stock;
  final double rating;
  final int sales;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.imageUrl,
    required this.imageUrls,
    required this.category,
    required this.stock,
    required this.rating,
    required this.sales,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: double.tryParse(json['salesprice']?.toString() ?? '0') ?? 0,
      originalPrice: double.tryParse(json['line_price']?.toString() ?? '0') ?? 0,
      imageUrl: json['thumb_image'] ?? json['thumb_image_text'] ?? '',
      imageUrls: [json['thumb_image'] ?? json['thumb_image_text'] ?? ''],
      category: '',
      stock: 999,
      rating: (json['quality'] as num?)?.toDouble() ?? 5.0,
      sales: json['want_num'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'category': category,
      'stock': stock,
      'rating': rating,
      'sales': sales,
    };
  }
}
