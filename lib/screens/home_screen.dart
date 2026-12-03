import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import 'quiz_setup_screen.dart';
import 'login_screen.dart';
import 'leaderboard_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {

    const HomeScreen({super.key});

    @override
    Widget build(BuildContext context) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;

        return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                    );
                }

                if (snapshot.hasError) {
                    return const Scaffold(
                        body: Center(child: Text('Unable to check sign-in status.')),
                    );
                }

                final isLoggedIn = snapshot.data != null;

                return Scaffold(
            backgroundColor: colours.background,
            body: SafeArea(
                child: Stack(
                    children: [
                        Column(
                            children: [
                                // Header
                                Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 35,
                                        horizontal: 20,
                                    ),
                                    decoration: BoxDecoration(
                                        color: colours.foreground,
                                        borderRadius: BorderRadius.vertical(
                                            bottom: Radius.circular(30),
                                        ),
                                    ),
                                    child: Column(
                                        children: [
                                            Text(
                                                'Last Question',
                                                style: TextStyle(
                                                    color: colours.primaryText,
                                                    fontSize: 34,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 10),
                                            Text(
                                                'How long can you survive?',
                                                style: TextStyle(
                                                    color: colours.primaryText,
                                                    fontSize: 16,
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                                const SizedBox(height: 50),
                                if (!isLoggedIn)
                                    Padding (
                                        padding: const EdgeInsets.symmetric(horizontal: 40),
                                        child: SizedBox(
                                            width: double.infinity,
                                            height: 60,
                                            child: ElevatedButton(
                                                onPressed: () {
                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) => LoginScreen(),    
                                                        ),
                                                    );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor: colours.foreground,
                                                    foregroundColor: colours.primaryText,
                                                    shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(15),
                                                    ),
                                                    elevation: 0,
                                                ),
                                                child: const Text(
                                                    'LOG IN / REGISTER',
                                                    style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                        letterSpacing: 1,
                                                    ),
                                                ),
                                            ),
                                        ),
                                    ),
                                if (isLoggedIn)
                                    Padding (
                                        padding: const EdgeInsets.symmetric(horizontal: 40),
                                        child: SizedBox(
                                            width: double.infinity,
                                            height: 60,
                                            child: ElevatedButton(
                                                onPressed: () {
                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) => QuizSetupScreen(),    
                                                        ),
                                                    );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor: colours.foreground,
                                                    foregroundColor: colours.primaryText,
                                                    shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(15),
                                                    ),
                                                    elevation: 0,
                                                ),
                                                child: const Text(
                                                    'SETUP QUIZ',
                                                    style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                        letterSpacing: 1,
                                                    ),
                                                ),
                                            ),
                                        ),
                                    ),
                                // Spacing
                                const SizedBox(height: 15),
                                // Leaderboard Button
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 40),
                                    child: SizedBox(
                                        width: double.infinity,
                                        height: 60,
                                        child: ElevatedButton(
                                            onPressed: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) => const LeaderboardScreen(),
                                                    ),
                                                );
                                            },
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: colours.foreground,
                                                foregroundColor: colours.primaryText,
                                                disabledBackgroundColor: colours.foreground.withValues(alpha: 0.5),
                                                disabledForegroundColor: colours.primaryText.withValues(alpha: 0.5),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(15),
                                                ),
                                                elevation: 0,
                                            ),
                                            child: const Text(
                                                'LEADERBOARD',
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 1,
                                                ),
                                            ),
                                        ),
                                    ),
                                ),
                            ],
                        ),
                        // Settings Button
                        Positioned(
                            right: 40,
                            bottom: 40,
                            child: SizedBox(
                                width: 60,
                                height: 60,
                                child: ElevatedButton(
                                    onPressed: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) => const SettingsScreen(),
                                            ),
                                        );
                                    },
                                    style: ElevatedButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        alignment: Alignment.center,
                                        backgroundColor: colours.foreground,
                                        foregroundColor: colours.primaryText,
                                        disabledBackgroundColor: colours.foreground.withValues(alpha: 0.5),
                                        disabledForegroundColor: colours.primaryText.withValues(alpha: 0.5),
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15),
                                        ),
                                        elevation: 0,
                                    ),
                                    child: const Icon(
                                        Icons.settings,
                                        size: 30,
                                    ),
                                ),
                            ),
                        ),
                    ],
                ),
            ),
                );
            },
        );
    }
}
