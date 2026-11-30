
class AdminBannerModel {
  final int id;
  final String title;
  final String imageUrl;
  final bool isActive;
  final int displayOrder;
  final DateTime? createdAt;

  AdminBannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.isActive,
    required this.displayOrder,
    this.createdAt,
  });

  factory AdminBannerModel.fromJson(Map<String, dynamic> json) {
    return AdminBannerModel(
      id: (json['id'] as num).toInt(),
      title: json['title']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      isActive: json['is_active'] == true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'is_active': isActive,
      'display_order': displayOrder,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
