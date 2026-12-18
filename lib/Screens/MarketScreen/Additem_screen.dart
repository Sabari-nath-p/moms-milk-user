import 'package:mommilk_user/Utils/Money.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:mommilk_user/Screens/MarketScreen/Service/add_marketcontroller.dart';

const Color _kRed = Color(0xFFE8453C);
const Color _kRedLight = Color(0xFFFFE5E3);
const Color _kRedBorder = Color(0xFFF0D6D6);
const Color _kGreen = Color(0xFF22C55E);
const Color _kBg = Color(0xFFFAFAFA);
const Color _kHint = Color(0xFFBBBBBB);
const Color _kLabel = Color(0xFF1A1A1A);
const Color _kSubLabel = Color(0xFF6B7280);
const Color _kBorder = Color(0xFFE8E8E8);

const int _kMaxPhotos = 8;

class AddItemScreen extends StatefulWidget {
  // When true, this flow lists breast milk instead of a baby item —
  // category is locked to "MILK" and the Details step adds a volume
  // (quantity in ml) field plus a "free donation" toggle.
  final bool isMilk;

  AddItemScreen({super.key, this.isMilk = false});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final AddMarketplaceController controller = Get.put(
    AddMarketplaceController(),
  );

  int _step = 0;

  final _materialsInputCtrl = TextEditingController();
  final _colorsInputCtrl = TextEditingController();
  final _boxInputCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  final _materialsFocus = FocusNode();
  final _colorsFocus = FocusNode();
  final _boxFocus = FocusNode();

  final List<String> _categories = [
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
  final List<String> _conditions = ['NEW', 'LIKE_NEW', 'GOOD', 'FAIR', 'POOR'];

  @override
  void initState() {
    super.initState();
    controller.setMilkMode(widget.isMilk);
    _materialsFocus.addListener(() {
      if (!_materialsFocus.hasFocus &&
          _materialsInputCtrl.text.trim().isNotEmpty) {
        controller.addMaterial(_materialsInputCtrl.text.trim());
        _materialsInputCtrl.clear();
      }
    });
    _colorsFocus.addListener(() {
      if (!_colorsFocus.hasFocus && _colorsInputCtrl.text.trim().isNotEmpty) {
        controller.addColor(_colorsInputCtrl.text.trim());
        _colorsInputCtrl.clear();
      }
    });
    _boxFocus.addListener(() {
      if (!_boxFocus.hasFocus && _boxInputCtrl.text.trim().isNotEmpty) {
        controller.addBoxItem(_boxInputCtrl.text.trim());
        _boxInputCtrl.clear();
      }
    });
  }

  @override
  void dispose() {
    _materialsInputCtrl.dispose();
    _colorsInputCtrl.dispose();
    _boxInputCtrl.dispose();
    _pincodeCtrl.dispose();
    _materialsFocus.dispose();
    _colorsFocus.dispose();
    _boxFocus.dispose();
    super.dispose();
  }

  String _catLabel(String c) {
    // Human-readable label, then translated
    final label = c
        .split('_')
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
    return label.tr;
  }

  String _condLabel(String c) {
    switch (c) {
      case 'LIKE_NEW':
        return 'Like New'.tr;
      case 'NEW':
        return 'New'.tr;
      case 'GOOD':
        return 'Good'.tr;
      case 'FAIR':
        return 'Fair'.tr;
      case 'POOR':
        return 'Poor'.tr;
      default:
        return c[0] + c.substring(1).toLowerCase();
    }
  }

  Color _condDot(String c) {
    switch (c) {
      case 'NEW':
      case 'LIKE_NEW':
        return _kGreen;
      case 'GOOD':
        return Color(0xFFF59E0B);
      case 'FAIR':
        return Color(0xFFF97316);
      case 'POOR':
        return Color(0xFFDC2626);
      default:
        return _kSubLabel;
    }
  }

  // ── Photo picker: show bottom sheet → Camera or Gallery ──────────────────
  // This is called when user taps the main "Tap to add photos" box OR the "+ Add more" button.
  // Design matches screenshot 4: single tap box → bottom sheet → pick source.
  void _showPhotoSourceSheet() {
    if (controller.selectedImages.length >= _kMaxPhotos) {
      Get.snackbar(
        'Limit Reached',
        'Only up to $_kMaxPhotos photos can be added.',
        backgroundColor: _kRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) {
        final remaining = _kMaxPhotos - controller.selectedImages.length;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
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
                    color: _kLabel,
                  ),
                ),
                SizedBox(height: 16.h),
                // Camera option
                ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                  leading: Container(
                    width: 44.w,
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: _kRedLight,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: _kRed,
                      size: 22.sp,
                    ),
                  ),
                  title: Text(
                    'Take a Photo'.tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      color: _kLabel,
                    ),
                  ),
                  subtitle: Text(
                    'Open camera and click a photo'.tr,
                    style: TextStyle(fontSize: 12.sp, color: _kSubLabel),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14.sp,
                    color: _kSubLabel,
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickFromCamera();
                  },
                ),
                Divider(height: 1.h),
                // Gallery option
                ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                  leading: Container(
                    width: 44.w,
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: _kRedLight,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: _kRed,
                      size: 22.sp,
                    ),
                  ),
                  title: Text(
                    'Choose from Gallery'.tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      color: _kLabel,
                    ),
                  ),
                  subtitle: Text(
                    'Select up to $remaining photo${remaining == 1 ? '' : 's'}',
                    style: TextStyle(fontSize: 12.sp, color: _kSubLabel),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14.sp,
                    color: _kSubLabel,
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickFromGallery();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickFromCamera() async {
    final current = controller.selectedImages.length;
    if (current >= _kMaxPhotos) {
      Get.snackbar(
        'Limit Reached',
        'Only up to $_kMaxPhotos photos can be added.',
        backgroundColor: _kRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 60,
    );
    if (picked == null) return;
    // Recheck after picking — user may have been at limit-1
    if (controller.selectedImages.length >= _kMaxPhotos) {
      Get.snackbar(
        'Limit Reached',
        'Only up to $_kMaxPhotos photos can be added.',
        backgroundColor: _kRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final file = File(picked.path);
    controller.setSelectedImages([...controller.selectedImages, file]);
    await controller.uploadImages([file]);
  }

  Future<void> _pickFromGallery() async {
    final currentCount = controller.selectedImages.length;
    if (currentCount >= _kMaxPhotos) {
      Get.snackbar(
        'Limit Reached',
        'Only up to $_kMaxPhotos photos can be added.',
        backgroundColor: _kRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final remaining = _kMaxPhotos - currentCount;
    final picked = await ImagePicker().pickMultiImage(imageQuality: 60);
    if (picked.isEmpty) return;

    // Hard-cap: only take what fits
    final allowed = picked.take(remaining).toList();
    if (picked.length > remaining) {
      Get.snackbar(
        'Too Many Photos',
        'Only $remaining more photo${remaining == 1 ? '' : 's'} allowed. First $remaining selected.',
        backgroundColor: _kRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 3),
      );
    }
    final files = allowed.map((e) => File(e.path)).toList();
    controller.setSelectedImages([...controller.selectedImages, ...files]);
    await controller.uploadImages(files);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: controller.purchasedOn ?? DateTime.now(),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(
          ctx,
        ).copyWith(colorScheme: const ColorScheme.light(primary: _kRed)),
        child: child!,
      ),
    );
    if (d != null) controller.setPurchasedOn(d);
  }

  bool _hasRealText(String value) =>
      RegExp(r'[a-zA-Z0-9\u0900-\u097F]').hasMatch(value);

  bool _validateStep() {
    switch (_step) {
      case 0:
        if (controller.isUploadingImage) {
          _snack('Please wait — photos are still uploading');
          return false;
        }
        if (controller.selectedImages.isEmpty) {
          _snack('Please add at least one photo');
          return false;
        }
        if (controller.imageUrls.isEmpty) {
          _snack(
            'Photo upload failed. Please remove the photo and try adding it again.',
          );
          return false;
        }
        return true;

      case 1:
        final title = controller.titleController.text.trim();
        if (title.isEmpty) {
          _snack('Enter item name');
          return false;
        }
        if (!_hasRealText(title)) {
          _snack('Item name must contain valid characters');
          return false;
        }

        if (widget.isMilk) {
          final qty = controller.quantityController.text.trim();
          if (qty.isEmpty) {
            _snack('Enter quantity in ml');
            return false;
          }
          final qtyInt = int.tryParse(qty);
          if (qtyInt == null || qtyInt <= 0) {
            _snack('Enter a valid quantity');
            return false;
          }
          // Donation listings skip price validation — backend forces price to 0.
          if (controller.isDonation) return true;
        }

        final price = controller.priceController.text.trim();
        if (price.isEmpty) {
          _snack('Enter price');
          return false;
        }
        final priceInt = parseMoney(price);
        if (priceInt == null || priceInt <= 0) {
          _snack('Enter a valid price');
          return false;
        }
        final origText = controller.originalPriceController.text.trim();
        if (origText.isNotEmpty) {
          final origInt = parseMoney(origText);
          if (origInt == null || origInt <= 0) {
            _snack('Enter a valid original price');
            return false;
          }
          if (origInt <= priceInt) {
            _snack('Original price must be higher than selling price');
            return false;
          }
        }
        return true;

      case 2:
        if (!widget.isMilk) {
          if (_materialsInputCtrl.text.trim().isNotEmpty) {
            controller.addMaterial(_materialsInputCtrl.text.trim());
            _materialsInputCtrl.clear();
          }
          if (_colorsInputCtrl.text.trim().isNotEmpty) {
            controller.addColor(_colorsInputCtrl.text.trim());
            _colorsInputCtrl.clear();
          }
          if (_boxInputCtrl.text.trim().isNotEmpty) {
            controller.addBoxItem(_boxInputCtrl.text.trim());
            _boxInputCtrl.clear();
          }
        }
        final pincode = _pincodeCtrl.text.trim();
        final place = controller.placeController.text.trim();
        final desc = controller.descriptionController.text.trim();
        if (pincode.isEmpty) {
          _snack('Enter pin code');
          return false;
        }
        if (!RegExp(r'^\d{5,10}$').hasMatch(pincode)) {
          _snack('Pin code must be 5–10 digits');
          return false;
        }
        // Milk listings send only "zipcode" — no separate place name field.
        if (!widget.isMilk) {
          if (place.isEmpty) {
            _snack('Enter place');
            return false;
          }
          if (!_hasRealText(place)) {
            _snack('Place must contain valid characters');
            return false;
          }
        }
        if (desc.isEmpty) {
          _snack('Enter description');
          return false;
        }
        if (desc.isEmpty) {
          _snack('Description is required');
          return false;
        }
        if (!_hasRealText(desc)) {
          _snack('Description must contain real text');
          return false;
        }
        return true;

      default:
        return true;
    }
  }

  void _snack(String msg) => Get.snackbar(
    'Error',
    msg,
    backgroundColor: _kRed,
    colorText: Colors.white,
    snackPosition: SnackPosition.BOTTOM,
  );

  void _next() {
    if (!_validateStep()) return;
    if (_step < 3) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _submit() {
    controller.zipcodeController.text = _pincodeCtrl.text.trim();
    controller.createListing();
  }

  static List<String> get _stepLabels => [
    'Photos'.tr,
    'Details'.tr,
    'Info'.tr,
    'Review'.tr,
  ];
  static List<String> get _stepNext => [
    'Next: Item Details'.tr,
    'Next: More Info'.tr,
    'Next: Review'.tr,
    'Post Item'.tr,
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddMarketplaceController>(
      builder: (ctrl) => Scaffold(
        backgroundColor: _kBg,
        appBar: _appBar(),
        body: Column(
          children: [
            _stepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
                child: _stepBody(ctrl),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _bottomBar(ctrl),
      ),
    );
  }

  PreferredSizeWidget _appBar() => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    leading: IconButton(
      onPressed: () => _step > 0 ? setState(() => _step--) : Get.back(),
      icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 18.sp),
    ),
    title: Text(
      (widget.isMilk ? 'List Breast Milk' : 'List an Item').tr,
      style: TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.w700,
        fontSize: 17.sp,
      ),
    ),
  );

  Widget _stepIndicator() => Container(
    color: Colors.white,
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepNode(0),
        Expanded(child: _linePad(0 < _step)),
        _stepNode(1),
        Expanded(child: _linePad(1 < _step)),
        _stepNode(2),
        Expanded(child: _linePad(2 < _step)),
        _stepNode(3),
      ],
    ),
  );

  Widget _stepNode(int i) {
    final done = i < _step;
    final current = i == _step;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepCircle(i + 1, done: done, current: current),
        SizedBox(height: 4.h),
        Text(
          _stepLabels[i],
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: current || done ? FontWeight.w600 : FontWeight.w400,
            color: current || done ? _kRed : _kSubLabel,
          ),
        ),
      ],
    );
  }

  Widget _linePad(bool active) => Padding(
    padding: EdgeInsets.only(top: 14.h, bottom: 20.h),
    child: _dashedLine(active),
  );

  Widget _stepCircle(int n, {required bool done, required bool current}) {
    if (done) {
      return Container(
        width: 28.w,
        height: 28.h,
        decoration: BoxDecoration(color: _kRed, shape: BoxShape.circle),
        child: Icon(Icons.check, color: Colors.white, size: 14.sp),
      );
    }
    return Container(
      width: 28.w,
      height: 28.h,
      decoration: BoxDecoration(
        color: current ? _kRed : Color(0xFFFFE5E3),
        shape: BoxShape.circle,
        border: Border.all(
          color: current ? _kRed : Color(0xFFDDDDDD),
          width: 1.5.w,
        ),
      ),
      child: Center(
        child: Text(
          '$n',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: current ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _dashedLine(bool active) => LayoutBuilder(
    builder: (_, bc) {
      final dashW = 4.0.w, gap = 3.0.w;
      final count = (bc.maxWidth / (dashW + gap)).floor();
      return Row(
        children: List.generate(
          count,
          (_) => Container(
            width: dashW,
            height: 1.5.h,
            margin: EdgeInsets.only(right: gap),
            color: active ? _kRed : Color(0xFFDDDDDD),
          ),
        ),
      );
    },
  );

  Widget _stepBody(AddMarketplaceController ctrl) {
    switch (_step) {
      case 0:
        return _photosStep(ctrl);
      case 1:
        return _detailsStep(ctrl);
      case 2:
        return _infoStep(ctrl);
      case 3:
        return _reviewStep(ctrl);
      default:
        return SizedBox();
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  STEP 0 — PHOTOS
  //  Design: single "Tap to add photos" box (like screenshot 4)
  //  Tapping opens a bottom sheet with Camera / Gallery options
  //  After photos added: thumbnails appear below with "+ Add more" button
  // ══════════════════════════════════════════════════════════════════════════

  Widget _photosStep(AddMarketplaceController ctrl) {
    final limitReached = ctrl.selectedImages.length >= _kMaxPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add photos of your item'.tr,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _kLabel,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Good photos sell faster! (@count/@max)'.trParams({
            'count': '${ctrl.selectedImages.length}',
            'max': '$_kMaxPhotos',
          }),
          style: TextStyle(fontSize: 13.sp, color: _kSubLabel),
        ),
        SizedBox(height: 16.h),

        // ALWAYS show the tap box — even after photos are added
        // Tapping always opens Camera/Gallery sheet
        GestureDetector(
          onTap: limitReached ? null : _showPhotoSourceSheet,
          child: Container(
            height: 160.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: limitReached ? Color(0xFFF5F5F5) : Color(0xFFFFF5F5),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: limitReached ? Color(0xFFDDDDDD) : _kRedBorder,
                width: 1.5.w,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56.w,
                  height: 56.h,
                  decoration: BoxDecoration(
                    color: limitReached ? Color(0xFFEEEEEE) : _kRedLight,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    color: limitReached ? Colors.grey : _kRed,
                    size: 26.sp,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  limitReached
                      ? 'Maximum $_kMaxPhotos photos reached'
                      : 'Tap to add photos'.tr,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: limitReached ? Colors.grey : _kLabel,
                  ),
                ),
                if (!limitReached) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Upload up to 8 photos'.tr,
                    style: TextStyle(fontSize: 12.sp, color: _kSubLabel),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Thumbnails grid below the tap box
        if (ctrl.selectedImages.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              ctrl.selectedImages.length,
              (i) => _thumb(ctrl, i),
            ),
          ),
        ],

        SizedBox(height: 20.h),
        _tipsCard(),
      ],
    );
  }

  void _viewPhotoFullScreen(BuildContext context, File file) {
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
              child: Center(child: Image.file(file, fit: BoxFit.contain)),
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

  Widget _thumb(AddMarketplaceController ctrl, int i) => Stack(
    children: [
      GestureDetector(
        onTap: () => _viewPhotoFullScreen(context, ctrl.selectedImages[i]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: SizedBox(
            width: 80.w,
            height: 80.h,
            child: Image.file(ctrl.selectedImages[i], fit: BoxFit.cover),
          ),
        ),
      ),
      if (i == 0)
        Positioned(
          bottom: 0.h,
          left: 0.w,
          right: 0.w,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 3.h),
            decoration: BoxDecoration(
              color: _kRed,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(10.r),
              ),
            ),
            child: Text(
              'Primary'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      Positioned(
        top: 4.h,
        right: 4.w,
        child: GestureDetector(
          onTap: () {
            final imgs = List<File>.from(ctrl.selectedImages)..removeAt(i);
            ctrl.setSelectedImages(imgs);
          },
          child: Container(
            width: 18.w,
            height: 18.h,
            decoration: BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close, color: Colors.white, size: 11.sp),
          ),
        ),
      ),
    ],
  );

  Widget _tipsCard() => Container(
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: Color(0xFFFFF5F5),
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lightbulb_outline, color: _kRed, size: 16.sp),
            SizedBox(width: 6.w),
            Text(
              'Tips for good photos'.tr,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: _kLabel,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        for (final t in [
          'Use natural light'.tr,
          'Show all angles'.tr,
          'Include any flaws'.tr,
        ])
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Row(
              children: [
                Icon(Icons.check, color: _kRed, size: 14.sp),
                SizedBox(width: 6.w),
                Text(
                  t,
                  style: TextStyle(fontSize: 12.sp, color: _kSubLabel),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  //  STEP 1 — BASIC DETAILS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _detailsStep(AddMarketplaceController ctrl) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Basic Details'.tr,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: _kLabel,
        ),
      ),
      SizedBox(height: 20.h),

      _fieldLabel((widget.isMilk ? 'Listing Title *' : 'Item Name *').tr),
      _inputField(
        controller: ctrl.titleController,
        hint: widget.isMilk
            ? 'e.g. Fresh Breast Milk - 500ml'
            : 'e.g. Wooden Baby Cradle - Barely Used',
        maxLength: 60,
        showCounter: true,
      ),
      SizedBox(height: 16.h),

      _fieldLabel('Category *'.tr),
      widget.isMilk
          ? _lockedMilkCategoryField()
          : _dropdownField<String>(
              value: ctrl.selectedCategory,
              items: _categories,
              leadingIcon: Icons.category_outlined,
              iconColor: _kRed,
              label: _catLabel,
              onChanged: (v) {
                ctrl.selectedCategory = v!;
                ctrl.update();
              },
            ),
      SizedBox(height: 16.h),

      if (!widget.isMilk) ...[
        _fieldLabel('Condition *'.tr),
        _dropdownField<String>(
          value: ctrl.selectedCondition,
          items: _conditions,
          leadingDot: true,
          dotColor: _condDot(ctrl.selectedCondition),
          label: _condLabel,
          onChanged: (v) {
            ctrl.selectedCondition = v!;
            ctrl.update();
          },
        ),
        SizedBox(height: 16.h),
      ],

      if (widget.isMilk) ...[
        _fieldLabel('Quantity (ml) *'.tr),
        _inputField(
          controller: ctrl.quantityController,
          hint: '500',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          prefixIcon: Icon(
            Icons.water_drop_outlined,
            color: _kSubLabel,
            size: 18.sp,
          ),
        ),
        SizedBox(height: 16.h),

        _fieldLabel('Baby\'s Age (months)'.tr),
        _inputField(
          controller: ctrl.donorBabyAgeController,
          hint: 'e.g. 4',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          prefixIcon: Icon(
            Icons.child_care_outlined,
            color: _kSubLabel,
            size: 18.sp,
          ),
        ),
        SizedBox(height: 16.h),

        _donationToggleCard(ctrl),
        SizedBox(height: 16.h),
      ],

      if (!(widget.isMilk && ctrl.isDonation)) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Price *'.tr),
                  _inputField(
                    controller: ctrl.priceController,
                    hint: '1500',
                    prefix: AppCurrency.prefix,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: moneyInputFormatters,
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Original Price'.tr),
                  _inputField(
                    controller: ctrl.originalPriceController,
                    hint: '2999',
                    prefix: AppCurrency.prefix,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: moneyInputFormatters,
                  ),
                ],
              ),
            ),
          ],
        ),
      ] else
        _freeDonationPriceBadge(),

      if (ctrl.savings != null && ctrl.discountPercent != null)
        Container(
          margin: EdgeInsets.only(top: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Color(0xFFBBF7D0)),
          ),
          child: Row(
            children: [
              Icon(Icons.local_offer_outlined, color: _kGreen, size: 14.sp),
              SizedBox(width: 6.w),
              Text(
                '${'Buyers save'.tr} ${AppCurrency.symbol}${formatMoney(ctrl.savings ?? 0)} (${ctrl.discountPercent}% ${'off'.tr})',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: _kGreen,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

      // Purchased On / Brand — not part of the milk listing payload, so
      // this row is only shown for regular baby-item listings.
      if (!widget.isMilk) ...[
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Purchased On'.tr),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      height: 50.h,
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: _kBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: _kRed,
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            ctrl.purchasedOn != null
                                ? DateFormat(
                                    'dd MMM yyyy',
                                  ).format(ctrl.purchasedOn!)
                                : '15 Jan 2024',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: ctrl.purchasedOn != null
                                  ? _kLabel
                                  : _kHint,
                            ),
                          ),
                          Spacer(),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: _kSubLabel,
                            size: 18.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Brand'.tr),
                  _inputField(
                    controller: ctrl.brandController,
                    hint: 'Fisher-Price',
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ],
  );

  // ── Milk-only: locked "Category" field (always MILK, matches dropdown look) ─
  Widget _lockedMilkCategoryField() => Container(
    height: 50.h,
    padding: EdgeInsets.symmetric(horizontal: 12.w),
    decoration: BoxDecoration(
      color: Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: _kBorder),
    ),
    child: Row(
      children: [
        Icon(Icons.water_drop_outlined, color: _kRed, size: 16.sp),
        SizedBox(width: 8.w),
        Text(
          'Milk'.tr,
          style: TextStyle(fontSize: 14.sp, color: _kLabel),
        ),
        Spacer(),
        Icon(Icons.lock_outline, color: _kSubLabel, size: 16.sp),
      ],
    ),
  );

  // ── Milk-only: "Free Donation" toggle card ───────────────────────────────
  Widget _donationToggleCard(AddMarketplaceController ctrl) => Container(
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: ctrl.isDonation ? Color(0xFFF0FDF4) : Colors.white,
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: ctrl.isDonation ? Color(0xFFBBF7D0) : _kBorder),
    ),
    child: Row(
      children: [
        Container(
          width: 36.w,
          height: 36.h,
          decoration: BoxDecoration(
            color: ctrl.isDonation ? Color(0xFFEFFBF3) : _kRedLight,
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Icon(
            Icons.volunteer_activism_outlined,
            color: ctrl.isDonation ? _kGreen : _kRed,
            size: 18.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Free Donation'.tr,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: _kLabel,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                AppCurrency.localize(
                  'Mark this as a free donation — price will be set to \$0'.tr,
                ),
                style: TextStyle(fontSize: 11.sp, color: _kSubLabel),
              ),
            ],
          ),
        ),
        Switch(
          value: ctrl.isDonation,
          activeColor: _kGreen,
          onChanged: (v) => ctrl.setIsDonation(v),
        ),
      ],
    ),
  );

  // ── "Featured Listing" toggle card — all listing types ──────────────────
  Widget _featuredToggleCard(AddMarketplaceController ctrl) => Container(
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: ctrl.isFeatured ? Color(0xFFFFF7ED) : Colors.white,
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: ctrl.isFeatured ? Color(0xFFFED7AA) : _kBorder),
    ),
    child: Row(
      children: [
        Container(
          width: 36.w,
          height: 36.h,
          decoration: BoxDecoration(
            color: ctrl.isFeatured ? Color(0xFFFFEDD5) : _kRedLight,
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Icon(
            Icons.star_outline_rounded,
            color: ctrl.isFeatured ? Color(0xFFF97316) : _kRed,
            size: 18.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Featured Listing'.tr,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: _kLabel,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Show this listing in the Featured Products section'.tr,
                style: TextStyle(fontSize: 11.sp, color: _kSubLabel),
              ),
            ],
          ),
        ),
        Switch(
          value: ctrl.isFeatured,
          activeColor: Color(0xFFF97316),
          onChanged: (v) => ctrl.setIsFeatured(v),
        ),
      ],
    ),
  );

  // ── Milk-only: shown instead of the Price row when isDonation is true ───
  Widget _freeDonationPriceBadge() => Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
    decoration: BoxDecoration(
      color: Color(0xFFF0FDF4),
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: Color(0xFFBBF7D0)),
    ),
    child: Row(
      children: [
        Icon(Icons.card_giftcard_outlined, color: _kGreen, size: 16.sp),
        SizedBox(width: 8.w),
        Text(
          AppCurrency.localize('Free — \$0 (Donation)'.tr),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: _kGreen,
          ),
        ),
      ],
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  //  STEP 2 — MORE INFORMATION
  // ══════════════════════════════════════════════════════════════════════════

  Widget _infoStep(AddMarketplaceController ctrl) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'More Information'.tr,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: _kLabel,
        ),
      ),
      SizedBox(height: 4.h),
      Text(
        'Add more details to help buyers know your item better.'.tr,
        style: TextStyle(fontSize: 13.sp, color: _kSubLabel),
      ),
      SizedBox(height: 20.h),

      if (widget.isMilk) ...[
        // Milk listings send only "zipcode" — no separate place name field.
        _fieldLabel('Pin Code *'.tr),
        _inputField(
          controller: _pincodeCtrl,
          hint: '600001',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          prefixIcon: Icon(
            Icons.location_on_outlined,
            color: _kSubLabel,
            size: 18.sp,
          ),
        ),
      ] else
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Pin Code *'.tr),
                  _inputField(
                    controller: _pincodeCtrl,
                    hint: '600001',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: _kSubLabel,
                      size: 18.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Place *'.tr),
                  _inputField(
                    controller: ctrl.placeController,
                    hint: 'e.g. Alappuzha, Kerala',
                  ),
                ],
              ),
            ),
          ],
        ),
      SizedBox(height: 16.h),

      _fieldLabel('Description *'.tr),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: _kBorder),
        ),
        child: TextField(
          controller: ctrl.descriptionController,
          maxLines: 5,
          maxLength: 500,
          style: TextStyle(fontSize: 14.sp, color: _kLabel),
          decoration: InputDecoration(
            hintText: 'Tell us more about the item'.tr,
            hintStyle: TextStyle(color: _kHint, fontSize: 14.sp),
            border: InputBorder.none,
            contentPadding: EdgeInsets.all(12.w),
            counterStyle: TextStyle(fontSize: 11.sp, color: _kSubLabel),
          ),
        ),
      ),
      // Materials / Colors / Dimensions / Box Contains aren't part of the
      // milk listing payload, so they only apply to baby-item listings.
      if (!widget.isMilk) ...[
        SizedBox(height: 16.h),
        _fieldLabel('Materials'.tr),
        _tagInputField(
          tags: ctrl.materials,
          inputCtrl: _materialsInputCtrl,
          focusNode: _materialsFocus,
          hint: 'e.g. Wood, Plastic...',
          onAdd: () {
            controller.addMaterial(_materialsInputCtrl.text.trim());
            _materialsInputCtrl.clear();
          },
          onRemove: ctrl.removeMaterial,
        ),
        SizedBox(height: 16.h),

        _fieldLabel('Colors'.tr),
        _tagInputField(
          tags: ctrl.colors,
          inputCtrl: _colorsInputCtrl,
          focusNode: _colorsFocus,
          hint: 'e.g. Red, Blue...',
          onAdd: () {
            controller.addColor(_colorsInputCtrl.text.trim());
            _colorsInputCtrl.clear();
          },
          onRemove: ctrl.removeColor,
        ),
        SizedBox(height: 16.h),

        _fieldLabel('Dimensions'.tr),
        _inputField(
          controller: ctrl.dimensionsController,
          hint: '60cm x 40cm x 35cm',
          prefixIcon: Icon(
            Icons.straighten_outlined,
            color: _kSubLabel,
            size: 18.sp,
          ),
        ),
        SizedBox(height: 16.h),

        _fieldLabel('Box Contains'.tr),
        _tagInputField(
          tags: ctrl.boxContains,
          inputCtrl: _boxInputCtrl,
          focusNode: _boxFocus,
          hint: 'e.g. Manual, Charger...',
          onAdd: () {
            controller.addBoxItem(_boxInputCtrl.text.trim());
            _boxInputCtrl.clear();
          },
          onRemove: ctrl.removeBoxItem,
        ),
      ],
      SizedBox(height: 20.h),

      _featuredToggleCard(ctrl),
      SizedBox(height: 20.h),

      Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lightbulb_outline, color: _kRed, size: 16.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tips'.tr,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: _kLabel,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    (widget.isMilk
                            ? 'A clear description helps other moms trust your listing!'
                            : 'More details build trust and help you sell faster!')
                        .tr,
                    style: TextStyle(fontSize: 12.sp, color: _kSubLabel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // ══════════════════════════════════════════════════════════════════════════
  //  STEP 3 — REVIEW
  // ══════════════════════════════════════════════════════════════════════════

  Widget _reviewStep(AddMarketplaceController ctrl) {
    final price = parseMoney(ctrl.priceController.text) ?? 0;
    final origPrice = parseMoney(ctrl.originalPriceController.text);
    final disc = ctrl.discountPercent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review Your Listing'.tr,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _kLabel,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Please review all details before posting your item.'.tr,
          style: TextStyle(fontSize: 13.sp, color: _kSubLabel),
        ),
        SizedBox(height: 16.h),

        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: _kBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Stack(
                  children: [
                    SizedBox(
                      width: 90.w,
                      height: 90.h,
                      child: ctrl.selectedImages.isNotEmpty
                          ? Image.file(
                              ctrl.selectedImages[0],
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: Color(0xFFF5F5F5),
                              child: Icon(
                                Icons.image_outlined,
                                color: _kSubLabel,
                              ),
                            ),
                    ),
                    Positioned(
                      bottom: 0.h,
                      left: 0.w,
                      right: 0.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 3.h),
                        decoration: BoxDecoration(
                          color: _kRed,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          'Primary'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ctrl.titleController.text.trim().isNotEmpty
                          ? ctrl.titleController.text.trim()
                          : 'Item Title'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: _kLabel,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Text(
                          (widget.isMilk && ctrl.isDonation)
                              ? 'FREE'.tr
                              : '${AppCurrency.symbol}${formatMoney(price)}',
                          style: TextStyle(
                            color: (widget.isMilk && ctrl.isDonation)
                                ? _kGreen
                                : _kRed,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        if (origPrice != null &&
                            !(widget.isMilk && ctrl.isDonation))
                          Text(
                            '${AppCurrency.symbol}${formatMoney(origPrice)}',
                            style: TextStyle(
                              color: _kSubLabel,
                              fontSize: 13.sp,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: _kSubLabel,
                            ),
                          ),
                      ],
                    ),
                    if (disc != null) ...[
                      SizedBox(height: 4.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Text(
                          '$disc% OFF',
                          style: TextStyle(
                            color: _kGreen,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: _kBorder),
          ),
          child: Column(
            children: [
              _reviewRow(
                Icons.sell_outlined,
                _kRed,
                'Category'.tr,
                widget.isMilk ? 'Milk'.tr : _catLabel(ctrl.selectedCategory),
              ),
              _reviewDivider(),
              if (!widget.isMilk) ...[
                _reviewRow(
                  Icons.circle,
                  _condDot(ctrl.selectedCondition),
                  'Condition'.tr,
                  _condLabel(ctrl.selectedCondition),
                ),
              ],
              if (widget.isMilk) ...[
                _reviewDivider(),
                _reviewRow(
                  Icons.water_drop_outlined,
                  _kRed,
                  'Quantity'.tr,
                  '${ctrl.quantityController.text.trim()} ml',
                ),
                if (ctrl.donorBabyAgeController.text.trim().isNotEmpty) ...[
                  _reviewDivider(),
                  _reviewRow(
                    Icons.child_care_outlined,
                    _kRed,
                    'Baby\'s Age'.tr,
                    '${ctrl.donorBabyAgeController.text.trim()} months',
                  ),
                ],
                _reviewDivider(),
                _reviewRow(
                  Icons.volunteer_activism_outlined,
                  ctrl.isDonation ? _kGreen : _kSubLabel,
                  'Donation'.tr,
                  ctrl.isDonation ? 'Yes — Free'.tr : 'No'.tr,
                ),
              ],
              // Brand / Purchased On aren't part of the milk listing payload.
              if (!widget.isMilk) ...[
                _reviewDivider(),
                _reviewRow(
                  Icons.branding_watermark_outlined,
                  _kSubLabel,
                  'Brand'.tr,
                  ctrl.brandController.text.isNotEmpty
                      ? ctrl.brandController.text
                      : '—',
                ),
                _reviewDivider(),
                _reviewRow(
                  Icons.calendar_today_outlined,
                  _kSubLabel,
                  'Purchased On'.tr,
                  ctrl.purchasedOn != null
                      ? DateFormat('dd MMM yyyy').format(ctrl.purchasedOn!)
                      : '—',
                ),
              ],
              _reviewDivider(),
              _reviewRow(
                Icons.location_on_outlined,
                _kSubLabel,
                widget.isMilk ? 'Pin Code'.tr : 'Location'.tr,
                widget.isMilk
                    ? _pincodeCtrl.text
                    : '${ctrl.placeController.text} (${_pincodeCtrl.text})',
              ),
              _reviewDivider(),
              _reviewRow(
                Icons.attach_money_outlined,
                _kSubLabel,
                'Price'.tr,
                (widget.isMilk && ctrl.isDonation)
                    ? 'Free'.tr
                    : disc != null
                    ? '${AppCurrency.symbol}${formatMoney(price)} (${disc}% off)\nOriginal: ${AppCurrency.symbol}${formatMoney(origPrice ?? 0)}'
                    : '${AppCurrency.symbol}${formatMoney(price)}',
              ),
              if (ctrl.materials.isNotEmpty) ...[
                _reviewDivider(),
                _reviewRow(
                  Icons.texture_outlined,
                  _kSubLabel,
                  'Materials'.tr,
                  ctrl.materials.join(', '),
                ),
              ],
              if (ctrl.colors.isNotEmpty) ...[
                _reviewDivider(),
                _reviewRowColors('Colors'.tr, ctrl.colors),
              ],
              if (ctrl.descriptionController.text.isNotEmpty) ...[
                _reviewDivider(),
                _reviewRow(
                  Icons.description_outlined,
                  _kSubLabel,
                  'Description'.tr,
                  ctrl.descriptionController.text.length > 80
                      ? '${ctrl.descriptionController.text.substring(0, 80)}...'
                      : ctrl.descriptionController.text,
                ),
              ],
            ],
          ),
        ),

        SizedBox(height: 16.h),

        Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Color(0xFFBBF7D0)),
          ),
          child: Row(
            children: [
              Container(
                width: 32.w,
                height: 32.h,
                decoration: BoxDecoration(
                  color: Color(0xFFEFFBF3),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Color(0xFF22C55E), width: 1.2.w),
                ),
                child: Icon(
                  Icons.verified_user_outlined,
                  color: Color(0xFF22C55E),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your listing looks good!'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: _kLabel,
                      ),
                    ),
                    Text(
                      'Buyers will see all details clearly.'.tr,
                      style: TextStyle(fontSize: 12.sp, color: _kSubLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _reviewRow(
    IconData icon,
    Color iconColor,
    String label,
    String value,
  ) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
    child: Row(
      children: [
        Icon(icon, size: 16.sp, color: iconColor),
        SizedBox(width: 10.w),
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, color: _kSubLabel),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: _kLabel,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _reviewRowColors(String label, List<String> colors) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
    child: Row(
      children: [
        Icon(Icons.color_lens_outlined, size: 16.sp, color: _kSubLabel),
        SizedBox(width: 10.w),
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, color: _kSubLabel),
        ),
        Spacer(),
        Row(
          children: colors
              .take(4)
              .map(
                (c) => Container(
                  margin: EdgeInsets.only(left: 4.w),
                  width: 16.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: _parseColor(c),
                    shape: BoxShape.circle,
                    border: Border.all(color: _kBorder),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    ),
  );

  Color _parseColor(String name) {
    switch (name.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'pink':
        return Colors.pink;
      case 'white':
        return Colors.grey.shade200;
      case 'black':
        return Colors.black;
      case 'yellow':
        return Colors.yellow;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Widget _reviewDivider() =>
      Divider(height: 1.h, color: _kBorder, indent: 40.w);

  Widget _bottomBar(AddMarketplaceController ctrl) => Container(
    padding: EdgeInsets.fromLTRB(
      16.w,
      12.h,
      16.w,
      12.h + MediaQuery.of(context).padding.bottom,
    ),
    color: Colors.white,
    child: SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: ctrl.isLoading ? null : _next,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        child: ctrl.isLoading
            ? SizedBox(
                width: 22.w,
                height: 22.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2.w,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _stepNext[_step],
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Icon(Icons.arrow_forward_ios, size: 13.sp),
                ],
              ),
      ),
    ),
  );

  Widget _fieldLabel(String text) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: _kLabel,
      ),
    ),
  );

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    String? prefix,
    bool showCounter = false,
    int? maxLength,
    TextInputType? keyboardType,
    bool usePrefix = true,
    Widget? prefixIcon,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
  }) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    maxLength: maxLength,
    inputFormatters: inputFormatters,
    style: TextStyle(fontSize: 14.sp, color: _kLabel),
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _kHint, fontSize: 14.sp),
      filled: true,
      fillColor: Colors.white,
      prefixText: (usePrefix && prefix != null) ? prefix : null,
      prefixStyle: TextStyle(fontSize: 14.sp, color: _kLabel),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      counterText: showCounter ? null : '',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(color: _kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(color: _kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(color: _kRed, width: 1.5.w),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
    ),
  );

  Widget _dropdownField<T>({
    required T value,
    required List<T> items,
    required String Function(T) label,
    required void Function(T?) onChanged,
    IconData? leadingIcon,
    Color? iconColor,
    bool leadingDot = false,
    Color dotColor = _kGreen,
  }) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: _kBorder),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        icon: Icon(Icons.keyboard_arrow_down, color: _kSubLabel),
        style: TextStyle(fontSize: 14.sp, color: _kLabel),
        items: items
            .map(
              (item) => DropdownMenuItem<T>(
                value: item,
                child: Row(
                  children: [
                    if (leadingIcon != null) ...[
                      Icon(
                        leadingIcon,
                        color: iconColor ?? _kSubLabel,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                    ],
                    if (leadingDot && item == value) ...[
                      Container(
                        width: 10.w,
                        height: 10.h,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),
                    ],
                    Text(label(item)),
                  ],
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    ),
  );

  Widget _tagInputField({
    required List<String> tags,
    required TextEditingController inputCtrl,
    required FocusNode focusNode,
    required String hint,
    required VoidCallback onAdd,
    required void Function(String) onRemove,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Chips row
      if (tags.isNotEmpty)
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: tags
              .map(
                (t) => Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: _kRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: _kRed.withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: _kRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5.w),
                      GestureDetector(
                        onTap: () => onRemove(t),
                        child: Icon(
                          Icons.cancel,
                          size: 14.sp,
                          color: _kRed.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      if (tags.isNotEmpty) SizedBox(height: 8.h),
      // Text field with arrow button
      Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: _kBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: inputCtrl,
                focusNode: focusNode,
                style: TextStyle(fontSize: 13.sp, color: _kLabel),
                onSubmitted: (_) => onAdd(),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: _kSubLabel, fontSize: 13.sp),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 12.h,
                  ),
                  isDense: true,
                ),
              ),
            ),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 44.w,
                height: 44.h,
                decoration: BoxDecoration(
                  color: _kRed,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10.r),
                    bottomRight: Radius.circular(10.r),
                  ),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
