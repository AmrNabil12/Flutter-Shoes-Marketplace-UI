import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppState {
  const AppState({
    this.locale = const Locale('en'),
    this.themeMode = ThemeMode.light,
    this.notificationsEnabled = true,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool notificationsEnabled;

  AppState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
  }) {
    return AppState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class AppCubit extends Cubit<AppState> {
  AppCubit() : super(const AppState());

  void setLocale(Locale locale) {
    emit(state.copyWith(locale: locale));
  }

  void toggleLanguage() {
    emit(state.copyWith(locale: state.locale.languageCode == 'en' ? const Locale('ar') : const Locale('en')));
  }

  void toggleTheme() {
    emit(state.copyWith(themeMode: state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark));
  }

  void setNotifications(bool enabled) {
    emit(state.copyWith(notificationsEnabled: enabled));
  }
}
