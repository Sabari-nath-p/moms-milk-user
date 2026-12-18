/// Countries the app supports: phone code, flag and currency.
/// The user's currency follows the country picked when the profile is created.
class Country {
  final String iso; // ISO 3166-1 alpha-2, e.g. "QA"
  final String name;
  final String dial; // phone country code, e.g. "+974"
  final String symbol; // currency symbol shown next to prices, e.g. "QR"
  final String currency; // ISO 4217 code, e.g. "QAR"

  const Country(this.iso, this.name, this.dial, this.symbol, this.currency);

  /// Flag emoji built from the ISO code (no image assets needed).
  String get flag =>
      String.fromCharCodes(iso.toUpperCase().codeUnits.map((c) => c + 127397));

  static Country? byIso(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    for (final c in all) {
      if (c.iso == iso) return c;
    }
    return null;
  }

  /// Country for a phone number such as "+97455123456". The longest matching
  /// code wins. Countries sharing a code (US / Canada, Russia / Kazakhstan)
  /// resolve to the first one listed.
  static Country? fromPhone(String? phone) {
    final p = (phone ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (!p.startsWith('+')) return null;
    Country? best;
    for (final c in all) {
      if (p.startsWith(c.dial) &&
          (best == null || c.dial.length > best.dial.length)) {
        best = c;
      }
    }
    return best;
  }

  static const List<Country> all = [
    Country('US', 'United States', '+1', '\$', 'USD'),
    Country('CA', 'Canada', '+1', '\$', 'CAD'),
    Country('GB', 'United Kingdom', '+44', '£', 'GBP'),
    Country('IN', 'India', '+91', '₹', 'INR'),
    Country('QA', 'Qatar', '+974', 'QR', 'QAR'),
    Country('AE', 'United Arab Emirates', '+971', 'AED', 'AED'),
    Country('SA', 'Saudi Arabia', '+966', 'SAR', 'SAR'),
    Country('KW', 'Kuwait', '+965', 'KD', 'KWD'),
    Country('BH', 'Bahrain', '+973', 'BD', 'BHD'),
    Country('OM', 'Oman', '+968', 'OMR', 'OMR'),
    Country('JO', 'Jordan', '+962', 'JD', 'JOD'),
    Country('LB', 'Lebanon', '+961', 'L£', 'LBP'),
    Country('IQ', 'Iraq', '+964', 'IQD', 'IQD'),
    Country('IR', 'Iran', '+98', '﷼', 'IRR'),
    Country('IL', 'Israel', '+972', '₪', 'ILS'),
    Country('TR', 'Turkey', '+90', '₺', 'TRY'),
    Country('EG', 'Egypt', '+20', 'E£', 'EGP'),
    Country('MA', 'Morocco', '+212', 'DH', 'MAD'),
    Country('DZ', 'Algeria', '+213', 'DA', 'DZD'),
    Country('TN', 'Tunisia', '+216', 'DT', 'TND'),
    Country('LY', 'Libya', '+218', 'LD', 'LYD'),
    Country('ZA', 'South Africa', '+27', 'R', 'ZAR'),
    Country('NG', 'Nigeria', '+234', '₦', 'NGN'),
    Country('GH', 'Ghana', '+233', 'GH₵', 'GHS'),
    Country('ET', 'Ethiopia', '+251', 'Br', 'ETB'),
    Country('RW', 'Rwanda', '+250', 'FRw', 'RWF'),
    Country('KE', 'Kenya', '+254', 'KSh', 'KES'),
    Country('TZ', 'Tanzania', '+255', 'TSh', 'TZS'),
    Country('UG', 'Uganda', '+256', 'USh', 'UGX'),
    Country('ZM', 'Zambia', '+260', 'ZK', 'ZMW'),
    Country('ZW', 'Zimbabwe', '+263', 'ZiG', 'ZWG'),
    Country('MW', 'Malawi', '+265', 'MK', 'MWK'),
    Country('LS', 'Lesotho', '+266', 'L', 'LSL'),
    Country('BW', 'Botswana', '+267', 'P', 'BWP'),
    Country('SZ', 'Eswatini', '+268', 'E', 'SZL'),
    Country('KM', 'Comoros', '+269', 'CF', 'KMF'),
    Country('SS', 'South Sudan', '+211', 'SSP', 'SSP'),
    Country('PK', 'Pakistan', '+92', 'Rs', 'PKR'),
    Country('BD', 'Bangladesh', '+880', '৳', 'BDT'),
    Country('LK', 'Sri Lanka', '+94', 'Rs', 'LKR'),
    Country('NP', 'Nepal', '+977', 'Rs', 'NPR'),
    Country('MY', 'Malaysia', '+60', 'RM', 'MYR'),
    Country('SG', 'Singapore', '+65', '\$', 'SGD'),
    Country('TH', 'Thailand', '+66', '฿', 'THB'),
    Country('ID', 'Indonesia', '+62', 'Rp', 'IDR'),
    Country('PH', 'Philippines', '+63', '₱', 'PHP'),
    Country('VN', 'Vietnam', '+84', '₫', 'VND'),
    Country('CN', 'China', '+86', '¥', 'CNY'),
    Country('JP', 'Japan', '+81', '¥', 'JPY'),
    Country('KR', 'Korea, Republic of', '+82', '₩', 'KRW'),
    Country('HK', 'Hong Kong', '+852', 'HK\$', 'HKD'),
    Country('AU', 'Australia', '+61', '\$', 'AUD'),
    Country('NZ', 'New Zealand', '+64', '\$', 'NZD'),
    Country('RU', 'Russian Federation', '+7', '₽', 'RUB'),
    Country('KZ', 'Kazakhstan', '+7', '₸', 'KZT'),
    Country('UA', 'Ukraine', '+380', '₴', 'UAH'),
    Country('PL', 'Poland', '+48', 'zł', 'PLN'),
    Country('CZ', 'Czechia', '+420', 'Kč', 'CZK'),
    Country('HU', 'Hungary', '+36', 'Ft', 'HUF'),
    Country('RO', 'Romania', '+40', 'lei', 'RON'),
    Country('GR', 'Greece', '+30', '€', 'EUR'),
    Country('NL', 'Netherlands', '+31', '€', 'EUR'),
    Country('BE', 'Belgium', '+32', '€', 'EUR'),
    Country('FR', 'France', '+33', '€', 'EUR'),
    Country('ES', 'Spain', '+34', '€', 'EUR'),
    Country('IT', 'Italy', '+39', '€', 'EUR'),
    Country('PT', 'Portugal', '+351', '€', 'EUR'),
    Country('IE', 'Ireland', '+353', '€', 'EUR'),
    Country('AT', 'Austria', '+43', '€', 'EUR'),
    Country('DE', 'Germany', '+49', '€', 'EUR'),
    Country('FI', 'Finland', '+358', '€', 'EUR'),
    Country('CH', 'Switzerland', '+41', 'CHF', 'CHF'),
    Country('DK', 'Denmark', '+45', 'kr', 'DKK'),
    Country('SE', 'Sweden', '+46', 'kr', 'SEK'),
    Country('NO', 'Norway', '+47', 'kr', 'NOK'),
    Country('MX', 'Mexico', '+52', '\$', 'MXN'),
    Country('BR', 'Brazil', '+55', 'R\$', 'BRL'),
    Country('AR', 'Argentina', '+54', '\$', 'ARS'),
    Country('CL', 'Chile', '+56', '\$', 'CLP'),
    Country('CO', 'Colombia', '+57', '\$', 'COP'),
    Country('PE', 'Peru', '+51', 'S/', 'PEN'),
  ];
}

/// Allowed length of the national phone number (without the country code).
class PhoneRule {
  final int min;
  final int max;
  const PhoneRule(this.min, [int? max]) : max = max ?? min;
}

/// Postal code format of a country.
class ZipRule {
  final RegExp pattern;
  final int maxLength;
  final bool numeric; // digits only, so the number keyboard can be used
  final bool required; // some countries (Qatar, UAE ...) have no postal codes
  final String example;
  ZipRule(
    String pattern,
    this.maxLength,
    this.example, {
    this.numeric = false,
    this.required = true,
  }) : pattern = RegExp(pattern, caseSensitive: false);
}

final ZipRule _defaultZip = ZipRule(r'^[0-9A-Za-z\s-]{3,10}$', 10, '12345');

const PhoneRule _defaultPhone = PhoneRule(6, 15);

const Map<String, PhoneRule> _phoneRules = {
  'US': PhoneRule(10),
  'CA': PhoneRule(10),
  'GB': PhoneRule(9, 10),
  'IN': PhoneRule(10),
  'QA': PhoneRule(8),
  'AE': PhoneRule(9),
  'SA': PhoneRule(9),
  'KW': PhoneRule(8),
  'BH': PhoneRule(8),
  'OM': PhoneRule(8),
  'JO': PhoneRule(9),
  'LB': PhoneRule(7, 8),
  'IQ': PhoneRule(10),
  'IR': PhoneRule(10),
  'IL': PhoneRule(9),
  'TR': PhoneRule(10),
  'EG': PhoneRule(10),
  'MA': PhoneRule(9),
  'DZ': PhoneRule(9),
  'TN': PhoneRule(8),
  'LY': PhoneRule(9, 10),
  'ZA': PhoneRule(9),
  'NG': PhoneRule(10),
  'GH': PhoneRule(9),
  'ET': PhoneRule(9),
  'RW': PhoneRule(9),
  'KE': PhoneRule(9),
  'TZ': PhoneRule(9),
  'UG': PhoneRule(9),
  'ZM': PhoneRule(9),
  'ZW': PhoneRule(9),
  'MW': PhoneRule(7, 9),
  'LS': PhoneRule(8),
  'BW': PhoneRule(7, 8),
  'SZ': PhoneRule(8),
  'KM': PhoneRule(7),
  'SS': PhoneRule(9),
  'PK': PhoneRule(10),
  'BD': PhoneRule(10),
  'LK': PhoneRule(9),
  'NP': PhoneRule(10),
  'MY': PhoneRule(9, 10),
  'SG': PhoneRule(8),
  'TH': PhoneRule(9),
  'ID': PhoneRule(9, 12),
  'PH': PhoneRule(10),
  'VN': PhoneRule(9, 10),
  'CN': PhoneRule(11),
  'JP': PhoneRule(10),
  'KR': PhoneRule(9, 10),
  'HK': PhoneRule(8),
  'AU': PhoneRule(9),
  'NZ': PhoneRule(8, 10),
  'RU': PhoneRule(10),
  'KZ': PhoneRule(10),
  'UA': PhoneRule(9),
  'PL': PhoneRule(9),
  'CZ': PhoneRule(9),
  'HU': PhoneRule(9),
  'RO': PhoneRule(9),
  'GR': PhoneRule(10),
  'NL': PhoneRule(9),
  'BE': PhoneRule(8, 9),
  'FR': PhoneRule(9),
  'ES': PhoneRule(9),
  'IT': PhoneRule(9, 10),
  'PT': PhoneRule(9),
  'IE': PhoneRule(8, 9),
  'AT': PhoneRule(10, 11),
  'DE': PhoneRule(10, 11),
  'FI': PhoneRule(9, 10),
  'CH': PhoneRule(9),
  'DK': PhoneRule(8),
  'SE': PhoneRule(9),
  'NO': PhoneRule(8),
  'MX': PhoneRule(10),
  'BR': PhoneRule(10, 11),
  'AR': PhoneRule(10),
  'CL': PhoneRule(9),
  'CO': PhoneRule(10),
  'PE': PhoneRule(9),
};

final Map<String, ZipRule> _zipRules = {
  'US': ZipRule(r'^\d{5}$', 5, '90210', numeric: true),
  'CA': ZipRule(r'^[A-Z]\d[A-Z][ -]?\d[A-Z]\d$', 7, 'K1A 0B1'),
  'GB': ZipRule(r'^[A-Z]{1,2}\d[A-Z\d]?\s?\d[A-Z]{2}$', 8, 'SW1A 1AA'),
  'IN': ZipRule(r'^\d{6}$', 6, '682001', numeric: true),
  'QA': ZipRule(r'^$', 10, '', required: false),
  'AE': ZipRule(r'^$', 10, '', required: false),
  'HK': ZipRule(r'^$', 10, '', required: false),
  'SA': ZipRule(r'^\d{5}$', 5, '12211', numeric: true),
  'KW': ZipRule(r'^\d{5}$', 5, '13001', numeric: true),
  'BH': ZipRule(r'^\d{3,4}$', 4, '317', numeric: true),
  'OM': ZipRule(r'^\d{3}$', 3, '112', numeric: true),
  'JO': ZipRule(r'^\d{5}$', 5, '11118', numeric: true),
  'IQ': ZipRule(r'^\d{5}$', 5, '10001', numeric: true),
  'IR': ZipRule(r'^\d{10}$', 10, '1234567890', numeric: true),
  'IL': ZipRule(r'^\d{7}$', 7, '9446724', numeric: true),
  'TR': ZipRule(r'^\d{5}$', 5, '34000', numeric: true),
  'EG': ZipRule(r'^\d{5}$', 5, '11511', numeric: true),
  'MA': ZipRule(r'^\d{5}$', 5, '10000', numeric: true),
  'DZ': ZipRule(r'^\d{5}$', 5, '16000', numeric: true),
  'TN': ZipRule(r'^\d{4}$', 4, '1000', numeric: true),
  'ZA': ZipRule(r'^\d{4}$', 4, '0001', numeric: true),
  'NG': ZipRule(r'^\d{6}$', 6, '100001', numeric: true),
  'KE': ZipRule(r'^\d{5}$', 5, '00100', numeric: true),
  'PK': ZipRule(r'^\d{5}$', 5, '44000', numeric: true),
  'BD': ZipRule(r'^\d{4}$', 4, '1207', numeric: true),
  'LK': ZipRule(r'^\d{5}$', 5, '00100', numeric: true),
  'NP': ZipRule(r'^\d{5}$', 5, '44600', numeric: true),
  'MY': ZipRule(r'^\d{5}$', 5, '50000', numeric: true),
  'SG': ZipRule(r'^\d{6}$', 6, '018956', numeric: true),
  'TH': ZipRule(r'^\d{5}$', 5, '10110', numeric: true),
  'ID': ZipRule(r'^\d{5}$', 5, '10110', numeric: true),
  'PH': ZipRule(r'^\d{4}$', 4, '1000', numeric: true),
  'VN': ZipRule(r'^\d{6}$', 6, '100000', numeric: true),
  'CN': ZipRule(r'^\d{6}$', 6, '100000', numeric: true),
  'JP': ZipRule(r'^\d{3}-?\d{4}$', 8, '100-0001'),
  'KR': ZipRule(r'^\d{5}$', 5, '04524', numeric: true),
  'AU': ZipRule(r'^\d{4}$', 4, '2000', numeric: true),
  'NZ': ZipRule(r'^\d{4}$', 4, '6011', numeric: true),
  'RU': ZipRule(r'^\d{6}$', 6, '101000', numeric: true),
  'KZ': ZipRule(r'^\d{6}$', 6, '010000', numeric: true),
  'UA': ZipRule(r'^\d{5}$', 5, '01001', numeric: true),
  'PL': ZipRule(r'^\d{2}-?\d{3}$', 6, '00-950'),
  'CZ': ZipRule(r'^\d{3}\s?\d{2}$', 6, '110 00'),
  'HU': ZipRule(r'^\d{4}$', 4, '1011', numeric: true),
  'RO': ZipRule(r'^\d{6}$', 6, '010011', numeric: true),
  'GR': ZipRule(r'^\d{3}\s?\d{2}$', 6, '105 55'),
  'NL': ZipRule(r'^\d{4}\s?[A-Z]{2}$', 7, '1012 AB'),
  'BE': ZipRule(r'^\d{4}$', 4, '1000', numeric: true),
  'FR': ZipRule(r'^\d{5}$', 5, '75001', numeric: true),
  'ES': ZipRule(r'^\d{5}$', 5, '28001', numeric: true),
  'IT': ZipRule(r'^\d{5}$', 5, '00100', numeric: true),
  'PT': ZipRule(r'^\d{4}-?\d{3}$', 8, '1000-001'),
  'IE': ZipRule(r'^[A-Z]\d{2}\s?[A-Z\d]{4}$', 8, 'D02 X285'),
  'AT': ZipRule(r'^\d{4}$', 4, '1010', numeric: true),
  'DE': ZipRule(r'^\d{5}$', 5, '10115', numeric: true),
  'FI': ZipRule(r'^\d{5}$', 5, '00100', numeric: true),
  'CH': ZipRule(r'^\d{4}$', 4, '8001', numeric: true),
  'DK': ZipRule(r'^\d{4}$', 4, '1050', numeric: true),
  'SE': ZipRule(r'^\d{3}\s?\d{2}$', 6, '111 22'),
  'NO': ZipRule(r'^\d{4}$', 4, '0150', numeric: true),
  'MX': ZipRule(r'^\d{5}$', 5, '01000', numeric: true),
  'BR': ZipRule(r'^\d{5}-?\d{3}$', 9, '01000-000'),
  'AR': ZipRule(r'^([A-Z]\d{4}[A-Z]{3}|\d{4})$', 8, '1425'),
  'CL': ZipRule(r'^\d{7}$', 7, '8320000', numeric: true),
  'CO': ZipRule(r'^\d{6}$', 6, '110111', numeric: true),
  'PE': ZipRule(r'^\d{5}$', 5, '15001', numeric: true),
};

extension CountryRules on Country {
  PhoneRule get phoneRule => _phoneRules[iso] ?? _defaultPhone;
  ZipRule get zipRule => _zipRules[iso] ?? _defaultZip;

  /// Hint such as "8 digits" or "9–10 digits".
  String get phoneHint => phoneRule.min == phoneRule.max
      ? '${phoneRule.min} digits'
      : '${phoneRule.min}–${phoneRule.max} digits';
}
