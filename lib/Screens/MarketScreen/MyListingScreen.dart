import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/MarketScreen/EditListingScreen.dart';
import 'package:mommilk_user/Screens/MarketScreen/ListingTypeSheet.dart';
import 'package:mommilk_user/Screens/MarketScreen/Service/my_listing_controller.dart';

const Color _kBackground = Color(0xFFF5F5F6);
const Color _kRed = Color(0xFFE53935);
const Color _kRedSoft = Color(0xFFFFF1F0);
const Color _kText = Color(0xFF1C1C1E);
const Color _kSubText = Color(0xFF6E6E73);
const Color _kMuted = Color(0xFF9A9AA0);
const Color _kBorder = Color(0xFFE8E8EA);
const Color _kField = Color(0xFFF1F1F3);
const Color _kPlaceholder = Color(0xFFEDEDEF);

const double _kSidePadding = 14;
const double _kGridGap = 10;

class MyListingsScreen extends StatelessWidget {
  MyListingsScreen({super.key});

  final MyListingsController controller = Get.put(MyListingsController());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _kBackground,
        body: SafeArea(
          bottom: false,
          child: GetBuilder<MyListingsController>(
            builder: (_) {
              final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
              return Stack(
                children: [
                  Column(
                    children: [
                      _header(context),
                      Expanded(child: _content(context)),
                    ],
                  ),
                  if (!keyboardOpen)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12 + MediaQuery.of(context).padding.bottom,
                      child: _bottomBar(context),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ── HEADER (back + search, Active / Sold tabs) ───────────────────────────
  Widget _header(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4.w, 6.h, _kSidePadding, 6.h),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: _kText),
                  onPressed: () => Get.back(),
                ),
                Expanded(
                  child: _SearchField(
                    initialText: controller.searchQuery,
                    onChanged: controller.setSearchQuery,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _tab('Active', controller.activeCount, 'ACTIVE'),
              _tab('Sold', controller.soldCount, 'SOLD'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tab(String label, int count, String value) {
    final selected = controller.statusFilter == value;

    return Expanded(
      child: InkWell(
        onTap: () => controller.setStatusFilter(value),
        child: Container(
          height: 46.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _kRed : _kBorder,
                width: selected ? 2 : 1,
              ),
            ),
          ),
          child: Text(
            '${label.tr} ($count)',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: selected ? _kRed : _kSubText,
            ),
          ),
        ),
      ),
    );
  }

  // ── SCROLLING CONTENT (chips + grid) ─────────────────────────────────────
  Widget _content(BuildContext context) {
    final items = controller.filteredListings;
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - _kSidePadding * 2 - _kGridGap) / 2;
    final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      1.3,
    );
    final cardHeight = cardWidth + 138 * textScale;

    final Widget? emptyState;
    if (controller.isLoading && controller.listings.isEmpty) {
      emptyState = const Center(child: CircularProgressIndicator(color: _kRed));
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
    } else {
      emptyState = null;
    }

    return RefreshIndicator(
      color: _kRed,
      onRefresh: controller.refreshAll,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _chipsSection()),
          if (emptyState != null)
            SliverFillRemaining(hasScrollBody: false, child: emptyState)
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                _kSidePadding,
                4,
                _kSidePadding,
                96.h + MediaQuery.of(context).padding.bottom,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: _kGridGap,
                  crossAxisSpacing: _kGridGap,
                  mainAxisExtent: cardHeight,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    return _AppearAnimation(
                      key: ValueKey(item['id']),
                      delay: Duration(milliseconds: 45 * index.clamp(0, 8)),
                      child: _card(context, item),
                    );
                  },
                  childCount: items.length,
                  findChildIndexCallback: (key) {
                    if (key is! ValueKey) return null;
                    final i = items.indexWhere((e) => e['id'] == key.value);
                    return i == -1 ? null : i;
                  },
                ),
              ),
            ),
        ],
      ),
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

  // ── CATEGORY CHIPS ───────────────────────────────────────────────────────
  Widget _chipsSection() {
    final categories = controller.categories;
    if (categories.isEmpty) return SizedBox(height: 8.h);

    return SizedBox(
      height: 54.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: _kSidePadding,
          vertical: 10.h,
        ),
        children: [
          _categoryChip('ALL', 'All'.tr, Icons.apps_rounded),
          for (final c in categories)
            _categoryChip(c, _categoryLabel(c), _categoryIcon(c)),
        ],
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
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _kRedSoft : Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: selected ? _kRed : _kBorder,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 15.sp, color: selected ? _kRed : _kSubText),
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? _kRed : _kText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── PRODUCT CARD ─────────────────────────────────────────────────────────
  Widget _card(BuildContext context, dynamic item) {
    final int id = item['id'];
    final String status = item['status'] ?? '';
    final bool isBusy = controller.busyIds.contains(id);
    final bool isActive = status == 'ACTIVE';
    final bool isSold = status == 'SOLD';

    final place = _place(item);

    return _Pressable(
      onTap: () => _openSheet(context, item),
      child: IgnorePointer(
        ignoring: isBusy,
        child: Opacity(
          opacity: isBusy ? 0.55 : 1,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _kBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _image(item, grayscale: isSold),
                      if (isSold)
                        Container(
                          color: Colors.black.withValues(alpha: 0.28),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Sold'.tr.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                                color: _kText,
                              ),
                            ),
                          ),
                        ),
                      Positioned(left: 8, bottom: 8, child: _ageBadge(item)),
                      Positioned(top: 6, right: 6, child: _menu(context, id)),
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
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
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
                            fontSize: 13,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: _kText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (place.isNotEmpty)
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 12,
                                color: _kMuted,
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: _kSubText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        const Spacer(),
                        _actionButton(
                          label: isActive ? 'Mark sold' : 'Mark active',
                          icon: isActive ? Icons.check : Icons.refresh,
                          onTap: () => _confirmStatusChange(
                            id,
                            isActive ? 'SOLD' : 'ACTIVE',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
      child: Icon(_categoryIcon(item['category']?.toString() ?? ''),
          color: const Color(0xFFC4C4C9), size: 38),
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

  Widget _ageBadge(dynamic item) {
    final age = _timeAgo(item['createdAt']);
    if (age.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 11, color: _kSubText),
          const SizedBox(width: 3),
          Text(
            age,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: _kText,
            ),
          ),
        ],
      ),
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
          isFree ? 'Free'.tr : '\$$price',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: _kRed,
          ),
        ),
        if (showOrigin) ...[
          const SizedBox(width: 6),
          Text(
            '\$$origin',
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

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _kRedSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: _kRed, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: SizedBox(
          height: 32,
          width: double.infinity,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: _kRed),
                  const SizedBox(width: 4),
                  Text(
                    label.tr,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _kRed,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, int id) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        if (value == 'edit') _openEdit(id);
        if (value == 'delete') _confirmDelete(id);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: 18, color: _kText),
              const SizedBox(width: 10),
              Text('Edit'.tr),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              const Icon(Icons.delete_outline, size: 18, color: _kRed),
              const SizedBox(width: 10),
              Text('Delete'.tr, style: const TextStyle(color: _kRed)),
            ],
          ),
        ),
      ],
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 4,
            ),
          ],
        ),
        child: const Icon(Icons.more_vert, size: 17, color: _kText),
      ),
    );
  }

  // ── BOTTOM BAR (like a cart bar) ─────────────────────────────────────────
  Widget _bottomBar(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - value) * 70), child: child),
      ),
      child: Material(
        color: _kRed,
        elevation: 6,
        shadowColor: _kRed.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            showListingTypeSheet(context, onListed: controller.refreshAll);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${controller.activeCount} ${'Active'.tr} · '
                        '${controller.soldCount} ${'Sold'.tr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Sell something new'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Add item'.tr,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white, size: 22),
              ],
            ),
          ),
        ),
      ),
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
                          style: const TextStyle(fontSize: 11.5, color: _kMuted),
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
                label: Text(
                  'Delete'.tr,
                  style: const TextStyle(color: _kRed),
                ),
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

  void _confirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title.tr),
        content: Text(message.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr, style: const TextStyle(color: _kSubText)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _kRed,
              foregroundColor: Colors.white,
            ),
            child: Text(confirmLabel.tr),
          ),
        ],
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────────────────
  String _place(dynamic item) {
    final place = item['placeName']?.toString().trim() ?? '';
    return place.isNotEmpty ? place : (item['zipcode']?.toString().trim() ?? '');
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
    return SizedBox(
      height: 42,
      child: TextField(
        controller: _text,
        onChanged: (value) {
          setState(() {});
          widget.onChanged(value);
        },
        textInputAction: TextInputAction.search,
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
          filled: true,
          fillColor: _kField,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// Shrinks slightly while pressed, like a tap on a product card.
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _Pressable({required this.child, required this.onTap});

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child up the first time it appears.
class _AppearAnimation extends StatelessWidget {
  final Widget child;
  final Duration delay;

  const _AppearAnimation({super.key, required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280) + delay,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 18),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
