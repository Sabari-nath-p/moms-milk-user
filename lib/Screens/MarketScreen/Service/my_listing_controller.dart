import 'package:mommilk_user/Utils/Money.dart';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:mommilk_user/Utils/ApiService.dart';

class MyListingsController extends GetxController {
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isUpdating = false;
  bool isUploadingImages = false;

  List<dynamic> listings = [];

  /// True when the last listings fetch failed.
  bool hasError = false;

  /// Selected tab: "ACTIVE" (everything not sold) or "SOLD".
  String statusFilter = "ALL"; // active + sold together

  /// Local search over title and description.
  String searchQuery = "";

  /// Selected category chip: "ALL" or a category such as "TOYS".
  String categoryFilter = "ALL";

  /// Listing ids that have a request in progress.
  final Set<int> busyIds = {};

  int get soldCount => listings.where((e) => e["status"] == "SOLD").length;
  int get activeCount => listings.length - soldCount;

  /// Categories that appear in the user's listings, most used first.
  List<String> get categories {
    final counts = <String, int>{};
    for (final e in listings) {
      final c = (e["category"] ?? "").toString();
      if (c.isNotEmpty) counts[c] = (counts[c] ?? 0) + 1;
    }
    return counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  }

  /// The chosen category, or "ALL" if no listing has it any more.
  String get activeCategory =>
      categories.contains(categoryFilter) ? categoryFilter : "ALL";

  List<dynamic> get filteredListings {
    final query = searchQuery.trim().toLowerCase();
    final category = activeCategory;
    return listings.where((e) {
      final isSold = e["status"] == "SOLD";
      if (statusFilter == "SOLD" && !isSold) return false;
      if (statusFilter == "ACTIVE" && isSold) return false;
      if (category != "ALL" && e["category"] != category) return false;
      if (query.isEmpty) return true;
      return (e["title"] ?? "").toString().toLowerCase().contains(query) ||
          (e["description"] ?? "").toString().toLowerCase().contains(query);
    }).toList();
  }

  void setStatusFilter(String value) {
    statusFilter = value;
    update();
  }

  void setCategoryFilter(String value) {
    categoryFilter = value;
    update();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    update();
  }

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final zipcodeController = TextEditingController();
  final placeController = TextEditingController();
  final quantityController = TextEditingController(); // milk volume in ml

  String selectedCategory = "CRADLES";
  String selectedCondition = "NEW";
  bool isDonation = false; // milk-only — backend forces price to 0

  bool get isMilk => selectedCategory == 'MILK';

  void setIsDonation(bool value) {
    isDonation = value;
    if (value) priceController.text = '0';
    update();
  }

  /// All images (existing + newly uploaded)
  List<dynamic> editImages = [];

  @override
  void onInit() {
    refreshAll();
    super.onInit();
  }

  Future<void> refreshAll() => fetchMyListings();

  // ── FETCH MY LISTINGS ────────────────────────────────────────────────────
  // Loads every page, so the Active / Sold tab counts cover all listings.
  Future<void> fetchMyListings() async {
    try {
      isLoading = true;
      hasError = false;
      update();

      final List<dynamic> allListings = [];
      int page = 1;
      int totalPages = 1;
      bool isPageLoaded = false;

      do {
        isPageLoaded = false;
        await ApiService.request(
          endpoint: "/marketplace/my-listings?page=$page&limit=20",
          method: Api.GET,
          onSuccess: (response) {
            final data = response.data;
            allListings.addAll(data["data"] ?? []);
            totalPages = data["pagination"]?["totalPages"] ?? 1;
            isPageLoaded = true;
          },
          onError: (error) => Fluttertoast.showToast(msg: error.toString()),
        );
        page++;
      } while (isPageLoaded && page <= totalPages);

      // Keep the previous list on screen if any page failed.
      if (isPageLoaded) {
        listings = allListings;
      } else {
        hasError = true;
      }
    } catch (e) {
      hasError = true;
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  // ── UPDATE STATUS (SOLD / ACTIVE) ────────────────────────────────────────
  Future<void> updateListingStatus(int id, String status) async {
    if (!busyIds.add(id)) return;
    update();
    try {
      await ApiService.request(
        endpoint: "/marketplace/listings/$id/status",
        method: Api.PATCH,
        body: {"status": status},
        onSuccess: (response) {
          final index = listings.indexWhere((e) => e["id"] == id);
          if (index != -1) {
            listings[index] = {
              ...(listings[index] as Map<String, dynamic>),
              "status": status,
            };
          }
          Fluttertoast.showToast(msg: "Listing updated successfully".tr);
        },
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      busyIds.remove(id);
      update();
    }
  }

  // ── GET SINGLE LISTING ───────────────────────────────────────────────────
  Future<void> getListingById(int id) async {
    try {
      isLoading = true;
      update();

      await ApiService.request(
        endpoint: "/marketplace/listings/$id",
        method: Api.GET,
        onSuccess: (response) {
          final data = response.data;
          titleController.text = data["title"] ?? "";
          descriptionController.text = data["description"] ?? "";
          priceController.text = moneyPayload(
            parseMoney(data["price"]) ?? 0,
          ).toString();
          zipcodeController.text = data["zipcode"] ?? "";
          placeController.text = data["placeName"] ?? "";
          selectedCategory = data["category"] ?? "CRADLES";
          selectedCondition = data["condition"] ?? "NEW";
          final quantity = data["quantity"];
          quantityController.text = quantity == null ? "" : quantity.toString();
          isDonation = data["isDonation"] == true;
          editImages = List<dynamic>.from(data["images"] ?? []);
          update();
        },
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  // ── UPLOAD EDIT IMAGES ───────────────────────────────────────────────────
  Future<void> uploadEditImages(List<File> images) async {
    try {
      isUploadingImages = true;
      update();

      final token = await ApiService.getAuthToken();

      var request = http.MultipartRequest(
        "POST",
        Uri.parse("${ApiService.baseUrl}/uploads/images"),
      );

      request.headers.addAll({
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      for (File image in images) {
        try {
          final mimeType = lookupMimeType(image.path);
          if (mimeType == null || !mimeType.startsWith("image/")) continue;
          final mimeSplit = mimeType.split("/");
          request.files.add(
            await http.MultipartFile.fromPath(
              "files",
              image.path,
              contentType: MediaType(mimeSplit[0], mimeSplit[1]),
            ),
          );
        } catch (e) {
          log("FILE ERROR => $e");
        }
      }

      if (request.files.isEmpty) {
        Fluttertoast.showToast(msg: "No valid images selected");
        return;
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          for (var item in decoded) {
            if (item is String) {
              editImages.add({"url": item, "isNew": true});
            } else if (item is Map<String, dynamic>) {
              editImages.add({
                "id": item["id"],
                "url": item["url"] ?? "",
                "isPrimary": item["isPrimary"] ?? false,
                "sortOrder": item["sortOrder"] ?? 0,
                "isNew": true,
              });
            }
          }
        }
        update();
        Fluttertoast.showToast(msg: "Images uploaded successfully");
      } else {
        Fluttertoast.showToast(msg: "Upload failed (${response.statusCode})");
      }
    } catch (e) {
      log("UPLOAD ERROR => $e");
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isUploadingImages = false;
      update();
    }
  }

  // ── REMOVE IMAGE ─────────────────────────────────────────────────────────
  void removeImage(int index) {
    if (index >= 0 && index < editImages.length) {
      editImages.removeAt(index);
      update();
    }
  }

  // ── UPDATE LISTING ───────────────────────────────────────────────────────
  Future<void> updateListing(int id) async {
    // FIX #2505: Validate at least one image before saving
    final validImages = editImages
        .where((img) => (img["url"]?.toString() ?? "").trim().isNotEmpty)
        .toList();

    if (validImages.isEmpty) {
      // Show error snackbar — do NOT proceed
      Get.snackbar(
        'Image Required',
        'Please add at least one photo before saving.',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        icon: const Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white,
        ),
      );
      return; // STOP — do not call API
    }

    // Validate other required fields
    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Item name is required.',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    // Donation milk listings skip price validation — backend forces price
    // to 0 regardless of what's sent.
    if (!(isMilk && isDonation) &&
        (priceController.text.trim().isEmpty ||
            parseMoney(priceController.text) == null)) {
      Get.snackbar(
        'Error',
        'Enter a valid price.',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Description is required.',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (zipcodeController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Zipcode is required.',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    // Milk listings send only "zipcode" — no separate place name field.
    if (!isMilk && placeController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Place name is required.',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (isMilk &&
        (quantityController.text.trim().isEmpty ||
            int.tryParse(quantityController.text.trim()) == null)) {
      Get.snackbar(
        'Error',
        'Enter a valid quantity (ml).',
        backgroundColor: const Color(0xFFE8453C),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isUpdating = true;
      update();

      // Build image payload — first image is primary
      final imagePayload = validImages
          .asMap()
          .entries
          .map(
            (e) => {
              "url": e.value["url"].toString(),
              "isPrimary": e.key == 0,
              "sortOrder": e.key,
            },
          )
          .toList();

      final priceInt = moneyPayload(parseMoney(priceController.text) ?? 0);
      final quantityInt = int.tryParse(quantityController.text.trim());

      // Milk listings send ONLY the fields the milk payload needs — no
      // placeName, matching the create-listing milk flow.
      final Map<String, dynamic> body = isMilk
          ? {
              "title": titleController.text.trim(),
              "description": descriptionController.text.trim(),
              // Backend forces price to 0 for isDonation:true regardless of
              // what we send, but we send 0 anyway to match local state.
              "price": isDonation ? 0 : priceInt,
              "category": "MILK",
              "condition": selectedCondition,
              "zipcode": zipcodeController.text.trim(),
              if (quantityInt != null) "quantity": quantityInt,
              "isDonation": isDonation,
              "images": imagePayload,
            }
          : {
              "title": titleController.text.trim(),
              "description": descriptionController.text.trim(),
              "price": priceInt,
              "category": selectedCategory,
              "condition": selectedCondition,
              "zipcode": zipcodeController.text.trim(),
              "placeName": placeController.text.trim(),
              "images": imagePayload,
            };

      log("UPDATE REQUEST => ${jsonEncode(body)}");

      await ApiService.request(
        endpoint: "/marketplace/listings/$id",
        method: Api.PATCH,
        body: body,
        onSuccess: (response) async {
          log("UPDATE RESPONSE => ${response.data}");
          Fluttertoast.showToast(msg: "Listing updated successfully");
          await fetchMyListings();
          Get.back();
        },
        onError: (error) {
          log("UPDATE ERROR => $error");
          Fluttertoast.showToast(msg: error.toString());
        },
      );
    } catch (e) {
      log("UPDATE EXCEPTION => $e");
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isUpdating = false;
      update();
    }
  }

  // ── DELETE LISTING ───────────────────────────────────────────────────────
  Future<void> deleteListing(int id) async {
    if (!busyIds.add(id)) return;
    update();
    try {
      await ApiService.request(
        endpoint: "/marketplace/listings/$id",
        method: Api.DELETE,
        onSuccess: (response) {
          listings.removeWhere((e) => e["id"] == id);
          Fluttertoast.showToast(msg: "Listing deleted successfully".tr);
        },
        onError: (error) => Fluttertoast.showToast(msg: error.toString()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      busyIds.remove(id);
      update();
    }
  }

  // ── OPEN FOR EDIT ────────────────────────────────────────────────────────
  Future<void> prepareEdit(int id) async {
    if (!busyIds.add(id)) return;
    update();
    try {
      await getListingById(id);
    } finally {
      busyIds.remove(id);
      update();
    }
  }

  // ── CLEAR EDIT FIELDS ────────────────────────────────────────────────────
  void clearEditFields() {
    titleController.clear();
    descriptionController.clear();
    priceController.clear();
    zipcodeController.clear();
    placeController.clear();
    quantityController.clear();
    selectedCategory = "CRADLES";
    selectedCondition = "NEW";
    isDonation = false;
    editImages.clear();
    update();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
    zipcodeController.dispose();
    placeController.dispose();
    super.onClose();
  }
}
