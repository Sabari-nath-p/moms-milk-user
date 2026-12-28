import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Utils/Countries.dart';

// Prices can have cents (e.g. 12.50). Whole amounts stay clean (1,000).

/// Reads a price from JSON. Backends often send decimals as strings.
double? parseMoney(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim());
}

/// 1000 -> "1,000", 12.5 -> "12.50", 0.5 -> "0.50"
String formatMoney(num n) {
  final cents = (n * 100).round();
  final whole = cents ~/ 100;
  final frac = cents % 100;
  final digits = whole.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return frac == 0 ? digits : '$digits.${frac.toString().padLeft(2, '0')}';
}

/// Value to send to the API: int when whole, otherwise a 2-decimal number.
num moneyPayload(double v) {
  final r = (v * 100).round() / 100;
  return r == r.roundToDouble() ? r.round() : r;
}

/// Allows digits and one "." with at most 2 decimals.
final List<TextInputFormatter> moneyInputFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
];

/// Currency symbol for the add / edit forms and My Listings.
///
/// It follows the country the user chose when creating the profile (the phone
/// country code in `user.phone`): Qatar -> "QR", India -> "₹", United States
/// -> "$". Listings seen in the marketplace keep the currency they were
/// listed in (that comes from the backend, per listing).
class AppCurrency {
  static Country? get _current {
    try {
      return Country.fromPhone(user.phone);
    } catch (_) {
      return null; // `user` is not set yet (not logged in)
    }
  }

  /// "QR", "₹", "$" … or "" if the country is unknown.
  static String get symbol => _current?.symbol ?? '';

  /// ISO code such as "QAR", or "" if unknown.
  static String get code => _current?.currency ?? '';

  /// Text before an input: "QR " (nothing if the symbol is not known).
  static String get prefix => symbol.isEmpty ? '' : '$symbol ';

  /// Replaces a hardcoded "$" in a (translated) sentence with the symbol.
  static String localize(String text) => text.replaceAll('\$', symbol);
}

/// Things that depend on the country the user signed up with.
class AppRegion {
  static Country? get country {
    try {
      return Country.fromPhone(user.phone);
    } catch (_) {
      return null; // `user` is not set yet
    }
  }

  /// US users see ounces first; everyone else millilitres.
  static bool get usesOunces => country?.iso == 'US';

  static ZipRule? get zipRule => country?.zipRule;

  /// Keyboard for a zip code field of the user's country.
  static TextInputType get zipKeyboard =>
      (zipRule?.numeric ?? false) ? TextInputType.number : TextInputType.text;

  /// Limits what can be typed in a zip code field to the user's country format.
  static List<TextInputFormatter> get zipFormatters {
    final rule = zipRule;
    final numeric = rule?.numeric ?? false;
    return [
      numeric
          ? FilteringTextInputFormatter.digitsOnly
          : FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\-]')),
      LengthLimitingTextInputFormatter(rule?.maxLength ?? 10),
    ];
  }
}
