import 'package:mommilk_user/Models/CartModel.dart';

// ── ORDER ITEM ───────────────────────────────────────────────────────────────

class EcomOrderItem {
  final int id;
  final int productId;
  final int? variantId;
  final String name;
  final String? variantName;
  final String? imageUrl;
  final double unitPrice;
  final double subtotal;
  final int quantity;

  EcomOrderItem({
    required this.id,
    required this.productId,
    this.variantId,
    required this.name,
    this.variantName,
    this.imageUrl,
    required this.unitPrice,
    required this.subtotal,
    required this.quantity,
  });

  factory EcomOrderItem.fromJson(Map<String, dynamic> json) {
    final qty = ecomInt(json['quantity']) ?? 1;
    final unit = ecomNum(json['unitPriceDecimal'] ?? json['unitPrice']);
    return EcomOrderItem(
      id: ecomInt(json['id']) ?? 0,
      productId: ecomInt(json['productId']) ?? 0,
      variantId: ecomInt(json['variantId']),
      name: (json['productName'] ?? json['product']?['name'] ?? '').toString(),
      variantName: json['variantName']?.toString(),
      imageUrl: ecomImageOf(json['variant']) ?? ecomImageOf(json['product']),
      unitPrice: unit,
      subtotal: json['subtotal'] != null
          ? ecomNum(json['subtotal'])
          : ecomNum(json['lineTotalDecimal'] ?? unit * qty),
      quantity: qty,
    );
  }
}

// ── TRACKING ─────────────────────────────────────────────────────────────────

class OrderTimelineStep {
  final String stage;
  final String title;
  final bool completed;
  final DateTime? timestamp;

  OrderTimelineStep({
    required this.stage,
    required this.title,
    required this.completed,
    this.timestamp,
  });

  factory OrderTimelineStep.fromJson(Map<String, dynamic> json) =>
      OrderTimelineStep(
        stage: (json['stage'] ?? '').toString(),
        title: (json['title'] ?? json['stage'] ?? '').toString(),
        completed: json['completed'] == true,
        timestamp: DateTime.tryParse('${json['timestamp'] ?? ''}')?.toLocal(),
      );
}

class OrderTracking {
  final String status;
  final String? trackingNumber;
  final String? carrier;
  final String? trackingUrl;
  final DateTime? estimatedDelivery;
  final String? trackingNotes;
  final List<OrderTimelineStep> timeline;

  OrderTracking({
    required this.status,
    this.trackingNumber,
    this.carrier,
    this.trackingUrl,
    this.estimatedDelivery,
    this.trackingNotes,
    this.timeline = const [],
  });

  factory OrderTracking.fromJson(Map<String, dynamic> json) => OrderTracking(
    status: (json['status'] ?? '').toString(),
    trackingNumber: json['trackingNumber']?.toString(),
    carrier: json['carrier']?.toString(),
    trackingUrl: json['trackingUrl']?.toString(),
    estimatedDelivery: DateTime.tryParse(
      '${json['estimatedDelivery'] ?? ''}',
    )?.toLocal(),
    trackingNotes: json['trackingNotes']?.toString(),
    timeline: (json['timeline'] as List? ?? [])
        .whereType<Map>()
        .map((e) => OrderTimelineStep.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

// ── ORDER ────────────────────────────────────────────────────────────────────

class EcomOrder {
  final int id;
  final String status;
  final String currencySymbol;
  final double subtotal;
  final double shippingTotal;
  final double customsDuty;
  final double grandTotal;
  final String? notes;
  final String shippingName;
  final String shippingPhone;
  final String shippingAddress;
  final String? shippingAddressLine2;
  final String? shippingCity;
  final String? shippingRegionCode;
  final String? shippingCountryCode;
  final String shippingZipcode;
  final DateTime? createdAt;
  final List<EcomOrderItem> items;
  final OrderTracking? tracking;

  EcomOrder({
    required this.id,
    required this.status,
    required this.currencySymbol,
    required this.subtotal,
    required this.shippingTotal,
    required this.customsDuty,
    required this.grandTotal,
    this.notes,
    required this.shippingName,
    required this.shippingPhone,
    required this.shippingAddress,
    this.shippingAddressLine2,
    this.shippingCity,
    this.shippingRegionCode,
    this.shippingCountryCode,
    required this.shippingZipcode,
    this.createdAt,
    required this.items,
    this.tracking,
  });

  /// Only PENDING and CONFIRMED orders can be cancelled.
  bool get canCancel => status == 'PENDING' || status == 'CONFIRMED';

  int get itemCount => items.fold(0, (sum, e) => sum + e.quantity);

  /// "Name, line 2, City, Region, Country – ZIP" without empty parts.
  String get fullAddress => [
    shippingAddress,
    shippingAddressLine2,
    shippingCity,
    shippingRegionCode,
    shippingCountryCode,
    shippingZipcode,
  ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

  EcomOrder withTracking(OrderTracking? t) => EcomOrder(
    id: id,
    status: t?.status.isNotEmpty == true ? t!.status : status,
    currencySymbol: currencySymbol,
    subtotal: subtotal,
    shippingTotal: shippingTotal,
    customsDuty: customsDuty,
    grandTotal: grandTotal,
    notes: notes,
    shippingName: shippingName,
    shippingPhone: shippingPhone,
    shippingAddress: shippingAddress,
    shippingAddressLine2: shippingAddressLine2,
    shippingCity: shippingCity,
    shippingRegionCode: shippingRegionCode,
    shippingCountryCode: shippingCountryCode,
    shippingZipcode: shippingZipcode,
    createdAt: createdAt,
    items: items,
    tracking: t ?? tracking,
  );

  factory EcomOrder.fromJson(Map<String, dynamic> json) {
    final grand = ecomNum(json['grandTotalDecimal'] ?? json['totalAmount']);
    return EcomOrder(
      id: ecomInt(json['id'] ?? json['orderId']) ?? 0,
      status: (json['status'] ?? '').toString(),
      currencySymbol: ecomCurrencySymbol(json['currency']?.toString()),
      subtotal: json['subtotalDecimal'] != null
          ? ecomNum(json['subtotalDecimal'])
          : grand,
      shippingTotal: ecomNum(json['shippingTotalDecimal']),
      customsDuty: ecomNum(json['customsDutyTotalDecimal']),
      grandTotal: grand,
      notes: json['notes']?.toString(),
      shippingName: (json['shippingName'] ?? '').toString(),
      shippingPhone: (json['shippingPhone'] ?? '').toString(),
      shippingAddress: (json['shippingAddress'] ?? '').toString(),
      shippingAddressLine2: json['shippingAddressLine2']?.toString(),
      shippingCity: json['shippingCity']?.toString(),
      shippingRegionCode: json['shippingRegionCode']?.toString(),
      shippingCountryCode: json['shippingCountryCode']?.toString(),
      shippingZipcode: (json['shippingZipcode'] ?? '').toString(),
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}')?.toLocal(),
      items: (json['items'] as List? ?? [])
          .whereType<Map>()
          .map((e) => EcomOrderItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      tracking: json['tracking'] is Map
          ? OrderTracking.fromJson(Map<String, dynamic>.from(json['tracking']))
          : null,
    );
  }
}
