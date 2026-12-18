import 'package:mommilk_user/Utils/Money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/CartScreen/CartScreen.dart';
import 'package:mommilk_user/Screens/CartScreen/Service/cart_controller.dart';
import 'package:mommilk_user/Screens/CartScreen/Views/VariantPickerSheet.dart';
import 'package:mommilk_user/Screens/MarketScreen/SellerProfileScreen.dart';
import 'package:mommilk_user/Screens/MarketScreen/Service/market_controller.dart';
import 'package:mommilk_user/Utils/ShareLinks.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int listingId;
  final double? distanceKm;

  /// True for vendor (shop) products, which load from `/ecom/products/{id}`.
  final bool isVendor;
  ProductDetailsScreen({
    super.key,
    required this.listingId,
    this.distanceKm,
    this.isVendor = false,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final MarketController _ctrl = Get.find<MarketController>();
  final CartController _cart = CartController.to;
  final PageController _pageCtrl = PageController();
  int _imgIndex = 0;
  bool _liked = false;

  static const Color _red = Color(0xFFE8453C);
  static const Color _redLight = Color(0xFFFFF0EF);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ctrl.clearMarketplaceDetails();
      _ctrl.fetchMarketplaceDetails(
        widget.listingId,
        isVendor: widget.isVendor,
      );
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Color _conditionColor(String c) {
    switch (c) {
      case 'NEW':
      case 'LIKE_NEW':
      case 'EXCELLENT':
        return Color(0xFF16A34A);
      case 'GOOD':
        return Color(0xFFF59E0B);
      case 'FAIR':
        return Color(0xFFF97316);
      case 'POOR':
        return Color(0xFFDC2626);
      default:
        return Color(0xFF6B7280);
    }
  }

  String _conditionLabel(String c) {
    switch (c) {
      case 'LIKE_NEW':
        return 'Like New'.tr;
      case 'NEW':
        return 'New'.tr;
      case 'EXCELLENT':
        return 'Excellent'.tr;
      case 'GOOD':
        return 'Good'.tr;
      case 'FAIR':
        return 'Fair'.tr;
      case 'POOR':
        return 'Poor'.tr;
      default:
        return c.replaceAll('_', ' ');
    }
  }

  Color _categoryBadgeColor(String cat) {
    switch (cat) {
      case 'TOYS':
        return Color(0xFF7C3AED);
      case 'CRADLES':
        return Color(0xFFEC4899);
      case 'STROLLERS':
        return Color(0xFF2563EB);
      case 'CLOTHING':
        return Color(0xFFF59E0B);
      case 'FEEDING':
        return Color(0xFF10B981);
      default:
        return Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MarketController>(
      builder: (ctrl) {
        if (ctrl.isDetailsLoading) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator(color: _red)),
          );
        }
        final p = ctrl.marketplaceDetails;
        if (p == null) {
          return Scaffold(body: Center(child: Text('No product found'.tr)));
        }

        final condColor = _conditionColor(p.condition);
        final condLabel = _conditionLabel(p.condition);
        final images = p.images;

        final catLabel = p.category
            .split('_')
            .where((w) => w.isNotEmpty)
            .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
            .join(' ')
            .tr;

        final double? originPrice = p.originPrice;
        final int? discountPct = p.discountPercent;
        final String? usedDuration = p.usedDuration;
        final int totalListings = p.user.totalListingsCount;
        final String activeAgo = p.user.activeAgo;
        final String joinedLabel = p.user.joinedLabel;

        final String? brand = p.brand;
        final String? material = p.materials.isNotEmpty
            ? p.materials.join(', ')
            : null;
        final String? color = p.colors.isNotEmpty ? p.colors.join(', ') : null;
        final String? dimensions = p.dimensions;

        final String distLabel = widget.distanceKm != null
            ? (widget.distanceKm! < 10
                  ? '${widget.distanceKm!.toStringAsFixed(1)} km'
                  : '${widget.distanceKm!.round()} km')
            : '— km';
        final String place = p.placeName.isNotEmpty ? p.placeName : '—';

        return Scaffold(
          backgroundColor: Colors.white,
          bottomNavigationBar: _bottomBar(p),
          body: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heroImageCard(images, p),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(catLabel.toUpperCase(), style: _eyebrow),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: Container(
                              width: 4.w,
                              height: 4.w,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Text('0–24 MONTHS'.tr, style: _eyebrow),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        p.title,
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '${p.currencySymbol}${_fmt(p.price)}',
                            style: TextStyle(
                              color: _red,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (originPrice != null) ...[
                            SizedBox(width: 12.w),
                            Text(
                              '${p.currencySymbol}${_fmt(originPrice)}',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12.sp,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: Colors.grey.shade500,
                              ),
                            ),
                          ],
                          if (discountPct != null) ...[
                            SizedBox(width: 10.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                '$discountPct% ${'off'.tr}',
                                style: TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 14.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 8.h,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: condColor.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: condColor.withOpacity(0.25),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check,
                                  size: 13.sp,
                                  color: condColor,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  '$condLabel ${'condition'.tr}',
                                  style: TextStyle(
                                    color: condColor,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (usedDuration != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 13.sp,
                                    color: Colors.grey.shade700,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    '${'Used'.tr} $usedDuration',
                                    style: TextStyle(
                                      color: _ink,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
                _sectionGap(),

                // Seller
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
                  child: Column(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // A shop's id is not a user id, so there is no profile.
                        onTap: p.isVendor
                            ? null
                            : () => Get.to(
                                () => SellerProfileScreen(userId: p.user.id),
                              ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 17.r,
                                  backgroundColor: Color(0xFFFCE4E6),
                                  child: Text(
                                    p.user.name.isNotEmpty
                                        ? p.user.name[0].toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.sp,
                                      color: Color(0xFFDC3545),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: -1,
                                  bottom: -1,
                                  child: Container(
                                    width: 14.w,
                                    height: 14.w,
                                    decoration: BoxDecoration(
                                      color: Color(0xFF22C55E),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          p.user.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: _ink,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 6.w),
                                      Icon(
                                        Icons.verified,
                                        size: 13.sp,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '${'Active'.tr} $activeAgo · $totalListings ${'listings'.tr}',
                                    style: _muted,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '$place · $distLabel ${'away'.tr}',
                                    style: _muted,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.grey.shade400,
                              size: 18.sp,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Row(
                        children: [
                          Expanded(
                            child: _trustTile(
                              Icons.bolt_outlined,
                              'Within 1 hour'.tr,
                              'Response time'.tr,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _trustTile(
                              Icons.shield_outlined,
                              'Trusted seller'.tr,
                              'Baby Marketplace'.tr,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _sectionGap(),

                // Product details
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Product details'.tr, style: _h2),
                      SizedBox(height: 8.h),
                      ...(() {
                        final rows = <MapEntry<String, String>>[
                          MapEntry(
                            'Category'.tr,
                            catLabel.isNotEmpty ? catLabel : '—',
                          ),
                          MapEntry('Condition'.tr, condLabel),
                          if (brand != null) MapEntry('Brand'.tr, brand),
                          MapEntry('Suitable for'.tr, '0–24 months'.tr),
                          if (usedDuration != null)
                            MapEntry('Usage'.tr, usedDuration),
                          if (material != null)
                            MapEntry('Material'.tr, material),
                          if (dimensions != null)
                            MapEntry('Dimensions'.tr, dimensions),
                          if (color != null) MapEntry('Color'.tr, color),
                          if (p.boxContains.isNotEmpty)
                            MapEntry(
                              'Box Contains'.tr,
                              p.boxContains.join(', '),
                            ),
                          if (originPrice != null)
                            MapEntry(
                              'Original price'.tr,
                              '${p.currencySymbol}${_fmt(originPrice)}',
                            ),
                        ];
                        return [
                          for (int i = 0; i < rows.length; i++)
                            _detailRow(
                              rows[i].key,
                              rows[i].value,
                              last: i == rows.length - 1,
                            ),
                        ];
                      })(),
                    ],
                  ),
                ),
                _sectionGap(),

                // Description
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description'.tr, style: _h2),
                      SizedBox(height: 10.h),
                      Text(
                        p.description,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade800,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                // Safety note
                Container(
                  width: double.infinity,
                  color: Color(0xFFF5F6F8),
                  padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 48.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'Meet in a public place and check the item before paying. Never share OTPs or bank details in chat.'
                              .tr,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const Color _ink = Color(0xFF111A33);

  TextStyle get _eyebrow => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: Colors.grey.shade600,
  );
  TextStyle get _muted =>
      TextStyle(fontSize: 11.sp, color: Colors.grey.shade600, height: 1.35);
  TextStyle get _h2 =>
      TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800, color: _ink);

  String _fmt(num n) => formatMoney(n);

  Widget _sectionGap() => Container(height: 8.h, color: Color(0xFFF5F6F8));

  Widget _trustTile(IconData icon, String title, String subtitle) => Container(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    decoration: BoxDecoration(
      color: Color(0xFFF7F8FA),
      borderRadius: BorderRadius.circular(14.r),
    ),
    child: Row(
      children: [
        Icon(icon, size: 17.sp, color: Colors.grey.shade700),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _detailRow(String label, String value, {bool last = false}) =>
      Container(
        padding: EdgeInsets.symmetric(vertical: 9.h),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                ),
              ),
            ),
          ],
        ),
      );

  void _zoomImage(String url) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.broken_image,
                    color: Colors.white,
                    size: 60.sp,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40.h,
              right: 16.w,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 34.w,
                  height: 34.h,
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 18.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroImageCard(List images, dynamic p) {
    final double top = MediaQuery.of(context).padding.top;
    final double imgH = 250.h;
    return SizedBox(
      height: imgH + 4.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: imgH,
            child: images.isNotEmpty
                ? PageView.builder(
                    controller: _pageCtrl,
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _imgIndex = i),
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () => _zoomImage(images[i].url),
                      child: Image.network(
                        images[i].url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade100,
                          child: Icon(
                            Icons.image_outlined,
                            size: 48.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  )
                : Container(
                    color: Colors.grey.shade100,
                    child: Icon(
                      Icons.image_outlined,
                      size: 48.sp,
                      color: Colors.grey,
                    ),
                  ),
          ),
          // White rounded sheet overlapping the bottom of the image
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 28.h,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
            ),
          ),
          if (images.length > 1) ...[
            Positioned(
              bottom: 40.h,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (i) {
                  final active = i == _imgIndex;
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: 3.w),
                    width: active ? 22.w : 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: active ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  );
                }),
              ),
            ),
            Positioned(
              bottom: 40.h,
              right: 16.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Text(
                  '${_imgIndex + 1} / ${images.length}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          Positioned(
            top: top + 12.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: _circleBtn(Icons.chevron_left, size: 22.sp),
            ),
          ),
          Positioned(
            top: top + 12.h,
            right: 16.w,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => ShareLinks.shareProduct(
                    listingId: p.id,
                    title: p.title,
                    price: '${p.currencySymbol}${_fmt(p.price)}',
                  ),
                  child: _circleBtn(Icons.ios_share, size: 16.sp),
                ),
                SizedBox(width: 12.w),
                GestureDetector(
                  onTap: () => setState(() => _liked = !_liked),
                  child: _circleBtn(
                    _liked ? Icons.favorite : Icons.favorite_border,
                    size: 18.sp,
                    iconColor: _liked ? _red : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleBtn(
    IconData icon, {
    Color iconColor = Colors.black,
    double? size,
  }) => Container(
    width: 32.w,
    height: 32.h,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6),
      ],
    ),
    child: Icon(icon, size: size ?? 17.sp, color: iconColor),
  );

  /// Vendor listings: pick a variant when there are any, then add to the cart.
  /// The listing id is the shop product id.
  Future<void> _addToCart(dynamic p) async {
    if (_cart.isAdding) return;
    final variants = await _cart.fetchVariants(p.id);
    int? variantId;
    if (variants.isNotEmpty) {
      if (!mounted) return;
      final picked = await showVariantPickerSheet(
        context,
        variants: variants,
        currencySymbol: p.currencySymbol,
      );
      if (picked == null) return;
      variantId = picked.id;
    }
    final added = await _cart.addToCart(productId: p.id, variantId: variantId);
    // addToCart shows the "Added to cart" toast; then return to the list.
    if (added && mounted) Get.back();
  }

  Widget _actionButton(dynamic p) {
    // Vendor (shop) listings: add to cart. Everything else: chat with seller.
    if (p.isVendor == true) {
      return GetBuilder<CartController>(
        builder: (_) => Row(
          children: [
            SizedBox(
              width: 52.w,
              height: 52.w,
              child: OutlinedButton(
                onPressed: () => Get.to(() => const CartScreen()),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                child: Icon(
                  Icons.shopping_cart_outlined,
                  size: 24.sp,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: SizedBox(
                height: 52.w,
                child: ElevatedButton.icon(
                  onPressed: _cart.isAdding ? null : () => _addToCart(p),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFDC3545),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  icon: _cart.isAdding
                      ? SizedBox(
                          width: 16.w,
                          height: 16.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(Icons.add_shopping_cart, size: 22.sp),
                  label: Text(
                    'Add to cart'.tr,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 52.w,
      child: ElevatedButton.icon(
        // Starts (or resumes) a chat with the seller about this listing.
        onPressed: _ctrl.isInitiatingChat
            ? null
            : () => _ctrl.initiatePurchaseChat(
                listingId: p.id,
                sellerId: p.user.id,
                sellerName: p.user.name,
              ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFDC3545),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        icon: _ctrl.isInitiatingChat
            ? SizedBox(
                width: 16.w,
                height: 16.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(Icons.chat_bubble_outline, size: 22.sp),
        label: Text(
          'Chat with seller'.tr,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _bottomBar(dynamic p) => Container(
    padding: EdgeInsets.fromLTRB(
      16.w,
      12.h,
      16.w,
      12.h + MediaQuery.of(context).padding.bottom,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Colors.grey.shade200)),
    ),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => setState(() => _liked = !_liked),
          child: Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Icon(
              _liked ? Icons.favorite : Icons.favorite_border,
              size: 20.sp,
              color: _liked ? _red : Colors.black,
            ),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(child: _actionButton(p)),
      ],
    ),
  );

  Widget _specGrid(List<_Spec> items) {
    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += 2) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _specCell(items[i])),
              SizedBox(width: 16.w),
              Expanded(
                child: i + 1 < items.length
                    ? _specCell(items[i + 1])
                    : SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _specCell(_Spec s) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(s.icon, size: 15.sp, color: Colors.grey.shade400),
      SizedBox(width: 6.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.label,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
            ),
            SizedBox(height: 2.h),
            Text(
              s.value,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _aboutRow(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 15.sp, color: Colors.grey.shade400),
      SizedBox(width: 8.w),
      Flexible(
        child: Text(
          text,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
        ),
      ),
    ],
  );
}

class _Spec {
  final IconData icon;
  final String label;
  final String value;
  const _Spec(this.icon, this.label, this.value);
}
