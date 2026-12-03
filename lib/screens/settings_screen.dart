import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_audio.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {

    const SettingsScreen({super.key});

    @override
    State<SettingsScreen> createState() => _SettingsScreenState();

}

class _SettingsScreenState extends State<SettingsScreen> {

    bool musicEnabled = AppAudio.backgroundMusicEnabled;
    bool soundEffectsEnabled = AppAudio.soundEffectsEnabled;
    bool darkModeEnabled = false;

    @override
    Widget build(BuildContext context) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;

        return Scaffold(
            backgroundColor: colours.background,
            body: SafeArea (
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
                                    child: Row(
                                        children: [
                                            // Navigation - Back Arrow
                                            IconButton(
                                                onPressed: () {
                                                    Navigator.pop(context);
                                                },
                                                icon: Icon(
                                                    Icons.arrow_back,
                                                    color: colours.primaryText,
                                                ),
                                            ),
                                            // Header Text
                                            Expanded(
                                                child: Text(
                                                    'Settings',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: colours.primaryText,
                                                        fontSize: 34,
                                                        fontWeight: FontWeight.bold,
                                                    ),
                                                ),
                                            ),
                                            // Padding for Back Arrow
                                            const SizedBox(width: 48),
                                        ],
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 50),
                                // Settings Options
                                Expanded(
                                    child: ListView(
                                        padding: const EdgeInsets.all(25),
                                        children: [
                                            // Preferences Header
                                            Text(
                                                'PREFERENCES',
                                                style: TextStyle(
                                                    color: colours.secondaryText,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Background Music Switch
                                            SwitchListTile(
                                                title: const Text('Background Music'),
                                                value: musicEnabled,
                                                activeTrackColor: colours.foreground,
                                                activeThumbColor: colours.primaryText,
                                                onChanged: (value) async {
                                                    setState(() {
                                                        musicEnabled = value;
                                                    });
                                                    await AppAudio.setBackgroundMusicEnabled(value);
                                                },
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Sound Effects Switch
                                            SwitchListTile(
                                                title: const Text('Sound Effects'),
                                                value: soundEffectsEnabled,
                                                activeTrackColor: colours.foreground,
                                                activeThumbColor: colours.primaryText,
                                                onChanged: (value) {
                                                    setState(() {
                                                        soundEffectsEnabled = value;
                                                    });
                                                    AppAudio.setSoundEffectsEnabled(value);
                                                },
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Dark Mode Switch
                                            SwitchListTile(
                                                title: const Text('Dark Mode'),
                                                value: AppTheme.themeMode.value == ThemeMode.dark,
                                                activeTrackColor: colours.foreground,
                                                activeThumbColor: colours.primaryText,
                                                onChanged: (value) {
                                                    AppTheme.themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
                                                },
                                            ),
                                            // Spacing
                                            const Divider(height: 35),
                                            // Account Header
                                            Text(
                                                'ACCOUNT',
                                                style: TextStyle(
                                                    color: colours.secondaryText,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Logout Option
                                            StreamBuilder<User?>(
                                                stream: FirebaseAuth.instance.authStateChanges(),
                                                builder: (context, snapshot) {
                                                    final isLoggedIn = snapshot.data != null;
                                                    final color = isLoggedIn
                                                        ? null
                                                        : Theme.of(context).disabledColor;

                                                    return ListTile(
                                                        enabled: isLoggedIn,
                                                        leading: Icon(Icons.logout, color: color),
                                                        title: Text('Log Out', style: TextStyle(color: color)),
                                                        onTap: isLoggedIn
                                                            ? () async {
                                                                try {
                                                                    await FirebaseAuth.instance.signOut();
                                                                    if (context.mounted) {
                                                                        Navigator.pop(context);
                                                                    }
                                                                } on FirebaseAuthException {
                                                                    if (context.mounted) {
                                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                                            const SnackBar(
                                                                                content: Text('Unable to log out. Please try again.'),
                                                                            ),
                                                                        );
                                                                    }
                                                                }
                                                            }
                                                            : null,
                                                    );
                                                },
                                            ),
                                        ],
                                    ),
                                )
                            ],
                        ),
                    ],
                ),
            ),
        );
    }

}
