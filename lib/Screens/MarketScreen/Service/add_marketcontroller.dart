import 'package:mommilk_user/Utils/Money.dart';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mommilk_user/Utils/ApiService.dart';
import 'package:mime/mime.dart';

// Client-side cap so an oversized photo is rejected with a clear message
// instead of hanging on a slow upload or failing with a raw server error.
const int _kMaxImageSizeBytes = 10 * 1024 * 1024; // 10MB

class AddMarketplaceController extends GetxController {
  bool isLoading = false;
  bool isUploadingImage = false;

  // ── Core controllers ──────────────────────────────────────────────────────
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final zipcodeController = TextEditingController();
  final placeController = TextEditingController();

  // ── Extra detail controllers ───────────────────────────────────────────────
  final originalPriceController = TextEditingController();
  final brandController = TextEditingController();
  final dimensionsController = TextEditingController();

  // ── Extra detail values ────────────────────────────────────────────────────
  DateTime? purchasedOn;
  List<String> materials = [];
  List<String> colors = [];
  List<String> boxContains = [];

  // ── Filters ───────────────────────────────────────────────────────────────
  String selectedCategory = "CRADLES";
  String selectedCondition = "NEW";

  // ── Milk listing ─────────────────────────────────────────────────────────
  // When true, this listing is a milk listing (category is locked to "MILK"
  // and the extra quantity/donation fields below apply).
  bool isMilk = false;
  final quantityController = TextEditingController(); // volume in ml
  // Donor's baby's age, in months, at the time of donation — backend field
  // `donorBabyAge` (an int, e.g. 4 = 4 months old).
  final donorBabyAgeController = TextEditingController();
  bool isDonation = false; // free donation — backend forces price to 0
  // Shows this listing in the Home tab's Featured Products section —
  // applies to both milk and regular baby-item listings.
  bool isFeatured = false;

  void setMilkMode(bool milk) {
    isMilk = milk;
    if (milk) selectedCategory = 'MILK';
    update();
  }

  void setIsDonation(bool value) {
    isDonation = value;
    if (value) {
      priceController.text = '0';
      originalPriceController.clear();
    }
    update();
  }

  void setIsFeatured(bool value) {
    isFeatured = value;
    update();
  }

  // ── Images ────────────────────────────────────────────────────────────────
  // imageUrls: populated by uploadImages() during step 0 photo picking.
  // createListing() uses these directly — no re-upload.
  List<String> imageUrls = [];
  List<File> selectedImages = [];

  // ── Derived helpers ───────────────────────────────────────────────────────

  int? get discountPercent {
    final op = parseMoney(originalPriceController.text);
    final p = parseMoney(priceController.text);
    if (op == null || p == null || op <= p) return null;
    return (((op - p) / op) * 100).round();
  }

  double? get savings {
    final op = parseMoney(originalPriceController.text);
    final p = parseMoney(priceController.text);
    if (op == null || p == null || op <= p) return null;
    return op - p;
  }

  String? get usedDuration {
    if (purchasedOn == null) return null;
    final months = (DateTime.now().difference(purchasedOn!).inDays / 30)
        .round();
    if (months == 0) return 'less than a month';
    if (months < 12) return '$months month${months == 1 ? '' : 's'}';
    final years = (months / 12).round();
    return '$years year${years == 1 ? '' : 's'}';
  }

  // ── Tag helpers ───────────────────────────────────────────────────────────

  void addMaterial(String val) {
    if (val.isNotEmpty && !materials.contains(val)) {
      materials = [...materials, val];
      update();
    }
  }

  void removeMaterial(String val) {
    materials = materials.where((e) => e != val).toList();
    update();
  }

  void addColor(String val) {
    if (val.isNotEmpty && !colors.contains(val)) {
      colors = [...colors, val];
      update();
    }
  }

  void removeColor(String val) {
    colors = colors.where((e) => e != val).toList();
    update();
  }

  void addBoxItem(String val) {
    if (val.isNotEmpty && !boxContains.contains(val)) {
      boxContains = [...boxContains, val];
      update();
    }
  }

  void removeBoxItem(String val) {
    boxContains = boxContains.where((e) => e != val).toList();
    update();
  }

  void setPurchasedOn(DateTime? date) {
    purchasedOn = date;
    update();
  }

  // ── Images ────────────────────────────────────────────────────────────────

  void setSelectedImages(List<File> files) {
    selectedImages = files;
    update();
  }

  // ── Upload images ─────────────────────────────────────────────────────────
  // Called after the user picks photos. Appends new URLs to imageUrls list.
  // createListing() reuses these — never re-uploads.
  Future<void> uploadImages(List<File> images) async {
    if (images.isEmpty) return;

    try {
      isUploadingImage = true;
      update();

      final token = await ApiService.getAuthToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/uploads/images'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // DEBUG LOGS
      log('========== IMAGE UPLOAD REQUEST ==========');
      log('URL: ${request.url}');
      log('METHOD: ${request.method}');
      log('TOKEN: $token');
      log('HEADERS: ${request.headers}');

      for (final image in images) {
        final mimeType = lookupMimeType(image.path);
        final sizeBytes = await image.length();

        log('IMAGE PATH: ${image.path}');
        log('IMAGE SIZE: $sizeBytes bytes');
        log('MIME TYPE: $mimeType');

        if (mimeType == null || !mimeType.startsWith('image/')) {
          Fluttertoast.showToast(msg: 'Invalid image skipped');
          continue;
        }

        if (sizeBytes > _kMaxImageSizeBytes) {
          Fluttertoast.showToast(
            msg:
                'Image too large (${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB) — max size is ${_kMaxImageSizeBytes ~/ (1024 * 1024)}MB. Skipped.',
          );
          continue;
        }

        final parts = mimeType.split('/');

        request.files.add(
          await http.MultipartFile.fromPath(
            'files',
            image.path,
            contentType: http.MediaType(parts[0], parts[1]),
          ),
        );
      }

      log('TOTAL FILES: ${request.files.length}');
      log('=========================================');

      if (request.files.isEmpty) {
        // Every picked image was rejected above (bad type / too large) —
        // nothing left to send.
        return;
      }

      final streamedResponse = await request.send();

      log('========== RAW RESPONSE ==========');
      log('STATUS CODE: ${streamedResponse.statusCode}');
      log('HEADERS: ${streamedResponse.headers}');
      log('=================================');

      final response = await http.Response.fromStream(streamedResponse);

      log('========== RESPONSE BODY ==========');
      log(response.body);
      log('===================================');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        if (data is List) {
          final newUrls = data.map<String>((e) => e['url'].toString()).toList();

          imageUrls = [...imageUrls, ...newUrls].take(8).toList();

          Fluttertoast.showToast(msg: 'Images uploaded successfully');
        } else {
          Fluttertoast.showToast(msg: 'Invalid upload response');
        }
      } else if (response.statusCode == 413) {
        Fluttertoast.showToast(
          msg: 'Image too large . Please choose a smaller photo.',
        );
      } else {
        Fluttertoast.showToast(msg: 'Upload failed (${response.statusCode})');
      }
    } catch (e, stackTrace) {
      log('========== UPLOAD ERROR ==========');
      log('ERROR: $e');
      log('STACKTRACE: $stackTrace');
      log('==================================');

      Fluttertoast.showToast(msg: 'Upload error: $e');
    } finally {
      isUploadingImage = false;
      update();
    }
  }

  // ── Create listing ────────────────────────────────────────────────────────
  // Uses imageUrls already populated in step 0. Does NOT re-upload.
  Future<void> createListing() async {
    log('===== CREATE LISTING CALLED =====');

    try {
      if (imageUrls.isEmpty) {
        Fluttertoast.showToast(
          msg: 'Please add at least one photo before posting',
        );
        return;
      }

      if (imageUrls.length > 8) {
        Fluttertoast.showToast(
          msg:
              'Too many images — only up to 8 photos are allowed. Please remove some and try again.',
        );
        return;
      }

      isLoading = true;
      update();

      // Build images payload — index 0 is primary
      final imagesPayload = imageUrls
          .asMap()
          .entries
          .map(
            (e) => {
              'url': e.value,
              'isPrimary': e.key == 0,
              'sortOrder': e.key,
            },
          )
          .toList();

      final priceInt = moneyPayload(parseMoney(priceController.text) ?? 0);
      final parsedOrigin = parseMoney(originalPriceController.text);
      final originPriceInt = parsedOrigin == null
          ? null
          : moneyPayload(parsedOrigin);
      final quantityInt = int.tryParse(quantityController.text.trim());
      final donorBabyAgeInt = int.tryParse(donorBabyAgeController.text.trim());

      // Milk listings send ONLY the fields the milk payload needs — no
      // placeName / originPrice / purchasedOn / brand / materials / colors /
      // dimensions / boxContains, matching the milk listing spec exactly.
      final Map<String, dynamic> body = isMilk
          ? {
              'title': titleController.text.trim(),
              'description': descriptionController.text.trim(),
              // Backend forces price to 0 for isDonation:true regardless of
              // what we send, but we send 0 anyway to match local state.
              'price': isDonation ? 0 : priceInt,
              'category': 'MILK',
              'condition': selectedCondition,
              'zipcode': zipcodeController.text.trim(),
              if (quantityInt != null) 'quantity': quantityInt,
              if (donorBabyAgeInt != null) 'donorBabyAge': donorBabyAgeInt,
              'isDonation': isDonation,
              'isFeatured': isFeatured,
              'images': imagesPayload,
            }
          : {
              'title': titleController.text.trim(),
              'description': descriptionController.text.trim(),
              'price': priceInt,
              'category': selectedCategory,
              'condition': selectedCondition,
              'zipcode': zipcodeController.text.trim(),
              'placeName': placeController.text.trim(),
              if (originPriceInt != null) 'originPrice': originPriceInt,
              if (purchasedOn != null)
                'purchasedOn': purchasedOn!.toUtc().toIso8601String(),
              if (brandController.text.trim().isNotEmpty)
                'brand': brandController.text.trim(),
              if (materials.isNotEmpty) 'materials': materials,
              if (colors.isNotEmpty) 'colors': colors,
              if (dimensionsController.text.trim().isNotEmpty)
                'dimensions': dimensionsController.text.trim(),
              if (boxContains.isNotEmpty) 'boxContains': boxContains,
              'isFeatured': isFeatured,
              'images': imagesPayload,
            };

      log('CREATE LISTING BODY: ${jsonEncode(body)}');

      await ApiService.request(
        endpoint: '/marketplace/listings',
        method: Api.POST,
        body: body,
        onSuccess: (response) {
          log('CREATE SUCCESS: ${response.data}');
          Fluttertoast.showToast(
            msg: response.data['message'] ?? 'Listing created successfully',
          );
          clearFields();
          Get.back(result: true);
        },
        onServerError: (code, msg) {
          log('SERVER ERROR $code: $msg');
          Fluttertoast.showToast(msg: 'Error: $msg');
        },
        onError: (error) {
          log('CREATE ERROR: $error');
          Fluttertoast.showToast(msg: error.toString());
        },
      );
    } catch (e) {
      log('CREATE LISTING EXCEPTION: $e');
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  // ── Clear all fields ──────────────────────────────────────────────────────

  void clearFields() {
    titleController.clear();
    descriptionController.clear();
    priceController.clear();
    zipcodeController.clear();
    placeController.clear();
    originalPriceController.clear();
    brandController.clear();
    dimensionsController.clear();
    purchasedOn = null;
    materials = [];
    colors = [];
    boxContains = [];
    selectedCategory = isMilk ? 'MILK' : 'CRADLES';
    selectedCondition = 'NEW';
    imageUrls.clear();
    selectedImages.clear();
    quantityController.clear();
    donorBabyAgeController.clear();
    isDonation = false;
    isFeatured = false;
    update();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    zipcodeController.dispose();
    placeController.dispose();
    originalPriceController.dispose();
    brandController.dispose();
    dimensionsController.dispose();
    quantityController.dispose();
    donorBabyAgeController.dispose();
    super.onClose();
  }
}
