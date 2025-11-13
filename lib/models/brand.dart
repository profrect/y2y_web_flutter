class Brand {
  final String id;
  final String name;
  final String iconText;
  final int categoryId;

  Brand({
    required this.id,
    required this.name,
    required this.iconText,
    required this.categoryId,
  });

  /// 从 JSON 反序列化
  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as String,
      name: json['name'] as String,
      iconText: json['icon_text'] as String,
      categoryId: json['category_id'] as int,
    );
  }

  /// 序列化为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_text': iconText,
      'category_id': categoryId,
    };
  }

  @override
  String toString() {
    return 'Brand(id:$id, name:$name, iconText:$iconText, categoryId:$categoryId)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Brand && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  get totalCount => null;
}
