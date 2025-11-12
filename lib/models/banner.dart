class BannerModel {
  final int id;
  final String thumbImage;

  BannerModel({required this.id, required this.thumbImage});

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      BannerModel(id: json['id'] ?? 0, thumbImage: json['thumb_image'] ?? '');

  Map<String, dynamic> toJson() => {'id': id, 'thumb_image': thumbImage};
}
