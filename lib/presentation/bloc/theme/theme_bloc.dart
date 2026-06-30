// lib/presentation/bloc/theme/theme_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(const ThemeState(themeMode: ThemeMode.system)) {
    on<ChangeThemeEvent>((event, emit) {
      emit(ThemeState(themeMode: event.themeMode));
    });
  }
}