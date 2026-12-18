import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

/// Builds and shares product / seller links via the phone's share sheet.
/// The links use the website domain; opening them inside the app is handled
/// by the deep link setup (AndroidManifest / iOS entitlements).
class ShareLinks {
  static const String baseUrl = 'https://momsmilk.app';

  static String product(int listingId) => '$baseUrl/product/$listingId';
  static String seller(int userId) => '$baseUrl/seller/$userId';

  static Future<void> shareProduct({
    required int listingId,
    required String title,
    required String price,
  }) => SharePlus.instance.share(
    ShareParams(
      text:
          '$title - $price\n${'See it on Momsmilk'.tr}: ${product(listingId)}',
    ),
  );

  static Future<void> shareSeller({
    required int userId,
    required String name,
  }) => SharePlus.instance.share(
    ShareParams(text: '$name ${'on Momsmilk'.tr}\n${seller(userId)}'),
  );
}
