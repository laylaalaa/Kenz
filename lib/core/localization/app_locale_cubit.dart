import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocaleCubit extends Cubit<Locale> {
  AppLocaleCubit() : super(const Locale('ar')) {
    _restore();
  }

  static const String _key = 'kenz_locale';

  bool get isArabic => state.languageCode == 'ar';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'ar') {
      emit(const Locale('ar'));
    } else if (saved == 'en') {
      emit(const Locale('en'));
    }
  }

  void setLocale(Locale locale) {
    if (state.languageCode != locale.languageCode) {
      emit(locale);
      _save(locale.languageCode);
    }
  }

  void toggleLocale() {
    setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }

  Future<void> _save(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }
}
