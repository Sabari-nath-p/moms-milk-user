import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:mommilk_user/Models/EcomOrderModel.dart';
import 'package:mommilk_user/Screens/CartScreen/Views/EcomEmptyState.dart';
import 'package:mommilk_user/Screens/OrdersScreen/OrderDetailScreen.dart';
import 'package:mommilk_user/Screens/OrdersScreen/Service/orders_controller.dart';

const Color _kBackground = Color(0xFFF5F5F6);
const Color _kRed = Color(0xFFE53935);
const Color _kText = Color(0xFF1C1C1E);
const Color _kSubText = Color(0xFF6E6E73);
const Color _kMuted = Color(0xFF9A9AA0);
const Color _kBorder = Color(0xFFE8E8EA);
const Color _kPlaceholder = Color(0xFFEDEDEF);

/// Colour of an order status, shared with the detail screen.
Color orderStatusColor(String status) {
  switch (status) {
    case 'DELIVERED':
      return const Color(0xFF16A34A);
    case 'SHIPPED':
      return const Color(0xFF2563EB);
    case 'PROCESSING':
      return const Color(0xFF7C3AED);
    case 'CONFIRMED':
      return const Color(0xFF0EA5E9);
    case 'CANCELLED':
    case 'REFUNDED':
      return const Color(0xFFDC2626);
    default:
      return const Color(0xFFF59E0B); // PENDING
  }
}

String orderStatusLabel(String status) =>
    status.isEmpty ? '' : (status[0] + status.substring(1).toLowerCase()).tr;

String orderDate(DateTime? d) =>
    d == null ? '' : DateFormat('d MMM yyyy, h:mm a').format(d);

class OrderStatusPill extends StatelessWidget {
  final String status;
  const OrderStatusPill(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = orderStatusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        orderStatusLabel(status),
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: c,
        ),
      ),
    );
  }
}

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final OrdersController controller = OrdersController.to;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
        controller.loadMore();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.fetchOrders(),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFFFB7185)),
        title: Text(
          'My Orders'.tr,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            fontFamily: 'Inter',
          ),
        ),
      ),
      body: GetBuilder<OrdersController>(
        builder: (_) => Column(
          children: [
            _chips(),
            Expanded(child: _list()),
          ],
        ),
      ),
    );
  }

  Widget _chips() => Container(
    color: Colors.white,
    height: 48.h,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      itemCount: OrdersController.statuses.length,
      separatorBuilder: (_, __) => SizedBox(width: 6.w),
      itemBuilder: (_, i) {
        final s = OrdersController.statuses[i];
        final sel = controller.statusFilter == s;
        return ChoiceChip(
          label: Text(
            s == 'ALL' ? 'All'.tr : orderStatusLabel(s),
            style: TextStyle(
              fontSize: 12.sp,
              color: sel ? Colors.white : _kSubText,
            ),
          ),
          selected: sel,
          showCheckmark: false,
          selectedColor: _kRed,
          backgroundColor: Colors.white,
          side: const BorderSide(color: _kBorder),
          onSelected: (_) => controller.setStatusFilter(s),
        );
      },
    ),
  );

  Widget _list() {
    if (controller.isLoading && controller.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: _kRed));
    }
    final orders = controller.orders;
    if (orders.isEmpty) {
      return RefreshIndicator(
        color: _kRed,
        onRefresh: controller.fetchOrders,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 0.06.sh),
            EcomEmptyState(
              icon: controller.hasError
                  ? Icons.error_outline_rounded
                  : Icons.receipt_long_outlined,
              title: controller.hasError
                  ? 'Could not load your orders'.tr
                  : 'No orders yet'.tr,
              message: controller.hasError
                  ? 'Check your connection and try again.'.tr
                  : 'Your orders will appear here once you place one.'.tr,
              actionLabel: controller.hasError ? 'Retry'.tr : null,
              onAction: controller.hasError ? controller.fetchOrders : null,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _kRed,
      onRefresh: controller.fetchOrders,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(14.w),
        itemCount: orders.length + (controller.isLoadingMore ? 1 : 0),
        itemBuilder: (_, i) => i == orders.length
            ? Padding(
                padding: EdgeInsets.all(14.w),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _kRed,
                  ),
                ),
              )
            : _OrderCard(orders[i]),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final EcomOrder order;
  const _OrderCard(this.order);

  @override
  Widget build(BuildContext context) {
    final first = order.items.isNotEmpty ? order.items.first : null;
    final more = order.items.length - 1;
    return GestureDetector(
      onTap: () => Get.to(() => OrderDetailScreen(orderId: order.id)),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: _kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${'Order'.tr} #${order.id}',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: _kText,
                    ),
                  ),
                ),
                OrderStatusPill(order.status),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              orderDate(order.createdAt),
              style: TextStyle(fontSize: 12.sp, color: _kSubText),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: SizedBox(
                    width: 52.w,
                    height: 52.w,
                    child: first?.imageUrl == null
                        ? Container(
                            color: _kPlaceholder,
                            child: Icon(
                              Icons.image_outlined,
                              size: 22.sp,
                              color: _kMuted,
                            ),
                          )
                        : Image.network(
                            first!.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: _kPlaceholder),
                          ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        first?.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: _kText,
                        ),
                      ),
                      if (more > 0)
                        Text(
                          '+ $more ${'more'.tr}',
                          style: TextStyle(fontSize: 12.sp, color: _kSubText),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 22.h, color: _kBorder),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${order.itemCount} ${'items'.tr}',
                    style: TextStyle(fontSize: 12.sp, color: _kSubText),
                  ),
                ),
                Text(
                  ecomMoney(order.grandTotal, order.currencySymbol),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: _kRed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
