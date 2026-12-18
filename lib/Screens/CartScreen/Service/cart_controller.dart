import 'dart:developer';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:mommilk_user/Utils/ApiService.dart';

class CartController extends GetxController {
  bool isLoading = false;
  bool isAdding = false;
  bool isPlacingOrder = false;
  bool hasError = false;

  CartModel cart = CartModel([]);

  /// Cart item ids that have a request in progress.
  final Set<int> busyIds = {};

  /// One shared instance for the product screen, cart and profile.
  static CartController get to => Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController());

  // ── GET /ecom/cart ───────────────────────────────────────────────────────
  Future<void> fetchCart({bool silent = false}) async {
    try {
      if (!silent) {
        isLoading = true;
        hasError = false;
        update();
      }
      await ApiService.request(
        endpoint: '/ecom/cart',
        method: Api.GET,
        onSuccess: (response) {
          try {
            cart = CartModel.fromJson(response.data);
            hasError = false;
          } catch (e, st) {
            log('CART PARSE ERROR: $e\n$st');
            hasError = true;
          }
        },
        onServerError: (status, message) {
          log('CART SERVER ERROR $status: $message');
          hasError = true;
          if (!silent) Fluttertoast.showToast(msg: message);
        },
        onError: (error) {
          log('CART ERROR: $error');
          hasError = true;
        },
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  // ── GET /ecom/products/{id} → variants for the picker ───────────────────
  Future<List<VariantOption>> fetchVariants(int productId) async {
    var variants = <VariantOption>[];
    try {
      await ApiService.request(
        endpoint: '/ecom/products/$productId',
        method: Api.GET,
        requiresAuth: false,
        onSuccess: (response) {
          final d = response.data;
          final data = d is Map && d['data'] is Map ? d['data'] : d;
          final list = data is Map ? data['variants'] : null;
          variants = (list is List ? list : [])
              .whereType<Map>()
              .where((e) => e['isActive'] != false)
              .map((e) => VariantOption.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        },
        // Not a catalogue product: add it without a variant instead.
        onServerError: (status, message) =>
            log('VARIANTS SERVER ERROR $status: $message'),
        onError: (error) => log('VARIANTS ERROR: $error'),
      );
    } catch (e) {
      log('VARIANTS EXCEPTION: $e');
    }
    return variants;
  }

  // ── POST /ecom/cart/items ────────────────────────────────────────────────
  Future<bool> addToCart({
    required int productId,
    int? variantId,
    int quantity = 1,
  }) async {
    if (isAdding) return false;
    var added = false;
    try {
      isAdding = true;
      update();
      await ApiService.request(
        endpoint: '/ecom/cart/items',
        method: Api.POST,
        body: {
          'productId': productId,
          if (variantId != null) 'variantId': variantId,
          'quantity': quantity,
        },
        onSuccess: (_) {
          added = true;
          Fluttertoast.showToast(msg: 'Added to cart'.tr);
        },
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } finally {
      isAdding = false;
      update();
    }
    if (added) await fetchCart(silent: true);
    return added;
  }

  // ── PATCH /ecom/cart/items/{itemId}  (quantity 0 removes) ───────────────
  Future<void> setQuantity(CartItem item, int quantity) async {
    if (quantity <= 0) return removeItem(item);
    if (busyIds.contains(item.id) || quantity == item.quantity) return;
    if (item.stock != null && quantity > item.stock!) {
      Fluttertoast.showToast(
        msg: '${'Only'.tr} ${item.stock} ${'available in stock'.tr}',
      );
      return;
    }

    final before = item.quantity;
    busyIds.add(item.id);
    item.quantity = quantity;
    update();

    var saved = false;
    try {
      await ApiService.request(
        endpoint: '/ecom/cart/items/${item.id}',
        method: Api.PATCH,
        body: {'quantity': quantity},
        onSuccess: (_) => saved = true,
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } finally {
      if (!saved) item.quantity = before;
      busyIds.remove(item.id);
      update();
    }
  }

  // ── DELETE /ecom/cart/items/{itemId} ─────────────────────────────────────
  Future<void> removeItem(CartItem item) async {
    if (busyIds.contains(item.id)) return;
    busyIds.add(item.id);
    update();

    var removed = false;
    try {
      await ApiService.request(
        endpoint: '/ecom/cart/items/${item.id}',
        method: Api.DELETE,
        onSuccess: (_) => removed = true,
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } finally {
      if (removed) cart.items.removeWhere((e) => e.id == item.id);
      busyIds.remove(item.id);
      update();
    }
  }

  // ── POST /ecom/orders ────────────────────────────────────────────────────
  /// Places an order from the cart. Returns the new order id (0 when the
  /// response carries none), or null when the order was not placed.
  Future<int?> placeOrder(Map<String, dynamic> body) async {
    if (isPlacingOrder) return null;
    int? orderId;
    try {
      isPlacingOrder = true;
      update();
      await ApiService.request(
        endpoint: '/ecom/orders',
        method: Api.POST,
        body: body,
        onSuccess: (response) {
          orderId = _orderIdOf(response.data) ?? 0;
          cart = CartModel([]);
        },
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } finally {
      isPlacingOrder = false;
      update();
    }
    return orderId;
  }

  /// Order id from `{id}`, `{data: {id}}`, `{order: {id}}` or a list of orders.
  static int? _orderIdOf(dynamic r) {
    if (r is List && r.isNotEmpty) return _orderIdOf(r.first);
    if (r is Map) {
      final id = ecomInt(r['id'] ?? r['orderId']);
      if (id != null) return id;
      for (final k in ['data', 'order', 'orders']) {
        if (r[k] != null) {
          final nested = _orderIdOf(r[k]);
          if (nested != null) return nested;
        }
      }
    }
    return null;
  }
}
