import 'package:mommilk_user/Utils/Money.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:get/get.dart';

class MarketplaceDetailsModel {
  final int id;
  final int userId;
  final String title;
  final String description;
  final double price;
  final String category;
  final String condition;
  final String zipcode;
  final String placeName;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  final double? originPrice;
  final DateTime? purchasedOn;
  final String? brand;
  final List<String> materials;
  final List<String> colors;
  final String? dimensions;
  final List<String> boxContains;

  final MarketplaceDetailsUser user;
  final List<MarketplaceImage> images;
  final MarketplaceCount count;
  final List<dynamic> savedBy;
  final String currencySymbol;
  final String currencyCode;

  /// Vendor (shop) listings are bought through the cart, not by chat.
  final bool isVendor;

  MarketplaceDetailsModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.condition,
    required this.zipcode,
    required this.placeName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.originPrice,
    this.purchasedOn,
    this.brand,
    this.materials = const [],
    this.colors = const [],
    this.dimensions,
    this.boxContains = const [],
    required this.user,
    required this.images,
    required this.count,
    required this.savedBy,
    this.currencySymbol = '\$',
    this.currencyCode = 'INR',
    this.isVendor = false,
  });

  /// Discount % from originPrice
  int? get discountPercent {
    final op = originPrice;
    if (op == null || op <= price) return null;
    return (((op - price) / op) * 100).round();
  }

  /// "X months" from purchasedOn — translated
  String? get usedDuration {
    if (purchasedOn == null) return null;
    final now = DateTime.now();
    final diff = now.difference(purchasedOn!);
    final months = (diff.inDays / 30).round();
    if (months == 0) return 'less than a month'.tr;
    if (months < 12) return '$months ${'month'.tr}${months == 1 ? '' : 's'.tr}';
    final years = (months / 12).round();
    return '$years ${'year'.tr}${years == 1 ? '' : 's'.tr}';
  }

  factory MarketplaceDetailsModel.fromJson(Map<String, dynamic> json) {
    return MarketplaceDetailsModel(
      id: json["id"] ?? 0,
      userId: json["userId"] ?? 0,
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      price: parseMoney(json["price"]) ?? 0.0,
      category: json["category"] ?? "",
      condition: json["condition"] ?? "",
      zipcode: json["zipcode"] ?? "",
      placeName: json["placeName"] ?? "",
      status: json["status"] ?? "",
      createdAt: DateTime.tryParse(json["createdAt"] ?? "") ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? "") ?? DateTime.now(),
      originPrice: parseMoney(json["originPrice"]),
      purchasedOn: json["purchasedOn"] != null
          ? DateTime.tryParse(json["purchasedOn"])
          : null,
      brand: json["brand"] as String?,
      materials: List<String>.from(json["materials"] ?? []),
      colors: List<String>.from(json["colors"] ?? []),
      dimensions: json["dimensions"] as String?,
      boxContains: List<String>.from(json["boxContains"] ?? []),
      user: MarketplaceDetailsUser.fromJson(json["user"] ?? {}),
      images: (json["images"] as List? ?? [])
          .map((e) => MarketplaceImage.fromJson(e))
          .toList(),
      count: MarketplaceCount.fromJson(json["_count"] ?? {}),
      savedBy: json["savedBy"] ?? [],
      currencySymbol: json["currency"]?["symbol"] ?? AppCurrency.symbol,
      currencyCode: json["currency"]?["code"] ?? 'INR',
      isVendor: (json["isFromVendor"] ?? json["isVendor"]) == true,
    );
  }

  /// Prices may arrive as 200 or 200.0 (or a numeric string).
  static int? _toInt(dynamic v) {
    if (v is num) return v.round();
    if (v is String) return num.tryParse(v)?.round();
    return null;
  }

  static String _currencyCode(dynamic c) {
    if (c is Map && c['code'] != null) return '${c['code']}';
    return c is String && c.length == 3 ? c.toUpperCase() : 'INR';
  }

  /// Builds the detail model from `GET /ecom/products/{id}` (shop products).
  factory MarketplaceDetailsModel.fromEcomProduct(Map<String, dynamic> json) {
    final vendor = json["vendor"] is Map
        ? Map<String, dynamic>.from(json["vendor"])
        : <String, dynamic>{};
    final category = json["category"] is Map ? json["category"]["name"] : null;
    final price = json["displayPrice"] ?? json["basePrice"];
    final created =
        DateTime.tryParse("${json["createdAt"] ?? ""}") ?? DateTime.now();

    final images =
        (json["images"] as List? ?? [])
            .whereType<Map>()
            .map((e) => MarketplaceImage.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) {
            if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
            return a.sortOrder.compareTo(b.sortOrder);
          });

    return MarketplaceDetailsModel(
      id: json["id"] ?? 0,
      userId: json["vendorId"] ?? 0,
      title: json["name"] ?? "",
      description: json["description"] ?? "",
      price: price is num ? price.toDouble() : double.tryParse("$price") ?? 0.0,
      category: category ?? "",
      // Shop products have no condition; they are sold new.
      condition: "NEW",
      zipcode: json["zipcode"] ?? "",
      placeName: "",
      status: json["isActive"] == false ? "INACTIVE" : "ACTIVE",
      createdAt: created,
      updatedAt: DateTime.tryParse("${json["updatedAt"] ?? ""}") ?? created,
      brand: json["brand"] as String?,
      currencySymbol: backendCurrencySymbol(
        json["currency"] ?? json["currencyCode"] ?? vendor["currency"],
      ),
      currencyCode: _currencyCode(json["currency"] ?? json["currencyCode"]),
      user: MarketplaceDetailsUser(
        id: vendor["id"] ?? json["vendorId"] ?? 0,
        name: vendor["storeName"] ?? "",
        zipcode: vendor["zipcode"] ?? "",
      ),
      images: images,
      count: MarketplaceCount(savedBy: 0),
      savedBy: const [],
      isVendor: true,
    );
  }
}

// ── USER ──────────────────────────────────────────────────────────────────────

class MarketplaceDetailsUser {
  final int id;
  final String name;
  final String zipcode;
  final DateTime? lastWsConnectedAt;
  final int totalListingsCount;
  final DateTime? createdAt;

  MarketplaceDetailsUser({
    required this.id,
    required this.name,
    required this.zipcode,
    this.lastWsConnectedAt,
    this.totalListingsCount = 0,
    this.createdAt,
  });

  /// "Active X min ago" — translated
  String get activeAgo {
    if (lastWsConnectedAt == null) return 'recently'.tr;
    final diff = DateTime.now().difference(lastWsConnectedAt!);
    if (diff.inMinutes < 60) return '${diff.inMinutes} ${'min ago'.tr}';
    if (diff.inHours < 24) return '${diff.inHours} ${'hours ago'.tr}';
    if (diff.inDays == 1) return 'yesterday'.tr;
    if (diff.inDays < 7) return '${diff.inDays} ${'days ago'.tr}';
    return '${(diff.inDays / 7).round()} ${'weeks ago'.tr}';
  }

  /// "Joined in Feb 2022" — translated
  String get joinedLabel {
    if (createdAt == null) return '${'Joined'.tr} —';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${'Joined in'.tr} ${months[createdAt!.month - 1]} ${createdAt!.year}';
  }

  factory MarketplaceDetailsUser.fromJson(Map<String, dynamic> json) {
    return MarketplaceDetailsUser(
      id: json["id"] ?? 0,
      name: json["name"] ?? "",
      zipcode: json["zipcode"] ?? "",
      lastWsConnectedAt: json["lastWsConnectedAt"] != null
          ? DateTime.tryParse(json["lastWsConnectedAt"])
          : null,
      totalListingsCount: json["totalListingsCount"] ?? 0,
      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"])
          : null,
    );
  }
}

// ── IMAGE ─────────────────────────────────────────────────────────────────────

class MarketplaceImage {
  final int id;
  final int listingId;
  final String url;
  final bool isPrimary;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  MarketplaceImage({
    required this.id,
    required this.listingId,
    required this.url,
    required this.isPrimary,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MarketplaceImage.fromJson(Map<String, dynamic> json) {
    return MarketplaceImage(
      id: json["id"] ?? 0,
      listingId: json["listingId"] ?? 0,
      url: json["url"] ?? "",
      isPrimary: json["isPrimary"] ?? false,
      sortOrder: json["sortOrder"] ?? 0,
      createdAt: DateTime.tryParse(json["createdAt"] ?? "") ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? "") ?? DateTime.now(),
    );
  }
}

// ── COUNT ─────────────────────────────────────────────────────────────────────

class MarketplaceCount {
  final int savedBy;
  MarketplaceCount({required this.savedBy});
  factory MarketplaceCount.fromJson(Map<String, dynamic> json) =>
      MarketplaceCount(savedBy: json["savedBy"] ?? 0);
}
