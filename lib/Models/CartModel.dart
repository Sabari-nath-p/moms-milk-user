// ── Shared parsing helpers (cart + orders) ───────────────────────────────────

double ecomNum(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

int? ecomInt(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

String ecomCurrencySymbol(String? code) {
  switch ((code ?? '').toUpperCase()) {
    case 'INR':
      return '₹';
    case 'USD':
      return '\$';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    case '':
      return '\$';
    default:
      return '$code ';
  }
}

/// The symbol the backend sends for a price: `{symbol, code}`, a bare code such
/// as "INR", or a bare symbol. Falls back to the dollar sign when there is none.
String backendCurrencySymbol(dynamic currency) {
  if (currency is Map) {
    final symbol = '${currency['symbol'] ?? ''}'.trim();
    if (symbol.isNotEmpty) return symbol;
    return ecomCurrencySymbol('${currency['code'] ?? ''}'.trim());
  }
  final text = '${currency ?? ''}'.trim();
  if (text.isEmpty) return '\$';
  // A code like "INR" is letters only; anything else is already a symbol.
  return RegExp(r'^[A-Za-z]{3}$').hasMatch(text)
      ? ecomCurrencySymbol(text)
      : text;
}

String ecomMoney(double v, String symbol) =>
    '$symbol${v == v.roundToDouble() ? v.round() : v.toStringAsFixed(2)}';

/// First image url found on a product / variant json, primary image first.
String? ecomImageOf(dynamic node) {
  if (node is! Map) return null;
  final images = node['images'];
  if (images is List && images.isNotEmpty) {
    final list = images.whereType<Map>().toList();
    final primary = list.firstWhere(
      (e) => e['isPrimary'] == true,
      orElse: () => list.isNotEmpty ? list.first : {},
    );
    final url = primary['url']?.toString();
    if (url != null && url.isNotEmpty) return url;
  }
  return null;
}

// ── CART ITEM ────────────────────────────────────────────────────────────────

class CartItem {
  final int id;
  final int productId;
  final int? variantId;
  final String name;
  final String? variantName;
  final String? imageUrl;
  final double price;
  final int? stock;
  final int? vendorId;
  final String vendorName;
  final String currencySymbol;
  int quantity;

  CartItem({
    required this.id,
    required this.productId,
    this.variantId,
    required this.name,
    this.variantName,
    this.imageUrl,
    required this.price,
    this.stock,
    this.vendorId,
    this.vendorName = '',
    this.currencySymbol = '\$',
    required this.quantity,
  });

  double get lineTotal => price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] is Map ? json['product'] as Map : const {};
    final variant = json['variant'] is Map ? json['variant'] as Map : const {};
    final vendor = (json['vendor'] ?? product['vendor']) is Map
        ? (json['vendor'] ?? product['vendor']) as Map
        : const {};

    final price =
        variant['price'] ??
        json['unitPrice'] ??
        json['price'] ??
        product['displayPrice'] ??
        product['basePrice'];

    return CartItem(
      id: ecomInt(json['id']) ?? 0,
      productId: ecomInt(json['productId'] ?? product['id']) ?? 0,
      variantId: ecomInt(json['variantId'] ?? variant['id']),
      name: (product['name'] ?? json['productName'] ?? json['name'] ?? '')
          .toString(),
      variantName: (variant['name'] ?? json['variantName'])?.toString(),
      imageUrl:
          ecomImageOf(variant) ??
          ecomImageOf(product) ??
          json['imageUrl']?.toString(),
      price: ecomNum(price),
      stock: ecomInt(variant['stock'] ?? product['stock']),
      vendorId: ecomInt(
        json['vendorId'] ?? vendor['id'] ?? product['vendorId'],
      ),
      vendorName: (vendor['storeName'] ?? vendor['name'] ?? '').toString(),
      currencySymbol: ecomCurrencySymbol(
        (json['currency'] ?? product['currency'])?.toString(),
      ),
      quantity: ecomInt(json['quantity']) ?? 1,
    );
  }
}

// ── CART ─────────────────────────────────────────────────────────────────────

/// Items of one seller, shown together in the cart.
class CartGroup {
  final String vendorName;
  final List<CartItem> items;
  CartGroup(this.vendorName, this.items);
}

class CartModel {
  final List<CartItem> items;
  CartModel(this.items);

  int get count => items.fold(0, (sum, e) => sum + e.quantity);
  double get subtotal => items.fold(0.0, (sum, e) => sum + e.lineTotal);
  String get currencySymbol =>
      items.isNotEmpty ? items.first.currencySymbol : '\$';

  List<CartGroup> get groups {
    final map = <String, List<CartItem>>{};
    for (final i in items) {
      map.putIfAbsent(i.vendorName, () => []).add(i);
    }
    return map.entries.map((e) => CartGroup(e.key, e.value)).toList();
  }

  /// Accepts `{data: {items: []}}`, `{items: []}`, a plain list, or a list of
  /// carts that each hold their own `items`.
  factory CartModel.fromJson(dynamic json) =>
      CartModel(_collect(json).map(CartItem.fromJson).toList());

  static List<Map<String, dynamic>> _collect(dynamic node, [int depth = 0]) {
    if (depth > 4) return [];
    if (node is List) {
      final out = <Map<String, dynamic>>[];
      for (final e in node.whereType<Map>()) {
        final m = Map<String, dynamic>.from(e);
        if (m['items'] is List) {
          out.addAll(_collect(m['items'], depth + 1));
        } else if (m.containsKey('productId') || m.containsKey('product')) {
          out.add(m);
        } else {
          out.addAll(_collect(m, depth + 1));
        }
      }
      return out;
    }
    if (node is Map) {
      if (node['items'] is List) return _collect(node['items'], depth + 1);
      for (final k in ['data', 'cart', 'carts', 'vendors', 'groups']) {
        if (node[k] != null) return _collect(node[k], depth + 1);
      }
    }
    return [];
  }
}

// ── VARIANT OPTION (picker) ──────────────────────────────────────────────────

class VariantOption {
  final int id;
  final String name;
  final double price;
  final int stock;

  VariantOption({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
  });

  factory VariantOption.fromJson(Map<String, dynamic> json) => VariantOption(
    id: ecomInt(json['id']) ?? 0,
    name: (json['name'] ?? '').toString(),
    price: ecomNum(json['price']),
    stock: ecomInt(json['stock']) ?? 0,
  );
}
