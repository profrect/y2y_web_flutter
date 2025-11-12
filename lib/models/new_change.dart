import 'brand.dart';

class NewChange {
  final String id;
  final String name;
  final String icon;
  final String iconText;
  final String categoryId;
  final int status;
  final bool isHot;
  final Brand brand;

  NewChange({
    required this.id,
    required this.name,
    required this.icon,
    required this.iconText,
    required this.categoryId,
    required this.status,
    required this.isHot,
    required this.brand,
  });

  factory NewChange.fromJson(Map<String, dynamic> json) {
    return NewChange(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      iconText: json['icon_text'],
      categoryId: json['category_id'],
      status: json['status'],
      isHot: json['ishot'],
      brand: Brand.fromJson(json['brand']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'icon_text': iconText,
      'category_id': categoryId,
      'status': status,
      'ishot': isHot,
      'brand': brand.toJson(),
    };
  }
}
