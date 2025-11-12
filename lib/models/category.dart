class Category {
  final int id;
  final String name;
  // ignore: non_constant_identifier_names
  final String thumb_image_text;
  final String fees;

  Category({
    required this.id,
    required this.name,
    required this.fees,
    // ignore: non_constant_identifier_names
    required this.thumb_image_text,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      fees: json['fees'],
      thumb_image_text: json['thumb_image_text'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'fees': fees,
      'thumb_image_text': thumb_image_text,
    };
  }
}
