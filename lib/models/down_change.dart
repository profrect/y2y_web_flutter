class DownChange {
  final String id;
  final String downPrice;
  final String salesPrice;
  final String thumbImageText;

  DownChange({
    required this.id,
    required this.downPrice,
    required this.salesPrice,
    required this.thumbImageText,
  });

  factory DownChange.fromJson(Map<String, dynamic> json) {
    return DownChange(
      id: json['id']?.toString() ?? '',
      downPrice: json['down_price']?.toString() ?? '',
      salesPrice: json['salesprice']?.toString() ?? '',
      thumbImageText: json['thumb_image_text']?.toString() ?? '',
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
