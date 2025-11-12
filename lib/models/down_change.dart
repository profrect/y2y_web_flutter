class DownChange {
  final String id;
  final double downPrice;
  final double salesPrice;
  final String thumbImageText;

  DownChange({
    required this.id,
    required this.downPrice,
    required this.salesPrice,
    required this.thumbImageText,
  });

  factory DownChange.fromJson(Map<String, dynamic> json) {
    return DownChange(
      id: json['id'] ?? '',
      downPrice: (json['down_price'] ?? 0).toDouble(),
      salesPrice: (json['salesprice'] ?? 0).toDouble(),
      thumbImageText: json['thumb_image_text'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'down_price': downPrice,
      'salesprice': salesPrice,
      'thumb_image_text': thumbImageText,
    };
  }
}
