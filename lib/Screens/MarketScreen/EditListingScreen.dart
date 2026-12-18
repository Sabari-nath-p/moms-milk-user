import 'package:flutter/services.dart';
import 'package:mommilk_user/Utils/Money.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mommilk_user/Screens/MarketScreen/Service/my_listing_controller.dart';

class EditListingScreen extends StatefulWidget {
  final int listingId;

  const EditListingScreen({super.key, required this.listingId});

  @override
  State<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends State<EditListingScreen> {
  static const Color primaryRed = Color(0xFFE8453C);
  static const Color _redLight = Color(0xFFFFF5F5);
  static const Color _redBorder = Color(0xFFF0D6D6);

  final MyListingsController controller = Get.find<MyListingsController>();
  final PageController pageController = PageController();
  int currentImageIndex = 0;

  final List<String> categories = [
    'CRADLES',
    'TOYS',
    'CLOTHING',
    'STROLLERS',
    'CAR_SEATS',
    'FEEDING',
    'BATH',
    'SAFETY',
    'BOOKS',
    'EDUCATIONAL',
    'OTHER',
  ];

  final List<String> conditions = ["NEW", "LIKE_NEW", "GOOD", "FAIR", "POOR"];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => controller.getListingById(widget.listingId));
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
              Text(
                'Add Photo'.tr,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              SizedBox(height: 16.h),
              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                leading: Container(
                  width: 44.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5E3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: primaryRed,
                    size: 22.sp,
                  ),
                ),
                title: Text(
                  'Take a Photo'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
                subtitle: Text(
                  'Open camera and click a photo'.tr,
                  style: TextStyle(fontSize: 12.sp, color: Color(0xFF6B7280)),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 14.sp,
                  color: Color(0xFF6B7280),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );
                  if (picked != null) {
                    await controller.uploadEditImages([File(picked.path)]);
                  }
                },
              ),
              Divider(height: 1.h),
              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                leading: Container(
                  width: 44.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5E3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: primaryRed,
                    size: 22.sp,
                  ),
                ),
                title: Text(
                  'Choose from Gallery'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
                subtitle: Text(
                  'Select one or more photos'.tr,
                  style: TextStyle(fontSize: 12.sp, color: Color(0xFF6B7280)),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 14.sp,
                  color: Color(0xFF6B7280),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await ImagePicker().pickMultiImage(
                    imageQuality: 80,
                  );
                  if (picked.isNotEmpty) {
                    await controller.uploadEditImages(
                      picked.map((e) => File(e.path)).toList(),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyListingsController>(
      builder: (_) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "Edit Listing".tr,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontSize: 18.sp,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 20.h),
          color: Colors.white,
          child: SizedBox(
            height: 52.h,
            child: ElevatedButton(
              onPressed: controller.isUpdating
                  ? null
                  : () => controller.updateListing(widget.listingId),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: controller.isUpdating
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      "Update Listing".tr,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
        body: controller.isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryRed))
            : SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── IMAGE SECTION ──────────────────────────────────────
                    _imageSection(),
                    SizedBox(height: 20.h),

                    _label("Item Name *".tr),
                    _textField(
                      controller: controller.titleController,
                      hint: "e.g. Wooden Baby Cradle".tr,
                    ),
                    SizedBox(height: 16.h),

                    _label("Category *".tr),
                    // A listing already saved as "MILK" can't be re-pointed
                    // at the baby-item category dropdown — that list doesn't
                    // (and shouldn't) contain "MILK", and feeding a dropdown
                    // a value absent from its items crashes with "Either
                    // zero or 2 or more [DropdownMenuItem]s ... detected
                    // with the same value". Show it as a locked field
                    // instead, same as the create-listing milk flow.
                    controller.isMilk
                        ? _lockedMilkCategoryField()
                        : _dropdownField(
                            value: controller.selectedCategory,
                            items: categories,
                            onChanged: (v) {
                              controller.selectedCategory = v!;
                              controller.update();
                            },
                          ),
                    SizedBox(height: 16.h),

                    _label("Condition *".tr),
                    _dropdownField(
                      value: controller.selectedCondition,
                      items: conditions,
                      onChanged: (v) {
                        controller.selectedCondition = v!;
                        controller.update();
                      },
                    ),
                    SizedBox(height: 16.h),

                    if (controller.isMilk) ...[
                      _label("Quantity (ml) *".tr),
                      _textField(
                        controller: controller.quantityController,
                        hint: "e.g. 500".tr,
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: 16.h),
                      _donationToggleCard(),
                      SizedBox(height: 16.h),
                    ],

                    if (!(controller.isMilk && controller.isDonation)) ...[
                      _label("Price *".tr),
                      _textField(
                        controller: controller.priceController,
                        hint: "e.g. 1500".tr,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: moneyInputFormatters,
                        prefix: AppCurrency.prefix,
                      ),
                    ] else
                      _freeDonationBadge(),
                    SizedBox(height: 16.h),

                    _label("Description *".tr),
                    TextField(
                      controller: controller.descriptionController,
                      maxLines: 5,
                      decoration: _inputDecoration(
                        hintText: "Tell us more about the item".tr,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    _label("Zipcode *".tr),
                    _textField(
                      controller: controller.zipcodeController,
                      hint: "e.g. 600001".tr,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 16.h),

                    // Milk listings send only "zipcode" — no place name.
                    if (!controller.isMilk) ...[
                      _label("Place Name *".tr),
                      _textField(
                        controller: controller.placeController,
                        hint: "e.g. Chennai, Tamil Nadu".tr,
                      ),
                      SizedBox(height: 16.h),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  // ── IMAGE SECTION ──────────────────────────────────────────────────────────
  Widget _imageSection() {
    final images = controller.editImages;
    final hasImages = images.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main image container
        GestureDetector(
          onTap: _showPhotoSourceSheet,
          child: Container(
            height: 220.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _redLight,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: _redBorder, width: 1.5.w),
            ),
            child: !hasImages
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 55.h,
                        width: 55.w,
                        decoration: BoxDecoration(
                          color: primaryRed,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Icon(
                          Icons.add_a_photo_outlined,
                          color: Colors.white,
                          size: 26.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        "Tap to Add Photos".tr,
                        style: TextStyle(
                          color: primaryRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "At least 1 photo required".tr,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      // PageView
                      ClipRRect(
                        borderRadius: BorderRadius.circular(17.r),
                        child: PageView.builder(
                          controller: pageController,
                          itemCount: images.length,
                          onPageChanged: (i) =>
                              setState(() => currentImageIndex = i),
                          itemBuilder: (_, i) {
                            final image = images[i];
                            return Image.network(
                              image["url"],
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 40.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Delete button — top right
                      // FIX #2505: show delete only if more than 1 image;
                      // if only 1 remains, show disabled greyed-out button so user knows
                      Positioned(
                        top: 10.h,
                        right: 10.w,
                        child: images.length > 1
                            ? GestureDetector(
                                onTap: () {
                                  images.removeAt(currentImageIndex);
                                  if (currentImageIndex >= images.length &&
                                      images.isNotEmpty) {
                                    setState(
                                      () =>
                                          currentImageIndex = images.length - 1,
                                    );
                                  }
                                  controller.update();
                                },
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                ),
                              )
                            : GestureDetector(
                                onTap: () {
                                  // Absorb tap so parent GestureDetector (pickImages) is NOT triggered
                                  Get.snackbar(
                                    'Cannot Remove'.tr,
                                    'At least 1 photo is required.'.tr,
                                    backgroundColor: const Color(0xFFE8453C),
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.BOTTOM,
                                    duration: const Duration(seconds: 2),
                                    margin: EdgeInsets.all(12.w),
                                    borderRadius: 10.r,
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                ),
                              ),
                      ),

                      // Dot indicators
                      if (images.length > 1)
                        Positioned(
                          bottom: 10.h,
                          left: 0.w,
                          right: 0.w,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(images.length, (i) {
                              final active = currentImageIndex == i;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: EdgeInsets.symmetric(horizontal: 3.w),
                                height: 8.h,
                                width: active ? 20.w : 8.w,
                                decoration: BoxDecoration(
                                  color: active ? Colors.white : Colors.white54,
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                              );
                            }),
                          ),
                        ),

                      // Image counter
                      if (images.length > 1)
                        Positioned(
                          bottom: 10.h,
                          right: 12.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Text(
                              '${currentImageIndex + 1}/${images.length}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.sp,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),

        // Hint + photo count row
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Row(
            children: [
              Icon(
                hasImages ? Icons.check_circle_outline : Icons.error_outline,
                size: 14.sp,
                color: hasImages ? Colors.green : primaryRed,
              ),
              SizedBox(width: 5.w),
              Text(
                hasImages
                    ? '${images.length} photo${images.length == 1 ? '' : 's'} • Swipe to browse • Tap image to add more'
                    : 'At least 1 photo is required'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: hasImages ? Colors.grey.shade600 : primaryRed,
                  fontWeight: hasImages ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        // Thumbnail strip
        if (images.length > 1) ...[
          SizedBox(height: 10.h),
          SizedBox(
            height: 56.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (_, i) {
                final active = i == currentImageIndex;
                return GestureDetector(
                  onTap: () {
                    pageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    width: 56.w,
                    height: 56.h,
                    margin: EdgeInsets.only(right: 8.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: active ? primaryRed : Colors.grey.shade300,
                        width: active ? 2.w : 1.w,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7.r),
                      child: Image.network(
                        images[i]["url"],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: Icon(
                            Icons.image_outlined,
                            size: 18.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? prefix,
  }) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    inputFormatters: inputFormatters,
    decoration: _inputDecoration(hintText: hint, prefix: prefix),
  );

  Widget _dropdownField({
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) => DropdownButtonFormField<String>(
    value: value,
    decoration: _inputDecoration(),
    items: items
        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
        .toList(),
    onChanged: onChanged,
  );

  // ── Milk-only: locked "Category" field (always MILK) ────────────────────
  Widget _lockedMilkCategoryField() => Container(
    height: 52.h,
    padding: EdgeInsets.symmetric(horizontal: 14.w),
    decoration: BoxDecoration(
      color: const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: _redBorder),
    ),
    child: Row(
      children: [
        Icon(Icons.water_drop_outlined, color: primaryRed, size: 18.sp),
        SizedBox(width: 8.w),
        Text("Milk".tr, style: TextStyle(fontSize: 14.sp)),
        const Spacer(),
        Icon(Icons.lock_outline, color: Color(0xFF6B7280), size: 16.sp),
      ],
    ),
  );

  // ── Milk-only: "Free Donation" toggle ────────────────────────────────────
  Widget _donationToggleCard() => Container(
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: controller.isDonation ? const Color(0xFFF0FDF4) : Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(
        color: controller.isDonation ? const Color(0xFFBBF7D0) : _redBorder,
      ),
    ),
    child: Row(
      children: [
        Container(
          width: 36.w,
          height: 36.h,
          decoration: BoxDecoration(
            color: controller.isDonation
                ? const Color(0xFFEFFBF3)
                : const Color(0xFFFFE5E3),
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Icon(
            Icons.volunteer_activism_outlined,
            color: controller.isDonation ? const Color(0xFF16A34A) : primaryRed,
            size: 18.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Free Donation".tr,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2.h),
              Text(
                AppCurrency.localize(
                  "Mark this as a free donation — price will be set to \$0".tr,
                ),
                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        Switch(
          value: controller.isDonation,
          activeColor: const Color(0xFF16A34A),
          onChanged: (v) => controller.setIsDonation(v),
        ),
      ],
    ),
  );

  // ── Milk-only: shown instead of the Price field when isDonation is true ─
  Widget _freeDonationBadge() => Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
    decoration: BoxDecoration(
      color: const Color(0xFFF0FDF4),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFFBBF7D0)),
    ),
    child: Row(
      children: [
        Icon(
          Icons.card_giftcard_outlined,
          color: Color(0xFF16A34A),
          size: 16.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          AppCurrency.localize("Free — \$0 (Donation)".tr),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF16A34A),
          ),
        ),
      ],
    ),
  );

  Widget _label(String text) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Text(
      text,
      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
    ),
  );

  InputDecoration _inputDecoration({String? hintText, String? prefix}) =>
      InputDecoration(
        hintText: hintText,
        prefixText: prefix,
        filled: true,
        fillColor: const Color(0xFFFFF9F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: Color(0xFFF0D6D6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: Color(0xFFF0D6D6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: Color(0xFFE8453C), width: 1.5.w),
        ),
      );
}
