import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colours.dart';

class SettingsScreen extends StatefulWidget {

    const SettingsScreen({super.key});

    @override
    State<SettingsScreen> createState() => _SettingsScreenState();

}

class _SettingsScreenState extends State<SettingsScreen> {

    bool musicEnabled = true;
    bool soundEffectsEnabled = true;
    bool darkModeEnabled = false;

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: AppColours.background,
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
                                    decoration: const BoxDecoration(
                                        color: AppColours.foreground,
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
                                                icon: const Icon(
                                                    Icons.arrow_back,
                                                    color: AppColours.white,
                                                ),
                                            ),
                                            // Header Text
                                            const Expanded(
                                                child: Text(
                                                    'Settings',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: AppColours.white,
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
                                            const Text(
                                                'PREFERENCES',
                                                style: TextStyle(
                                                    color: AppColours.foreground,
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
                                                activeTrackColor: AppColours.foreground,
                                                onChanged: (value) {
                                                    setState(() {
                                                        musicEnabled = value;
                                                    });
                                                },
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Sound Effects Switch
                                            SwitchListTile(
                                                title: const Text('Sound Effects'),
                                                value: soundEffectsEnabled,
                                                activeTrackColor: AppColours.foreground,
                                                onChanged: (value) {
                                                    setState(() {
                                                        soundEffectsEnabled = value;
                                                    });
                                                },
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Dark Mode Switch
                                            SwitchListTile(
                                                title: const Text('Dark Mode'),
                                                value: darkModeEnabled,
                                                activeTrackColor: AppColours.foreground,
                                                onChanged: (value) {
                                                    setState(() {
                                                        darkModeEnabled = value;
                                                    });
                                                },
                                            ),
                                            // Spacing
                                            const Divider(height: 35),
                                            // Account Header
                                            const Text(
                                                'ACCOUNT',
                                                style: TextStyle(
                                                    color: AppColours.foreground,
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
