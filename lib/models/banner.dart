// 创建一个banner模型，包含字段：id，thumb_image
class BannerModel {
  final int id;
  final String thumbImage;
  BannerModel({required this.id, required this.thumbImage});
  factory BannerModel.fromJson(Map<String, dynamic> json) => BannerModel(id: json['id'], thumbImage: json['thumb_image']);
  Map<String, dynamic> toJson() => {'id': id, 'thumb_image': thumbImage};
}
