import 'package:flutter/material.dart';
import 'app_colours.dart';

class AppTheme {
    
    static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

    static final ThemeData lightTheme = ThemeData(

        useMaterial3: true,
        fontFamily: 'Roboto',

        scaffoldBackgroundColor: AppColours.background,

        colorScheme: ColorScheme.light(
            primary: AppColours.foreground,
            onPrimary: AppColours.white,
            surface: AppColours.white,
            onSurface: AppColours.secondaryText,
        ),

    );

    static final ThemeData darkTheme = ThemeData(

        useMaterial3: true,
        fontFamily: 'Roboto',

        scaffoldBackgroundColor: const Color(0xFF17232D),

        colorScheme: const ColorScheme.dark(
            primary: Color(0xFF263744),
            onPrimary: AppColours.primaryText,
            surface: Color(0xFF263744),
            onSurface: AppColours.primaryText,
            secondary: AppColours.grey,
        ),

    );

}