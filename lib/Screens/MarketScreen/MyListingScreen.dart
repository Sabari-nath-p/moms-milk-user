import 'package:mommilk_user/Utils/Money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/MarketScreen/EditListingScreen.dart';
import 'package:mommilk_user/Screens/MarketScreen/ListingTypeSheet.dart';
import 'package:mommilk_user/Screens/MarketScreen/Service/my_listing_controller.dart';
import 'package:mommilk_user/Screens/MarketScreen/market_animations.dart';
import 'package:mommilk_user/Screens/MarketScreen/market_card_parts.dart';

const Color _kBackground = Color(0xFFFEF7F5);
const Color _kRed = Color(0xFFE8453C);
const Color _kText = Color(0xFF1C1C1E);
const Color _kInk = Color(0xFF111111);
const Color _kSubText = Color(0xFF6E6E73);
const Color _kMuted = Color(0xFF9A9AA0);
const Color _kBorder = Color(0xFFE8E8EA);
const Color _kPlaceholder = Color(0xFFEDEDEF);

class MyListingsScreen extends StatelessWidget {
  MyListingsScreen({super.key});

  final MyListingsController controller = Get.put(MyListingsController());
  final Set<int> _shownIds = {}; // cards that already played their entrance

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _kBackground,
        floatingActionButton: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: FloatingActionButton(
            onPressed: () =>
                showListingTypeSheet(context, onListed: controller.refreshAll),
            backgroundColor: _kRed,
            shape: const CircleBorder(),
            child: Icon(Icons.add, color: Colors.white, size: 26.sp),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: GetBuilder<MyListingsController>(
            builder: (_) => Column(
              children: [
                _header(context),
                Expanded(child: _content(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HEADER (back + title, search) ────────────────────────────────────────
  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 8.h, 16.w, 0),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: _kText),
                onPressed: () => Get.back(),
              ),
              Text(
                'My Listings'.tr,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 8.h, 0, 12.h),
            child: _SearchField(
              initialText: controller.searchQuery,
              onChanged: controller.setSearchQuery,
            ),
          ),
        ],
      ),
    );
  }

  // ── SCROLLING CONTENT (count, chips, grid) ───────────────────────────────
  Widget _content(BuildContext context) {
    final items = controller.filteredListings;
    final bool loading = controller.isLoading && controller.listings.isEmpty;

    Widget? emptyState;
    if (loading) {
      emptyState = null;
    } else if (controller.hasError && controller.listings.isEmpty) {
      emptyState = _message(
        icon: Icons.cloud_off_outlined,
        text: 'Something went wrong. Please try again.'.tr,
        action: TextButton(
          onPressed: controller.refreshAll,
          child: Text('Retry'.tr, style: const TextStyle(color: _kRed)),
        ),
      );
    } else if (items.isEmpty) {
      emptyState = _message(
        icon: Icons.inventory_2_outlined,
        text: 'No listings found'.tr,
      );
    }

    return RefreshIndicator(
      color: _kRed,
      onRefresh: controller.refreshAll,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _countHeader(items.length)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: _chipsSection(),
            ),
          ),
          if (loading)
            const SliverToBoxAdapter(child: SkeletonGrid())
          else if (emptyState != null)
            SliverFillRemaining(hasScrollBody: false, child: emptyState)
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                12.w,
                0,
                12.w,
                96.h + MediaQuery.of(context).padding.bottom,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 18.h,
                  mainAxisExtent: 205.h,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = items[index];
                  final int id = item['id'];
                  return FadeSlideIn(
                    key: ValueKey(id),
                    animate: _shownIds.add(id),
                    delay: Duration(milliseconds: (index % 4) * 80),
                    child: PressableScale(child: _card(context, item)),
                  );
                }, childCount: items.length),
              ),
            ),
        ],
      ),
    );
  }

  /// "N listings" with a line under it; the chips sit below the line.
  Widget _countHeader(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 10.h),
          child: Text(
            '$count ${'listings'.tr}',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        ),
        Divider(
          height: 1,
          indent: 16.w,
          endIndent: 16.w,
          color: const Color(0xFFEDE0E0),
        ),
      ],
    );
  }

  Widget _message({
    required IconData icon,
    required String text,
    Widget? action,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 80.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 44.sp, color: _kMuted),
          SizedBox(height: 10.h),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: _kSubText),
          ),
          if (action != null) action,
        ],
      ),
    );
  }

  // ── CATEGORY CHIPS (built from the categories in the user's listings) ────
  Widget _chipsSection() {
    final categories = controller.categories;
    if (categories.isEmpty) return SizedBox(height: 4.h);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: SizedBox(
        height: 36.h,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          children: [
            _categoryChip('ALL', 'All'.tr, Icons.apps_rounded),
            for (final c in categories)
              _categoryChip(c, _categoryLabel(c), _categoryIcon(c)),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(String value, String label, IconData icon) {
    final selected = controller.activeCategory == value;

    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: GestureDetector(
        onTap: () {
          if (selected) return;
          HapticFeedback.selectionClick();
          controller.setCategoryFilter(value);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: _kRed.withValues(alpha: selected ? 0.30 : 0),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
            color: selected ? _kRed : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? _kRed : const Color(0xFFF0E4E4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15.sp, color: selected ? Colors.white : _kRed),
              SizedBox(width: 5.w),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── PRODUCT CARD (same design as the Marketplace screen) ─────────────────
  /// These are the user's own listings, so they use the currency of the
  /// country chosen in the profile. (/marketplace/my-listings returns "$".)
  String _symbolOf(dynamic item) {
    if (AppCurrency.symbol.isNotEmpty) return AppCurrency.symbol;
    final c = item['currency'];
    return (c is Map ? c['symbol'] : null)?.toString() ?? '';
  }

  String _agoLong(dynamic createdAt) {
    final date = DateTime.tryParse(createdAt?.toString() ?? '');
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays < 1) return 'today'.tr;
    if (diff.inDays == 1) return 'yesterday'.tr;
    if (diff.inDays < 7) return '${diff.inDays} ${'days ago'.tr}';
    return '${(diff.inDays / 7).round()} ${'weeks ago'.tr}';
  }

  Widget _card(BuildContext context, dynamic item) {
    final int id = item['id'];
    final bool isBusy = controller.busyIds.contains(id);
    final bool isSold = item['status'] == 'SOLD';
    final bool isFree = item['isDonation'] == true;

    final double price = parseMoney(item['price']) ?? 0;
    final double? origin = (isSold || isFree)
        ? null
        : parseMoney(item['originPrice']);
    final bool showOrigin = origin != null && origin > price;
    final int? discount = showOrigin
        ? (((origin - price) / origin) * 100).round()
        : null;
    final String symbol = _symbolOf(item);

    final place = _place(item);
    final ago = _agoLong(item['createdAt']);
    final meta = [place, ago].where((e) => e.isNotEmpty).join(', ');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openSheet(context, item),
      child: IgnorePointer(
        ignoring: isBusy,
        child: Opacity(
          opacity: isBusy ? 0.55 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image takes whatever height the text leaves, so the card
              // can't overflow on any screen size.
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _image(item, grayscale: isSold),
                      Positioned(
                        left: 0,
                        bottom: 0,
                        child: PriceTab(
                          price: isSold
                              ? 'Sold'.tr
                              : isFree
                              ? 'Free'.tr
                              : '$symbol${formatMoney(price)}',
                          muted: isSold,
                          background: _kBackground,
                        ),
                      ),
                      if (isBusy)
                        const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: _kRed,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 7.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item['title'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: isSold
                            ? const Color(0xFF6F6366)
                            : const Color(0xFF231B1D),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _openEdit(id);
                    },
                    child: Padding(
                      padding: EdgeInsets.only(left: 6.w),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 18.sp,
                        color: const Color(0xFF7A6D70),
                      ),
                    ),
                  ),
                ],
              ),
              if (showOrigin) ...[
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: 7.w),
                      child: Text(
                        '$symbol${formatMoney(origin)}',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: const Color(0xFF7A6D70),
                          decoration: TextDecoration.lineThrough,
                          decorationColor: const Color(0xFF7A6D70),
                        ),
                      ),
                    ),
                    Text(
                      '$discount% ${'off'.tr}',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: const Color(0xFF17814A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 3.h),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: const Color(0xFF6F6366),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _image(dynamic item, {bool grayscale = false}) {
    final List images = item['images'] as List? ?? [];
    final primary = images.firstWhere(
      (img) => img['isPrimary'] == true,
      orElse: () => images.isEmpty ? null : images.first,
    );
    final String url = primary?['url']?.toString() ?? '';

    final placeholder = Container(
      color: _kPlaceholder,
      alignment: Alignment.center,
      child: Icon(
        _categoryIcon(item['category']?.toString() ?? ''),
        color: const Color(0xFFC4C4C9),
        size: 38,
      ),
    );

    if (url.isEmpty) return placeholder;

    final image = Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (_, __, ___) => placeholder,
    );

    if (!grayscale) return image;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0, 0, 0, 1, 0,
      ]),
      child: image,
    );
  }

  Widget _priceRow(dynamic item) {
    final isFree = item['isDonation'] == true;
    final num price = item['price'] is num ? item['price'] : 0;
    final origin = item['originPrice'];
    final showOrigin = !isFree && origin is num && origin > price;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          isFree ? 'Free'.tr : '${_symbolOf(item)}${formatMoney(price)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: _kInk,
          ),
        ),
        if (showOrigin) ...[
          const SizedBox(width: 6),
          Text(
            '${_symbolOf(item)}${formatMoney(origin)}',
            style: const TextStyle(
              fontSize: 11,
              color: _kMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }

  // ── QUICK ACTIONS SHEET ──────────────────────────────────────────────────
  void _openSheet(BuildContext context, dynamic item) {
    final int id = item['id'];
    final bool isActive = item['status'] == 'ACTIVE';
    final place = _place(item);
    final age = _timeAgo(item['createdAt']);

    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 84,
                      height: 84,
                      child: _image(item, grayscale: item['status'] == 'SOLD'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _priceRow(item),
                        const SizedBox(height: 2),
                        Text(
                          item['title'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _kText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item['description'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: _kSubText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          [place, age].where((e) => e.isNotEmpty).join(' · '),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: _kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _openEdit(id);
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text('Edit'.tr),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _kText,
                        side: const BorderSide(color: _kBorder),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _confirmStatusChange(id, isActive ? 'SOLD' : 'ACTIVE');
                      },
                      icon: Icon(
                        isActive ? Icons.check : Icons.refresh,
                        size: 18,
                      ),
                      label: Text((isActive ? 'Mark sold' : 'Mark active').tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(id);
                },
                icon: const Icon(Icons.delete_outline, size: 18, color: _kRed),
                label: Text('Delete'.tr, style: const TextStyle(color: _kRed)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── ACTIONS ──────────────────────────────────────────────────────────────
  Future<void> _openEdit(int id) async {
    await controller.prepareEdit(id);
    Get.to(() => EditListingScreen(listingId: id));
  }

  void _confirmStatusChange(int id, String status) {
    final bool isSold = status == 'SOLD';
    _confirmDialog(
      title: isSold ? 'Mark sold' : 'Mark active',
      message: isSold
          ? 'Are you sure you want to mark this listing as sold?'
          : 'Are you sure you want to make this listing active again?',
      confirmLabel: 'Confirm',
      onConfirm: () => controller.updateListingStatus(id, status),
    );
  }

  void _confirmDelete(int id) {
    _confirmDialog(
      title: 'Delete Listing',
      message: 'Are you sure you want to delete this listing?',
      confirmLabel: 'Delete',
      onConfirm: () => controller.deleteListing(id),
    );
  }

  /// Confirmation shown as a bottom sheet (Mark sold / Mark active / Delete).
  void _confirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) {
    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                title.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _kText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message.tr,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: _kSubText,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _kText,
                        side: const BorderSide(color: _kBorder),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text('Cancel'.tr),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        confirmLabel.tr,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────────────────
  String _place(dynamic item) {
    final place = item['placeName']?.toString().trim() ?? '';
    return place.isNotEmpty
        ? place
        : (item['zipcode']?.toString().trim() ?? '');
  }

  /// "CAR_SEATS" -> "Car Seats" (unless the app has a translation for it).
  String _categoryLabel(String category) {
    final translated = category.tr;
    if (translated != category) return translated;
    return category
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0]}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'CRADLES':
        return Icons.bed_outlined;
      case 'TOYS':
        return Icons.toys_outlined;
      case 'CLOTHING':
        return Icons.checkroom_outlined;
      case 'STROLLERS':
        return Icons.stroller_outlined;
      case 'CAR_SEATS':
        return Icons.directions_car_outlined;
      case 'FEEDING':
        return Icons.restaurant_outlined;
      case 'BATH':
        return Icons.bathtub_outlined;
      case 'SAFETY':
        return Icons.shield_outlined;
      case 'BOOKS':
        return Icons.menu_book_outlined;
      case 'EDUCATIONAL':
        return Icons.school_outlined;
      case 'MILK':
      case 'BREAST_MILK':
      case 'FORMULA':
        return Icons.water_drop_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  /// Short listing age, e.g. "2d ago".
  String _timeAgo(dynamic createdAt) {
    final date = DateTime.tryParse(createdAt?.toString() ?? '');
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'just now'.tr;
    if (diff.inHours < 1) return '${diff.inMinutes}${'m ago'.tr}';
    if (diff.inDays < 1) return '${diff.inHours}${'h ago'.tr}';
    if (diff.inDays < 7) return '${diff.inDays}${'d ago'.tr}';
    return '${diff.inDays ~/ 7}${'w ago'.tr}';
  }
}

// ── SMALL WIDGETS ────────────────────────────────────────────────────────────

/// Search box with a clear button; keeps its own text controller.
class _SearchField extends StatefulWidget {
  final String initialText;
  final ValueChanged<String> onChanged;

  const _SearchField({required this.initialText, required this.onChanged});

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0E4E4)),
      ),
      child: TextField(
        controller: _text,
        onChanged: (value) {
          setState(() {});
          widget.onChanged(value);
        },
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        cursorColor: _kRed,
        style: const TextStyle(fontSize: 14, color: _kText),
        decoration: InputDecoration(
          hintText: 'Search in my listings'.tr,
          hintStyle: const TextStyle(fontSize: 14, color: _kMuted),
          prefixIcon: const Icon(Icons.search, size: 20, color: _kSubText),
          suffixIcon: _text.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18, color: _kSubText),
                  onPressed: () {
                    _text.clear();
                    setState(() {});
                    widget.onChanged('');
                  },
                ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
