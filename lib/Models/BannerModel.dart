/// Ad banner returned by `GET /banners`.
class BannerModel {
  final int id;
  final String imageUrl;
  final String title;
  final String subtitle;

  /// e.g. MARKETPLACE_LISTING, SCREEN, EXTERNAL_URL
  final String targetType;
  final String actionUrl;
  final int? targetId;
  final int sortOrder;

  BannerModel({
    required this.id,
    required this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.targetType = '',
    this.actionUrl = '',
    this.targetId,
    this.sortOrder = 0,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    final mobile = (json['mobileImageUrl'] ?? '').toString();
    return BannerModel(
      id: json['id'] ?? 0,
      imageUrl: mobile.isNotEmpty
          ? mobile
          : (json['imageUrl'] ?? '').toString(),
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      targetType: json['targetType'] ?? '',
      actionUrl: json['actionUrl'] ?? '',
      targetId: json['targetId'] as int?,
      sortOrder: json['sortOrder'] ?? 0,
    );
  }
}
