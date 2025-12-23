import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the user's localized settings and preferences.
class SettingsState {
  /// The current language/locale of the app (e.g., 'en', 'ar').
  final Locale locale;
  
  /// The preferred currency symbol or code (e.g., 'SAR', 'EGP', 'USD').
  final String currency;

  SettingsState({required this.locale, required this.currency});
}

/// Manages global application settings like language and currency.
class SettingsCubit extends Cubit<SettingsState> {
  /// Initializes the settings with English as the default language 
  /// and 'SAR' as the default currency.
  SettingsCubit() : super(SettingsState(locale: const Locale('en'), currency: 'SAR'));

  /// Updates the application language.
  /// 
  /// [langCode] expects a ISO 639-1 language code (e.g., 'en' or 'ar').
  void setLanguage(String langCode) {
    emit(SettingsState(locale: Locale(langCode), currency: state.currency));
  }

  /// Updates the preferred currency throughout the app.
  void setCurrency(String curr) {
    emit(SettingsState(locale: state.locale, currency: curr));
  }
}
