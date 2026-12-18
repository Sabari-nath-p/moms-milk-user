import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:mommilk_user/Models/EcomOrderModel.dart';
import 'package:mommilk_user/Screens/OrdersScreen/OrdersScreen.dart';
import 'package:mommilk_user/Screens/OrdersScreen/Service/orders_controller.dart';
import 'package:url_launcher/url_launcher.dart';

const Color _kBackground = Color(0xFFF5F5F6);
const Color _kRed = Color(0xFFE53935);
const Color _kText = Color(0xFF1C1C1E);
const Color _kSubText = Color(0xFF6E6E73);
const Color _kMuted = Color(0xFF9A9AA0);
const Color _kBorder = Color(0xFFE8E8EA);
const Color _kPlaceholder = Color(0xFFEDEDEF);

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrdersController controller = OrdersController.to;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.fetchOrder(widget.orderId),
    );
  }

  Future<void> _confirmCancel() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cancel order?'.tr),
        content: Text(
          'This order will be cancelled. This cannot be undone.'.tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Keep order'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Cancel order'.tr,
              style: const TextStyle(color: _kRed),
            ),
          ),
        ],
      ),
    );
    if (yes == true) await controller.cancelOrder(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      builder: (_) {
        final o = controller.order;
        return Scaffold(
          backgroundColor: _kBackground,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Color(0xFFFB7185)),
            title: Text(
              '${'Order'.tr} #${widget.orderId}',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: 'Inter',
              ),
            ),
          ),
          body: controller.isDetailLoading
              ? const Center(child: CircularProgressIndicator(color: _kRed))
              : o == null
              ? Center(child: Text('Order not found'.tr))
              : RefreshIndicator(
                  color: _kRed,
                  onRefresh: () => controller.fetchOrder(widget.orderId),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(14.w),
                    children: [
                      _header(o),
                      SizedBox(height: 12.h),
                      _tracking(o),
                      SizedBox(height: 12.h),
                      _items(o),
                      SizedBox(height: 12.h),
                      _address(o),
                      SizedBox(height: 12.h),
                      _totals(o),
                      if (o.canCancel) ...[
                        SizedBox(height: 16.h),
                        SizedBox(
                          height: 50.h,
                          child: OutlinedButton(
                            onPressed: controller.isCancelling
                                ? null
                                : _confirmCancel,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _kRed,
                              side: const BorderSide(color: _kRed),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            child: controller.isCancelling
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _kRed,
                                    ),
                                  )
                                : Text(
                                    'Cancel order'.tr,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _card(String? title, List<Widget> children) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: _kBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: _kText,
            ),
          ),
          SizedBox(height: 10.h),
        ],
        ...children,
      ],
    ),
  );

  Widget _header(EcomOrder o) => _card(null, [
    Row(
      children: [
        Expanded(
          child: Text(
            orderDate(o.createdAt),
            style: TextStyle(fontSize: 13.sp, color: _kSubText),
          ),
        ),
        OrderStatusPill(o.status),
      ],
    ),
  ]);

  // ── Tracking timeline ────────────────────────────────────────────────────
  Widget _tracking(EcomOrder o) {
    final t = o.tracking;
    if (t == null) return const SizedBox.shrink();
    final cancelled = o.status == 'CANCELLED' || o.status == 'REFUNDED';

    return _card('Order tracking'.tr, [
      if (t.timeline.isEmpty)
        Text(
          orderStatusLabel(o.status),
          style: TextStyle(fontSize: 13.sp, color: _kSubText),
        ),
      for (int i = 0; i < t.timeline.length; i++)
        _step(t.timeline[i], last: i == t.timeline.length - 1, dim: cancelled),
      if (t.trackingNumber != null || t.carrier != null) ...[
        Divider(height: 20.h, color: _kBorder),
        if (t.carrier != null) _kv('Carrier'.tr, t.carrier!),
        if (t.trackingNumber != null) _kv('Tracking no.'.tr, t.trackingNumber!),
        if (t.estimatedDelivery != null)
          _kv('Estimated delivery'.tr, orderDate(t.estimatedDelivery)),
        if (t.trackingUrl != null && t.trackingUrl!.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => launchUrl(Uri.parse(t.trackingUrl!)),
              child: Text('Track shipment'.tr),
            ),
          ),
      ],
    ]);
  }

  Widget _step(OrderTimelineStep s, {required bool last, required bool dim}) {
    final done = s.completed && !dim;
    final color = done ? const Color(0xFF16A34A) : _kBorder;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22.w,
            child: Column(
              children: [
                Container(
                  width: 14.w,
                  height: 14.w,
                  decoration: BoxDecoration(
                    color: done ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: done
                      ? Icon(Icons.check, size: 9.sp, color: Colors.white)
                      : null,
                ),
                if (!last) Expanded(child: Container(width: 2, color: color)),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: done ? _kText : _kMuted,
                    ),
                  ),
                  if (s.timestamp != null)
                    Text(
                      orderDate(s.timestamp),
                      style: TextStyle(fontSize: 11.sp, color: _kSubText),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _items(EcomOrder o) => _card('${'Items'.tr} (${o.itemCount})', [
    for (int i = 0; i < o.items.length; i++) ...[
      if (i > 0) Divider(height: 20.h, color: _kBorder),
      _itemRow(o.items[i], o.currencySymbol),
    ],
  ]);

  Widget _itemRow(EcomOrderItem item, String symbol) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: SizedBox(
          width: 56.w,
          height: 56.w,
          child: item.imageUrl == null
              ? Container(
                  color: _kPlaceholder,
                  child: Icon(
                    Icons.image_outlined,
                    size: 22.sp,
                    color: _kMuted,
                  ),
                )
              : Image.network(
                  item.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: _kPlaceholder),
                ),
        ),
      ),
      SizedBox(width: 12.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: _kText,
              ),
            ),
            if (item.variantName != null && item.variantName!.isNotEmpty)
              Text(
                item.variantName!,
                style: TextStyle(fontSize: 12.sp, color: _kSubText),
              ),
            SizedBox(height: 4.h),
            Text(
              '${ecomMoney(item.unitPrice, symbol)} × ${item.quantity}',
              style: TextStyle(fontSize: 12.sp, color: _kSubText),
            ),
          ],
        ),
      ),
      Text(
        ecomMoney(item.subtotal, symbol),
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w700,
          color: _kText,
        ),
      ),
    ],
  );

  Widget _address(EcomOrder o) => _card('Delivery address'.tr, [
    Text(
      o.shippingName,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: _kText,
      ),
    ),
    if (o.shippingPhone.isNotEmpty)
      Padding(
        padding: EdgeInsets.only(top: 2.h),
        child: Text(
          o.shippingPhone,
          style: TextStyle(fontSize: 13.sp, color: _kSubText),
        ),
      ),
    SizedBox(height: 4.h),
    Text(
      o.fullAddress,
      style: TextStyle(fontSize: 13.sp, color: _kSubText, height: 1.35),
    ),
    if (o.notes != null && o.notes!.trim().isNotEmpty) ...[
      Divider(height: 20.h, color: _kBorder),
      Text(
        o.notes!,
        style: TextStyle(
          fontSize: 12.sp,
          color: _kSubText,
          fontStyle: FontStyle.italic,
        ),
      ),
    ],
  ]);

  Widget _totals(EcomOrder o) => _card('Payment summary'.tr, [
    _kv('Subtotal'.tr, ecomMoney(o.subtotal, o.currencySymbol)),
    _kv('Shipping'.tr, ecomMoney(o.shippingTotal, o.currencySymbol)),
    if (o.customsDuty > 0)
      _kv('Customs duty'.tr, ecomMoney(o.customsDuty, o.currencySymbol)),
    Divider(height: 18.h, color: _kBorder),
    Row(
      children: [
        Expanded(
          child: Text(
            'Total'.tr,
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          ecomMoney(o.grandTotal, o.currencySymbol),
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: _kRed,
          ),
        ),
      ],
    ),
  ]);

  Widget _kv(String k, String v) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          k,
          style: TextStyle(fontSize: 13.sp, color: _kSubText),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            v,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: _kText,
            ),
          ),
        ),
      ],
    ),
  );
}
