import 'package:app_links/app_links.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/MarketScreen/ProductDetailScreen.dart';
import 'package:mommilk_user/Screens/MarketScreen/SellerProfileScreen.dart';

/// Opens the product / seller screen when a shared link is tapped:
///   https://momsmilk.app/product/{id}
///   https://momsmilk.app/seller/{id}
class DeepLinkService {
  static Uri? _pending;
  static String? _lastHandled;
  static bool _started = false;

  /// Call once from main(), before runApp.
  static void init() {
    if (_started) return;
    _started = true;
    final links = AppLinks();
    // Link that launched the app from closed
    links.getInitialLink().then((u) {
      if (u != null) _onLink(u);
    });
    // Links tapped while the app is already running
    links.uriLinkStream.listen(_onLink);
  }

  /// `user` is a `late` global, so reading it throws until someone is logged in.
  static bool get _loggedIn {
    try {
      user;
      return true;
    } catch (_) {
      return false;
    }
  }

  static void _onLink(Uri uri) {
    final key = uri.toString();
    if (key == _lastHandled) return; // the launch link can arrive twice
    _lastHandled = key;
    _pending = uri;
    // App is running and the user is logged in: open straight away.
    // Otherwise it waits until the home screen calls consumePending().
    if (_loggedIn && Get.key.currentState != null) consumePending();
  }

  /// Opens the saved link, if there is one. Called when the home screen shows.
  static void consumePending() {
    final uri = _pending;
    if (uri == null) return;
    _pending = null;
    final target = _parse(uri);
    if (target == null) return;
    final (type, id) = target;
    if (type == 'product') {
      Get.to(() => ProductDetailsScreen(listingId: id));
    } else {
      Get.to(() => SellerProfileScreen(userId: id));
    }
  }

  /// /product/83 -> ('product', 83), /seller/46 -> ('seller', 46)
  static (String, int)? _parse(Uri uri) {
    final parts = uri.pathSegments;
    if (parts.length < 2) return null;
    final id = int.tryParse(parts[1]);
    if (id == null) return null;
    if (parts[0] == 'product' || parts[0] == 'seller') return (parts[0], id);
    return null;
  }
}
