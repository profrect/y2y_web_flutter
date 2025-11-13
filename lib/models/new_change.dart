import 'brand.dart';

class NewChange {
  final int totalCount;
  final Brand brand;
  
  NewChange({
    required this.totalCount,
    required this.brand,
  });

  factory NewChange.fromJson(Map<String, dynamic> json) {
    return NewChange(
      totalCount: json['total_count'],
      brand: Brand.fromJson(json['brand']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_count': totalCount,
      'brand': brand.toJson(),
    };
  }
}
