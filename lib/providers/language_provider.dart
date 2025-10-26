import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _currentLocale = const Locale('fa', 'IR'); // Start with Persian
  bool _isRTL = true; // Start with RTL

  Locale get currentLocale => _currentLocale;
  bool get isRTL => _isRTL;
  String get languageCode => _currentLocale.languageCode;

  LanguageProvider() {
    _loadLanguagePreference();
  }

  Future<void> _loadLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final langCode = prefs.getString('language') ?? 'fa'; // Default to Persian
      _currentLocale = Locale(langCode, langCode == 'fa' ? 'IR' : 'US');
      _isRTL = langCode == 'fa';
      notifyListeners();
    } catch (e) {
      print('Error loading language preference: $e');
    }
  }

  Future<void> toggleLanguage() async {
    if (_currentLocale.languageCode == 'fa') {
      _currentLocale = const Locale('en', 'US');
      _isRTL = false;
    } else {
      _currentLocale = const Locale('fa', 'IR');
      _isRTL = true;
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', _currentLocale.languageCode);
    } catch (e) {
      print('Error saving language preference: $e');
    }
    
    notifyListeners();
  }

  String getText(String enText, String faText) {
    return _currentLocale.languageCode == 'en' ? enText : faText;
  }
}