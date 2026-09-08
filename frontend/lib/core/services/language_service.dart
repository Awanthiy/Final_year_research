import 'package:flutter/foundation.dart';

class LanguageService extends ChangeNotifier {
  LanguageService._();

  static final LanguageService instance = LanguageService._();

  String _language = 'si';

  String get language => _language;

  bool get isSinhala => _language == 'si';

  bool get isEnglish => _language == 'en';

  void setLanguage(String language) {
    if (language != 'si' && language != 'en') {
      return;
    }

    if (_language == language) {
      return;
    }

    _language = language;
    notifyListeners();
  }

  void toggleLanguage() {
    _language = _language == 'si' ? 'en' : 'si';
    notifyListeners();
  }
}