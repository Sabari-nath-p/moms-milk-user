import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/CartScreen/CartScreen.dart';
import 'package:mommilk_user/Screens/CartScreen/Service/cart_controller.dart';

/// Floating "View cart" bar, shown while the cart has items. Tap opens the cart.
class ViewCartBar extends StatefulWidget {
  const ViewCartBar({super.key});

  @override
  State<ViewCartBar> createState() => _ViewCartBarState();
}

class _ViewCartBarState extends State<ViewCartBar> {
  static const Color _red = Color(0xFFDC3545);

  @override
  void initState() {
    super.initState();
    // So the bar also shows for items added in an earlier session.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => CartController.to.fetchCart(silent: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(
      // Creates the controller: the bar is built before anything else has.
      init: CartController.to,
      builder: (ctrl) {
        final items = ctrl.cart.items;
        final count = ctrl.cart.count;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: items.isEmpty
              ? const SizedBox.shrink(key: ValueKey('empty'))
              : _bar(count),
        );
      },
    );
  }

  Widget _bar(int count) {
    return Material(
      key: const ValueKey('bar'),
      color: _red,
      borderRadius: BorderRadius.circular(40.r),
      elevation: 4,
      shadowColor: _red.withOpacity(0.4),
      child: InkWell(
        borderRadius: BorderRadius.circular(40.r),
        onTap: () => Get.to(() => const CartScreen()),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8.w, 6.h, 8.w, 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30.r,
                height: 30.r,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shopping_cart_outlined,
                  size: 17.r,
                  color: _red,
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View cart'.tr,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '$count ${count == 1 ? 'item'.tr : 'items'.tr}',
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      height: 1.15,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 10.w),
              Container(
                width: 22.r,
                height: 22.r,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 18.r,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
