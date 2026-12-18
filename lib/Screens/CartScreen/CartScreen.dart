import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:mommilk_user/Screens/CartScreen/CheckoutScreen.dart';
import 'package:mommilk_user/Screens/CartScreen/Service/cart_controller.dart';
import 'package:mommilk_user/Screens/CartScreen/Views/EcomEmptyState.dart';

const Color _kBackground = Color(0xFFF5F5F6);
const Color _kRed = Color(0xFFE53935);
const Color _kText = Color(0xFF1C1C1E);
const Color _kSubText = Color(0xFF6E6E73);
const Color _kMuted = Color(0xFF9A9AA0);
const Color _kBorder = Color(0xFFE8E8EA);
const Color _kPlaceholder = Color(0xFFEDEDEF);

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartController controller = CartController.to;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.fetchCart());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(
      builder: (_) {
        final items = controller.cart.items;
        return Scaffold(
          backgroundColor: _kBackground,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Color(0xFFFB7185)),
            title: Text(
              'My Cart'.tr,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: 'Inter',
              ),
            ),
          ),
          body: _body(items),
          bottomNavigationBar: items.isEmpty ? null : _checkoutBar(),
        );
      },
    );
  }

  Widget _body(List<CartItem> items) {
    if (controller.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: _kRed));
    }
    if (items.isEmpty) {
      return RefreshIndicator(
        color: _kRed,
        onRefresh: controller.fetchCart,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 0.08.sh),
            EcomEmptyState(
              icon: controller.hasError
                  ? Icons.error_outline_rounded
                  : Icons.shopping_cart_outlined,
              title: controller.hasError
                  ? 'Could not load your cart'.tr
                  : 'Your cart is empty'.tr,
              message: controller.hasError
                  ? 'Check your connection and try again.'.tr
                  : 'Browse the market and add products you like.'.tr,
              actionLabel: controller.hasError ? 'Retry'.tr : null,
              onAction: controller.hasError ? controller.fetchCart : null,
            ),
          ],
        ),
      );
    }

    final groups = controller.cart.groups;
    return RefreshIndicator(
      color: _kRed,
      onRefresh: controller.fetchCart,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(14.w),
        itemCount: groups.length,
        itemBuilder: (_, i) => _group(groups[i]),
      ),
    );
  }

  Widget _group(CartGroup g) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        children: [
          if (g.vendorName.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 4.h),
              child: Row(
                children: [
                  Icon(Icons.storefront_outlined, size: 18.sp, color: _kRed),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      g.vendorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: _kText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          for (int i = 0; i < g.items.length; i++) ...[
            if (i > 0 || g.vendorName.isNotEmpty)
              Divider(height: 1.h, color: _kBorder),
            _itemRow(g.items[i]),
          ],
        ],
      ),
    );
  }

  Widget _itemRow(CartItem item) {
    final busy = controller.busyIds.contains(item.id);
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: SizedBox(
              width: 72.w,
              height: 72.w,
              child: item.imageUrl == null
                  ? _placeholder()
                  : Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: _kText,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: busy ? null : () => controller.removeItem(item),
                      child: Padding(
                        padding: EdgeInsets.only(left: 6.w),
                        child: Icon(
                          Icons.delete_outline,
                          size: 20.sp,
                          color: _kMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.variantName != null && item.variantName!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Text(
                      item.variantName!,
                      style: TextStyle(fontSize: 12.sp, color: _kSubText),
                    ),
                  ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ecomMoney(item.lineTotal, item.currencySymbol),
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          color: _kRed,
                        ),
                      ),
                    ),
                    _stepper(item, busy),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepper(CartItem item, bool busy) {
    Widget btn(IconData icon, VoidCallback? onTap) => InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(6.w),
        child: Icon(icon, size: 16.sp, color: onTap == null ? _kMuted : _kText),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(
            Icons.remove,
            busy ? null : () => controller.setQuantity(item, item.quantity - 1),
          ),
          SizedBox(
            width: 24.w,
            child: Center(
              child: Text(
                '${item.quantity}',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          btn(
            Icons.add,
            busy ? null : () => controller.setQuantity(item, item.quantity + 1),
          ),
        ],
      ),
    );
  }

  Widget _checkoutBar() {
    final cart = controller.cart;
    return Container(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        12.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _kBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${cart.count} ${'items'.tr}',
                  style: TextStyle(fontSize: 12.sp, color: _kSubText),
                ),
                Text(
                  ecomMoney(cart.subtotal, cart.currencySymbol),
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: _kText,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 50.h,
            child: ElevatedButton(
              onPressed: () => Get.to(() => const CheckoutScreen()),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC3545),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: Text(
                'Checkout'.tr,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    color: _kPlaceholder,
    child: Icon(Icons.image_outlined, size: 24.sp, color: _kMuted),
  );
}
