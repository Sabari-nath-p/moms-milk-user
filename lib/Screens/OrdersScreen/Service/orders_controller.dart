import 'dart:developer';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:mommilk_user/Models/EcomOrderModel.dart';
import 'package:mommilk_user/Utils/ApiService.dart';

class OrdersController extends GetxController {
  static const statuses = [
    'ALL',
    'PENDING',
    'CONFIRMED',
    'PROCESSING',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED',
    'REFUNDED',
  ];

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasError = false;
  String statusFilter = 'ALL';
  int currentPage = 1;
  bool hasNextPage = false;
  List<EcomOrder> orders = [];

  EcomOrder? order;
  bool isDetailLoading = false;
  bool isCancelling = false;

  static OrdersController get to => Get.isRegistered<OrdersController>()
      ? Get.find<OrdersController>()
      : Get.put(OrdersController());

  // ── GET /ecom/orders/my?status=&page=&limit= ────────────────────────────
  Future<void> fetchOrders({int page = 1, bool silent = false}) async {
    try {
      if (page == 1) {
        if (!silent) {
          isLoading = true;
          hasError = false;
        }
      } else {
        isLoadingMore = true;
      }
      update();

      final query = <String, String>{
        if (statusFilter != 'ALL') 'status': statusFilter,
        'page': '$page',
        'limit': '20',
      };

      await ApiService.request(
        endpoint: '/ecom/orders/my?${Uri(queryParameters: query).query}',
        method: Api.GET,
        onSuccess: (response) {
          try {
            final json = response.data;
            final list = (json is Map ? json['data'] : json) as List? ?? [];
            final fetched = list
                .whereType<Map>()
                .map((e) => EcomOrder.fromJson(Map<String, dynamic>.from(e)))
                .toList();
            orders = page == 1 ? fetched : [...orders, ...fetched];

            final pg = json is Map ? json['pagination'] : null;
            currentPage = ecomInt(pg?['currentPage']) ?? page;
            final totalPages = ecomInt(pg?['totalPages']) ?? 1;
            hasNextPage =
                pg?['hasNextPage'] == true || currentPage < totalPages;
            hasError = false;
          } catch (e, st) {
            log('ORDERS PARSE ERROR: $e\n$st');
            hasError = true;
          }
        },
        onServerError: (status, message) {
          log('ORDERS SERVER ERROR $status: $message');
          hasError = true;
        },
        onError: (error) {
          log('ORDERS ERROR: $error');
          hasError = true;
        },
      );
    } finally {
      isLoading = false;
      isLoadingMore = false;
      update();
    }
  }

  void setStatusFilter(String value) {
    if (statusFilter == value) return;
    statusFilter = value;
    orders = [];
    fetchOrders();
  }

  Future<void> loadMore() async {
    if (hasNextPage && !isLoadingMore && !isLoading) {
      await fetchOrders(page: currentPage + 1);
    }
  }

  // ── GET /ecom/orders/my/{id} + /ecom/orders/my/{id}/tracking ────────────
  Future<void> fetchOrder(int id) async {
    try {
      isDetailLoading = true;
      order = null;
      update();

      await ApiService.request(
        endpoint: '/ecom/orders/my/$id',
        method: Api.GET,
        onSuccess: (response) {
          try {
            final d = response.data;
            final data = d is Map && d['data'] is Map ? d['data'] : d;
            order = EcomOrder.fromJson(Map<String, dynamic>.from(data as Map));
          } catch (e, st) {
            log('ORDER PARSE ERROR: $e\n$st');
          }
        },
        onError: (error) => log('ORDER ERROR: $error'),
      );
    } finally {
      isDetailLoading = false;
      update();
    }
    if (order != null) await _fetchTracking(id);
  }

  Future<void> _fetchTracking(int id) async {
    await ApiService.request(
      endpoint: '/ecom/orders/my/$id/tracking',
      method: Api.GET,
      onSuccess: (response) {
        try {
          final d = response.data;
          final data = d is Map && d['tracking'] is Map ? d['tracking'] : null;
          if (data != null && order != null) {
            order = order!.withTracking(
              OrderTracking.fromJson(Map<String, dynamic>.from(data)),
            );
          }
        } catch (e) {
          log('TRACKING PARSE ERROR: $e');
        }
      },
      // The detail response already carries tracking, so stay quiet.
      onServerError: (status, message) =>
          log('TRACKING SERVER ERROR $status: $message'),
      onError: (error) => log('TRACKING ERROR: $error'),
    );
    update();
  }

  // ── PATCH /ecom/orders/my/{id}/cancel  (PENDING / CONFIRMED only) ───────
  Future<bool> cancelOrder(int id) async {
    if (isCancelling) return false;
    var cancelled = false;
    try {
      isCancelling = true;
      update();
      await ApiService.request(
        endpoint: '/ecom/orders/my/$id/cancel',
        method: Api.PATCH,
        onSuccess: (response) {
          cancelled = true;
          final d = response.data;
          Fluttertoast.showToast(
            msg:
                (d is Map ? d['message'] : null)?.toString() ??
                'Order cancelled successfully'.tr,
          );
        },
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } finally {
      isCancelling = false;
      update();
    }
    if (cancelled) {
      await Future.wait([fetchOrder(id), fetchOrders(silent: true)]);
    }
    return cancelled;
  }
}
