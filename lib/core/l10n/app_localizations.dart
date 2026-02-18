import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('en'), Locale('ar')];

  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    _AppLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static final Map<String, Map<String, String>> _values = {
    'en': {
      'app_name': 'Shoes Marketplace',
      'continue': 'Continue',
      'latest_drops': 'Latest drops',
      'fast_checkout': 'Fast checkout',
      'track_orders': 'Track orders',
      'home': 'Home',
      'search': 'Search',
      'wishlist': 'Wishlist',
      'cart': 'Cart',
      'profile': 'Profile',
      'featured': 'Featured',
      'new_arrivals': 'New Arrivals',
      'top_brands': 'Top Brands',
      'sale': 'Sale',
      'retry': 'Retry',
      'filter': 'Filter',
      'sort': 'Sort',
      'checkout': 'Checkout',
      'orders': 'Orders',
      'settings': 'Settings',
      'language': 'Language',
      'english': 'English',
      'arabic': 'Arabic',
      'dark_mode': 'Dark mode',
      'notifications': 'Notifications',
      'add_to_cart': 'Add to Cart',
      'place_order': 'Place Order',
      'browse_products': 'Browse products',
      'empty': 'Nothing here yet',
      'out_of_stock': 'Out of stock',
      'size_required': 'Please select your size first.',
    },
    'ar': {
      'app_name': 'متجر الأحذية',
      'continue': 'متابعة',
      'latest_drops': 'أحدث الإصدارات',
      'fast_checkout': 'دفع سريع',
      'track_orders': 'تتبع الطلبات',
      'home': 'الرئيسية',
      'search': 'بحث',
      'wishlist': 'المفضلة',
      'cart': 'السلة',
      'profile': 'الملف الشخصي',
      'featured': 'مختارات',
      'new_arrivals': 'وصل حديثًا',
      'top_brands': 'أفضل العلامات',
      'sale': 'تخفيضات',
      'retry': 'إعادة المحاولة',
      'filter': 'تصفية',
      'sort': 'ترتيب',
      'checkout': 'الدفع',
      'orders': 'الطلبات',
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'english': 'الإنجليزية',
      'arabic': 'العربية',
      'dark_mode': 'الوضع الداكن',
      'notifications': 'الإشعارات',
      'add_to_cart': 'أضف إلى السلة',
      'place_order': 'تأكيد الطلب',
      'browse_products': 'تصفح المنتجات',
      'empty': 'لا يوجد عناصر بعد',
      'out_of_stock': 'غير متوفر',
      'size_required': 'الرجاء اختيار المقاس أولاً.',
    },
  };

  String t(String key) {
    return _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .map((locale) => locale.languageCode)
        .contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension L10nContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
