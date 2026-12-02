import 'package:flutter/material.dart';
import 'theme/app_colours.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class LastQuestionApp extends StatelessWidget {

    const LastQuestionApp({super.key});

    @override
    Widget build(BuildContext context) {
        return ValueListenableBuilder<ThemeMode>(
            valueListenable: AppTheme.themeMode,
            builder: (context, currentTheme, child) {

                return MaterialApp(
                    title: 'Last Question',
                    debugShowCheckedModeBanner: false,

                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: currentTheme,

                    home: const HomeScreen(),
                );
            },
        );
    }

}