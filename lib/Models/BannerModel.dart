/// Ad banner returned by `GET /banners`.
///
/// The backend response shape isn't documented in the app yet, so parsing is
/// tolerant: it accepts the common key names for each field.
class BannerModel {
  final int id;
  final String imageUrl;
  final String title;
  final String subtitle;
  final String linkUrl;
  final String ctaText;
  final int sortOrder;

  BannerModel({
    required this.id,
    required this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.linkUrl = '',
    this.ctaText = '',
    this.sortOrder = 0,
  });

  static String _firstString(Map<String, dynamic> j, List<String> keys) {
    for (final k in keys) {
      final v = j[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return '';
  }

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      imageUrl: _firstString(json, [
        'imageUrl',
        'image',
        'mediaUrl',
        'bannerUrl',
        'url',
      ]),
      title: _firstString(json, ['title', 'heading', 'name']),
      subtitle: _firstString(json, ['subtitle', 'description', 'text']),
      linkUrl: _firstString(json, [
        'linkUrl',
        'link',
        'targetUrl',
        'redirectUrl',
        'ctaUrl',
      ]),
      ctaText: _firstString(json, ['ctaText', 'buttonText', 'cta']),
      sortOrder: json['sortOrder'] is int ? json['sortOrder'] : 0,
    );
  }
}
