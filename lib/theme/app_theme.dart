import 'package:flutter/material.dart';

class AppTheme {

    // Controls the current theme
    static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);


    // LIGHT MODE
    static const Color lightBackground = Color(0xFF67C4CE);
    static const Color lightForeground = Color(0xFF2D3648);
    static const Color lightPrimaryText = Color(0xFFF2FFFF);
    static const Color lightSecondaryText = Color(0xFF2D3648);
    static const Color lightHighlight = Color(0xFF8CBABF);
    static const Color lightSurface = Color(0xFFFFFFFF);


    // DARK MODE
    static const Color darkBackground = Color(0xFF111C27);
    static const Color darkForeground = Color(0xFF253645);
    static const Color darkPrimaryText = Color(0xFFF2FFFF);
    static const Color darkSecondaryText = Color(0xFFA9BAC6);
    static const Color darkHighlight = Color(0xFF67C4CE);
    static const Color darkSurface = Color(0xFF253645);


    // LIGHT THEME
    static final ThemeData lightTheme = ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: lightBackground,
        colorScheme: const ColorScheme.light(
            primary: lightForeground,
            onPrimary: lightPrimaryText,
            surface: lightSurface,
            onSurface: lightSecondaryText,
            onSurfaceVariant: lightSecondaryText,
            secondary: lightHighlight,
        ),
        extensions: const [
            AppThemeColours(
                background: lightBackground,
                foreground: lightForeground,
                primaryText: lightPrimaryText,
                secondaryText: lightSecondaryText,
                highlight: lightHighlight,
                surface: lightSurface,
            ),
        ],
    );


    // DARK THEME
    static final ThemeData darkTheme = ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: darkBackground,

        colorScheme: const ColorScheme.dark(
            primary: darkForeground,
            onPrimary: darkPrimaryText,
            surface: darkSurface,
            onSurface: darkPrimaryText,
            onSurfaceVariant: darkSecondaryText,
            secondary: darkHighlight,
        ),
        extensions: const [
            AppThemeColours(
                background: darkBackground,
                foreground: darkForeground,
                primaryText: darkPrimaryText,
                secondaryText: darkSecondaryText,
                highlight: darkHighlight,
                surface: darkSurface,
            ),
        ],
    );
}

class AppThemeColours extends ThemeExtension<AppThemeColours> {
    const AppThemeColours({
        required this.background,
        required this.foreground,
        required this.primaryText,
        required this.secondaryText,
        required this.highlight,
        required this.surface,
    });

    final Color background;
    final Color foreground;
    final Color primaryText;
    final Color secondaryText;
    final Color highlight;
    final Color surface;

    @override
    AppThemeColours copyWith({
        Color? background,
        Color? foreground,
        Color? primaryText,
        Color? secondaryText,
        Color? highlight,
        Color? surface,
    }) {
        return AppThemeColours(
            background: background ?? this.background,
            foreground: foreground ?? this.foreground,
            primaryText: primaryText ?? this.primaryText,
            secondaryText: secondaryText ?? this.secondaryText,
            highlight: highlight ?? this.highlight,
            surface: surface ?? this.surface,
        );
    }

    @override
    AppThemeColours lerp(ThemeExtension<AppThemeColours>? other, double t) {
        if (other is! AppThemeColours) return this;

        return AppThemeColours(
            background: Color.lerp(background, other.background, t)!,
            foreground: Color.lerp(foreground, other.foreground, t)!,
            primaryText: Color.lerp(primaryText, other.primaryText, t)!,
            secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
            highlight: Color.lerp(highlight, other.highlight, t)!,
            surface: Color.lerp(surface, other.surface, t)!,
        );
    }
}