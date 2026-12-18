import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/CartModel.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/CartScreen/Service/cart_controller.dart';
import 'package:mommilk_user/Screens/OrdersScreen/Service/orders_controller.dart';

const Color _kBackground = Color(0xFFF5F5F6);
const Color _kRed = Color(0xFFE53935);
const Color _kText = Color(0xFF1C1C1E);
const Color _kSubText = Color(0xFF6E6E73);
const Color _kBorder = Color(0xFFE8E8EA);
const Color _kField = Color(0xFFF1F1F3);

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CartController cart = CartController.to;
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _zipcode = TextEditingController();
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    try {
      _name.text = user.name ?? '';
      _phone.text = user.phone ?? '';
      _zipcode.text = user.zipcode ?? '';
    } catch (_) {
      // `user` not initialised — leave the fields empty.
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _zipcode, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required'.tr : null;

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    String? opt(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();

    final orderId = await cart.placeOrder({
      'shippingName': _name.text.trim(),
      'shippingPhone': _phone.text.trim(),
      'shippingAddress': _address.text.trim(),
      'shippingZipcode': _zipcode.text.trim(),
      if (opt(_notes) != null) 'notes': opt(_notes),
    });
    if (orderId == null) return;

    Fluttertoast.showToast(msg: 'Order placed successfully'.tr);
    OrdersController.to.fetchOrders(silent: true);
    Get.back(); // checkout
    Get.back(); // cart
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(
      builder: (_) {
        final c = cart.cart;
        return Scaffold(
          backgroundColor: _kBackground,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Color(0xFFFB7185)),
            title: Text(
              'Checkout'.tr,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: 'Inter',
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _card('Delivery address'.tr, [
                    _field(_name, 'Full name'.tr, validator: _required),
                    _field(
                      _phone,
                      'Phone number'.tr,
                      keyboard: TextInputType.phone,
                      validator: _required,
                    ),
                    _field(
                      _address,
                      'Address'.tr,
                      validator: _required,
                      lines: 3,
                    ),
                    _field(
                      _zipcode,
                      'Pin code'.tr,
                      keyboard: TextInputType.number,
                      validator: _required,
                      isLast: true,
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  _card('Order notes'.tr, [
                    _field(
                      _notes,
                      'Notes for the seller (optional)'.tr,
                      lines: 3,
                      isLast: true,
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  _summary(c),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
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
            child: SizedBox(
              height: 52.h,
              child: ElevatedButton(
                onPressed: cart.isPlacingOrder ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC3545),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                child: cart.isPlacingOrder
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        '${'Place order'.tr} • ${ecomMoney(c.subtotal, c.currencySymbol)}',
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _card(String title, List<Widget> children) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(16.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: _kBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: _kText,
          ),
        ),
        SizedBox(height: 14.h),
        ...children,
      ],
    ),
  );

  /// A label above the field, then the field. Required fields get a red *.
  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
    int lines = 1,
    bool isLast = false,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: color, width: width),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              children: [
                if (validator != null)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: _kRed),
                  ),
              ],
            ),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: _kText,
            ),
          ),
          SizedBox(height: 8.h),
          TextFormField(
            controller: controller,
            keyboardType: keyboard,
            validator: validator,
            minLines: lines,
            maxLines: lines,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(fontSize: 14.sp, color: _kText),
            decoration: InputDecoration(
              filled: true,
              fillColor: _kField,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              errorStyle: TextStyle(fontSize: 12.sp, height: 1.2),
              border: border(_kBorder),
              enabledBorder: border(_kBorder),
              focusedBorder: border(_kRed, 1.4),
              errorBorder: border(_kRed),
              focusedErrorBorder: border(_kRed, 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(CartModel c) => _card('Order summary'.tr, [
    for (final i in c.items)
      Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${i.name}${i.variantName != null ? ' (${i.variantName})' : ''} × ${i.quantity}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.sp, color: _kSubText),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              ecomMoney(i.lineTotal, i.currencySymbol),
              style: TextStyle(fontSize: 14.sp, color: _kText),
            ),
          ],
        ),
      ),
    Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Divider(height: 1, color: _kBorder),
    ),
    SizedBox(height: 8.h),
    Row(
      children: [
        Expanded(
          child: Text(
            'Subtotal'.tr,
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          ecomMoney(c.subtotal, c.currencySymbol),
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: _kRed,
          ),
        ),
      ],
    ),
    SizedBox(height: 8.h),
    Text(
      'Shipping is calculated when the order is placed.'.tr,
      style: TextStyle(fontSize: 12.sp, height: 1.3, color: _kSubText),
    ),
  ]);
}
