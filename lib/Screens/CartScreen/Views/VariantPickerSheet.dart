import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/CartModel.dart';

const Color _kRed = Color(0xFFE53935);
const Color _kText = Color(0xFF1C1C1E);
const Color _kMuted = Color(0xFF9A9AA0);
const Color _kBorder = Color(0xFFE8E8EA);

/// Lets the user pick a size / colour before the item goes in the cart.
/// Returns the chosen variant, or null when dismissed.
Future<VariantOption?> showVariantPickerSheet(
  BuildContext context, {
  required List<VariantOption> variants,
  required String currencySymbol,
}) {
  return showModalBottomSheet<VariantOption>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 0.7.sh),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose an option'.tr,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: _kText,
                ),
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: variants.length,
                  separatorBuilder: (_, __) => SizedBox(height: 8.h),
                  itemBuilder: (_, i) {
                    final v = variants[i];
                    final out = v.stock <= 0;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: out ? null : () => Navigator.pop(ctx, v),
                      child: Opacity(
                        opacity: out ? 0.5 : 1,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: _kBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.name,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: _kText,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      out
                                          ? 'Out of stock'.tr
                                          : '${v.stock} ${'in stock'.tr}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: out ? _kRed : _kMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                ecomMoney(v.price, currencySymbol),
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: _kRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
