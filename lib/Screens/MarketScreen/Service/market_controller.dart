import 'dart:developer';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Models/BannerModel.dart';
import 'package:mommilk_user/Models/MarketListingModel.dart';
import 'package:mommilk_user/Models/MarketPlaceDetailModel.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';
import 'package:mommilk_user/Utils/ApiService.dart';

class MarketController extends GetxController {
  bool isLoading = false;
  bool isLoadingMore = false;
  int currentPage = 1;
  int totalPages = 1;
  bool hasNextPage = false;
  String search = "";
  String selectedCategory = "";
  String selectedCondition = "";
  int minPrice = 0;
  int maxPrice = 0;
  double maxDistance = 0;

  // Sort is applied CLIENT-SIDE — backend returns 0 items when sort params sent
  String sortBy = "";

  // Ad banners for the Marketplace screen (GET /banners?placement=MARKETPLACE)
  List<BannerModel> banners = [];
  bool isBannersLoading = false;

  MarketplaceDetailsModel? marketplaceDetails;
  bool isDetailsLoading = false;

  // "Buy" / "Contact" tap on a listing — no cart/checkout, this just starts
  // (or resumes) a chat session with the listing owner, seeded by the
  // backend with a message referencing the listing.
  bool isInitiatingChat = false;

  // Raw listings from API
  List<MarketplaceListing> _rawListings = [];

  // Featured listings (isFeatured=true) — kept separate from the main
  // listings/pagination above so the Home tab's "Featured Products" section
  // (which shares this same controller instance with the Market tab) can
  // fetch and hold its own list without disturbing the Market tab's browse
  // results.
  List<MarketplaceListing> featuredListings = [];
  bool isLoadingFeatured = false;

  // Sorted view — what the UI reads via controller.listings
  List<MarketplaceListing> get listings => _sortedListings();

  List<MarketplaceListing> _sortedListings() {
    final list = List<MarketplaceListing>.from(_rawListings);

    // when distance filter active, sort nearest first
    if (maxDistance > 0 && sortBy.isEmpty) {
      list.sort((a, b) {
        final da = a.distanceKm ?? double.infinity;
        final db = b.distanceKm ?? double.infinity;
        return da.compareTo(db);
      });
      return list;
    }
    switch (sortBy) {
      case 'price_asc':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }
    return list;
  }

  Future<void> fetchMarketplaceListings({
    String searchText = "",
    String category = "",
    String condition = "",
    int minPriceVal = 0,
    int maxPriceVal = 0,
    double maxDistanceVal = 0,
    String sortByVal = "",
    int page = 1,
    int limit = 20,
    bool isRefresh = false,
  }) async {
    try {
      if (page == 1) {
        isLoading = true;
      } else {
        isLoadingMore = true;
      }
      update();

      // Only clear immediately on an explicit pull-to-refresh — otherwise
      // keep showing the previous results while this fetch is in flight so
      // switching tabs/filters doesn't flash a blank spinner before landing
      // on the (often identical) results. onSuccess below fully replaces
      // _rawListings for page 1 regardless.
      if (isRefresh) {
        _rawListings = [];
      }

      search = searchText;
      selectedCategory = category;
      selectedCondition = condition;
      minPrice = minPriceVal;
      maxPrice = maxPriceVal;
      maxDistance = maxDistanceVal;
      sortBy = sortByVal;

      final queryParams = <String, String>{
        "page": page.toString(),
        "limit": limit.toString(),
      };

      if (searchText.isNotEmpty) queryParams["search"] = searchText;
      if (category.isNotEmpty) queryParams["category"] = category;
      if (condition.isNotEmpty) queryParams["condition"] = condition;
      if (minPriceVal > 0) queryParams["minPrice"] = minPriceVal.toString();
      if (maxPriceVal > 0) queryParams["maxPrice"] = maxPriceVal.toString();
      if (maxDistanceVal > 0) {
        queryParams["radiusKm"] = maxDistanceVal.toStringAsFixed(0);
      }

      // ⚠️ Sort NOT sent to backend — handled client-side in _sortedListings()
      // Send zipcode so backend can calculate distanceKm per listing.
      // If user has no zipcode, fetch without it (items still load, just no distance).
      final zipcode = (user.zipcode ?? '').trim();
      final endpoint = zipcode.isNotEmpty
          ? "/marketplace/listings?zipcode=$zipcode&${Uri(queryParameters: queryParams).query}"
          : "/marketplace/listings?${Uri(queryParameters: queryParams).query}";
      print("======= ENDPOINT: $endpoint =======");

      await ApiService.request(
        endpoint: endpoint,
        method: Api.GET,
        requiresAuth: true,
        onSuccess: (response) {
          print("======= MARKET API SUCCESS =======");
          try {
            final jsonData = response.data;
            final List<dynamic> data = jsonData["data"] ?? [];
            print("======= DATA LENGTH: ${data.length} =======");

            final fetchedListings = data
                .map((e) => MarketplaceListing.fromJson(e))
                .toList();

            if (page == 1) {
              _rawListings = fetchedListings;
            } else {
              _rawListings.addAll(fetchedListings);
            }

            final pagination = PaginationModel.fromJson(
              jsonData["pagination"] ?? {},
            );
            currentPage = pagination.currentPage;
            totalPages = pagination.totalPages;
            hasNextPage = pagination.hasNextPage;

            print(
              "======= RAW: ${_rawListings.length} | SORTED: ${listings.length} =======",
            );
          } catch (e, st) {
            print("======= PARSE ERROR: $e =======");
            print("$st");
          }
        },
        onServerError: (status, message) {
          print("======= SERVER ERROR $status: $message =======");
        },
        onError: (error) {
          print("======= MARKET ERROR: $error =======");
        },
      );
    } catch (e, st) {
      print("======= FETCH ERROR: $e =======");
      print("$st");
    } finally {
      isLoading = false;
      isLoadingMore = false;
      update();
      print("======= FETCH FINISHED =======");
    }
  }

  /// Apply sort instantly without re-fetching
  void applySort(String newSortBy) {
    sortBy = newSortBy;
    update();
  }

  /// Featured products: the user's own zipcode comes first. If that area has
  /// fewer than [limit] featured listings, the rest is filled with featured
  /// listings from anywhere else (no duplicates).
  Future<void> fetchFeaturedListings({int page = 1, int limit = 4}) async {
    try {
      isLoadingFeatured = true;
      update();

      final zipcode = (user.zipcode ?? '').trim();
      final result = <MarketplaceListing>[];

      if (zipcode.isNotEmpty) {
        result.addAll(
          await _requestFeatured(page: page, limit: limit, zipcode: zipcode),
        );
      }

      if (result.length < limit) {
        // Ask for extra so duplicates of the local ones can be dropped.
        final others = await _requestFeatured(
          page: 1,
          limit: limit + result.length,
        );
        final seen = result.map((e) => e.id).toSet();
        for (final item in others) {
          if (result.length >= limit) break;
          if (seen.add(item.id)) result.add(item);
        }
      }

      featuredListings = result;
    } catch (e, st) {
      log("FEATURED FETCH ERROR: $e\n$st");
    } finally {
      isLoadingFeatured = false;
      update();
    }
  }

  Future<List<MarketplaceListing>> _requestFeatured({
    required int page,
    required int limit,
    String? zipcode,
  }) async {
    var items = <MarketplaceListing>[];
    final queryParams = <String, String>{
      "isFeatured": "true",
      "page": page.toString(),
      "limit": limit.toString(),
      if (zipcode != null && zipcode.isNotEmpty) "zipcode": zipcode,
    };
    await ApiService.request(
      endpoint:
          "/marketplace/listings?${Uri(queryParameters: queryParams).query}",
      method: Api.GET,
      requiresAuth: true,
      onSuccess: (response) {
        try {
          final List<dynamic> data = response.data["data"] ?? [];
          items = data.map((e) => MarketplaceListing.fromJson(e)).toList();
        } catch (e, st) {
          log("FEATURED PARSE ERROR: $e\n$st");
        }
      },
      onServerError: (status, message) {
        log("FEATURED SERVER ERROR $status: $message");
      },
      onError: (error) {
        log("FEATURED ERROR: $error");
      },
    );
    return items;
  }

  /// Active MARKETPLACE ad banners, filtered by the signed-in user's type.
  Future<void> fetchBanners() async {
    try {
      isBannersLoading = true;
      update();

      final query = <String, String>{
        'placement': 'MARKETPLACE',
        'limit': '10',
        'track': 'true',
      };
      try {
        final type = user.userType;
        if (type != null && type.isNotEmpty) query['userType'] = type;
      } catch (_) {
        // `user` not initialised yet — fetch without the audience filter.
      }

      await ApiService.request(
        endpoint: "/banners?${Uri(queryParameters: query).query}",
        method: Api.GET,
        requiresAuth: true,
        onSuccess: (response) {
          try {
            final d = response.data;
            dynamic list = d;
            if (d is Map<String, dynamic>) {
              list = d['data'] ?? d['banners'] ?? d['items'];
              if (list is Map<String, dynamic>) {
                list = list['banners'] ?? list['items'] ?? list['data'];
              }
            }
            banners =
                (list is List ? list : [])
                    .whereType<Map>()
                    .map(
                      (e) => BannerModel.fromJson(Map<String, dynamic>.from(e)),
                    )
                    .where((b) => b.imageUrl.isNotEmpty || b.title.isNotEmpty)
                    .toList()
                  ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          } catch (e, st) {
            log("BANNER PARSE ERROR: $e\n$st");
          }
        },
        onServerError: (status, message) {
          log("BANNER SERVER ERROR $status: $message");
        },
        onError: (error) {
          log("BANNER ERROR: $error");
        },
      );
    } catch (e, st) {
      log("BANNER FETCH ERROR: $e\n$st");
    } finally {
      isBannersLoading = false;
      update();
    }
  }

  /// Vendor (shop) products come from `/ecom/products/{id}`, everything else
  /// from `/marketplace/listings/{id}`. When the caller doesn't know whether
  /// it is a vendor product (banners, seller profile), the marketplace
  /// response says so and the shop product is then loaded instead.
  Future<void> fetchMarketplaceDetails(
    int listingId, {
    bool isVendor = false,
  }) async {
    print("======= FETCH DETAIL: $listingId (vendor: $isVendor) =======");
    try {
      isDetailsLoading = true;
      update();

      if (isVendor) {
        // Added by a vendor: the shop product endpoint.
        await _fetchVendorProductDetails(listingId);
      } else if (await _fetchListingDetails(listingId)) {
        // The listing turned out to be a vendor product (the caller didn't
        // know): load it from the shop endpoint. Everything else stays on
        // /marketplace/listings/{id}.
        await _fetchVendorProductDetails(listingId);
      }
    } catch (e, st) {
      print("======= DETAIL FETCH ERROR: $e =======");
      print("$st");
    } finally {
      isDetailsLoading = false;
      update();
    }
  }

  /// Loads `/ecom/products/{id}`. Keeps whatever is already shown if it fails.
  Future<void> _fetchVendorProductDetails(int productId) async {
    await ApiService.request(
      endpoint: "/ecom/products/$productId",
      method: Api.GET,
      requiresAuth: false,
      onSuccess: (response) {
        try {
          final jsonData = response.data;
          final data = jsonData is Map && jsonData["data"] is Map
              ? jsonData["data"]
              : jsonData;
          if (data is Map) {
            marketplaceDetails = MarketplaceDetailsModel.fromEcomProduct(
              Map<String, dynamic>.from(data),
            );
            print(
              "======= VENDOR DETAIL LOADED: ${marketplaceDetails?.title} =======",
            );
          }
        } catch (e, st) {
          print("======= VENDOR DETAIL PARSE ERROR: $e =======");
          print("$st");
        }
      },
      onServerError: (status, message) {
        print("======= VENDOR DETAIL SERVER ERROR $status: $message =======");
      },
      onError: (error) {
        print("======= VENDOR DETAIL ERROR: $error =======");
      },
    );
  }

  /// Loads `/marketplace/listings/{id}`. Returns true when the result is a
  /// vendor listing, which the caller then replaces with the shop product.
  Future<bool> _fetchListingDetails(int listingId) async {
    var isVendorListing = false;
    print("======= FETCH DETAIL: $listingId =======");
    await ApiService.request(
      endpoint: "/marketplace/listings/$listingId",
      method: Api.GET,
      requiresAuth: true,
      onSuccess: (response) {
        try {
          final jsonData = response.data;
          final Map<String, dynamic>? data =
              (jsonData is Map<String, dynamic> && jsonData.containsKey("data"))
              ? jsonData["data"]
              : (jsonData is Map<String, dynamic> ? jsonData : null);

          if (data == null) {
            marketplaceDetails = null;
            return;
          }
          marketplaceDetails = MarketplaceDetailsModel.fromJson(data);
          isVendorListing = marketplaceDetails?.isVendor == true;
          print("======= DETAIL LOADED: ${marketplaceDetails?.title} =======");
        } catch (e, st) {
          print("======= DETAIL PARSE ERROR: $e =======");
          print("$st");
        }
      },
      onServerError: (status, message) {
        print("======= DETAIL SERVER ERROR $status: $message =======");
      },
      onError: (error) {
        print("======= DETAIL ERROR: $error =======");
      },
    );
    return isVendorListing;
  }

  /// "Buy" / "Contact" tap on a listing (card, or the detail screen's
  /// "Chat With Seller" button). No cart/checkout — the backend creates
  /// (or reuses) a chat session with the listing owner and seeds it with a
  /// message referencing this listing, then hands back the sessionId.
  /// On success we jump straight into that chat via
  /// [Chatcontroller.OpenChatUser]'s `session` shortcut, skipping its own
  /// session-lookup call.
  Future<void> initiatePurchaseChat({
    required int listingId,
    required int sellerId,
    required String sellerName,
  }) async {
    if (isInitiatingChat) return;
    log('===== INITIATE PURCHASE CHAT: listing $listingId =====');
    try {
      isInitiatingChat = true;
      update();

      await ApiService.request(
        endpoint: '/marketplace/listings/$listingId/buy',
        method: Api.POST,
        onSuccess: (response) {
          final data = response.data;
          final rawSessionId = data is Map ? data['sessionId'] : null;
          final sessionId = rawSessionId is int
              ? rawSessionId
              : int.tryParse(rawSessionId?.toString() ?? '');
          if (sessionId == null) {
            Fluttertoast.showToast(
              msg: 'Could not start chat — please try again',
            );
            return;
          }
          final chat = Get.isRegistered<Chatcontroller>()
              ? Get.find<Chatcontroller>()
              : Get.put(Chatcontroller());
          chat.OpenChatUser(
            userID: sellerId,
            session: sessionId,
            isDonar: false,
            userName: sellerName,
          );
        },
        onServerError: (code, msg) {
          log('BUY SERVER ERROR $code: $msg');
          Fluttertoast.showToast(msg: msg);
        },
        onError: (error) {
          log('BUY ERROR: $error');
          Fluttertoast.showToast(msg: error.toString());
        },
      );
    } catch (e, st) {
      log('BUY EXCEPTION: $e');
      log('$st');
    } finally {
      isInitiatingChat = false;
      update();
    }
  }

  void clearMarketplaceDetails() {
    marketplaceDetails = null;
    update();
  }

  Future<void> loadMore() async {
    if (hasNextPage && !isLoadingMore) {
      await fetchMarketplaceListings(
        searchText: search,
        category: selectedCategory,
        condition: selectedCondition,
        minPriceVal: minPrice,
        maxPriceVal: maxPrice,
        maxDistanceVal: maxDistance,
        sortByVal: sortBy,
        page: currentPage + 1,
      );
    }
  }

  Future<void> refreshMarketplace() async {
    await fetchMarketplaceListings(
      searchText: search,
      category: selectedCategory,
      condition: selectedCondition,
      minPriceVal: minPrice,
      maxPriceVal: maxPrice,
      maxDistanceVal: maxDistance,
      sortByVal: sortBy,
      page: 1,
      isRefresh: true,
    );
  }
}
