import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
   Locale _locale = const Locale('ckb'); 

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

   void toggleLanguage() async {
    if (_locale.languageCode == 'ckb') {
      _locale = const Locale('en'); // دەیگۆڕێت بۆ ئینگلیزی
    } else {
      _locale = const Locale('ckb'); // دەیگۆڕێت بۆ کوردی
    }
    notifyListeners();
    
    
     final prefs = await SharedPreferences.getInstance();
    prefs.setString('languageCode', _locale.languageCode);
  }

   void _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('languageCode') ?? 'ckb';
    _locale = Locale(langCode);
    notifyListeners();
  }
}
