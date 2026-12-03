import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {

    const SettingsScreen({super.key});

    @override
    State<SettingsScreen> createState() => _SettingsScreenState();

}

class _SettingsScreenState extends State<SettingsScreen> {

    bool musicEnabled = false;
    bool soundEffectsEnabled = true;
    bool darkModeEnabled = AppTheme.themeMode.value == ThemeMode.dark;
    bool isLoadingPreferences = true;
    bool isSavingPreference = false;

    @override
    void initState() {
        super.initState();
        _loadPreferences();
    }

    Future<void> _loadPreferences() async {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
            if (mounted) setState(() => isLoadingPreferences = false);
            return;
        }

        try {
            final snapshot = await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get();
            final preferences = snapshot.data() ?? <String, dynamic>{};
            if (!mounted) return;

            setState(() {
                musicEnabled = preferences['backgroundMusic'] is bool
                    ? preferences['backgroundMusic'] as bool
                    : false;
                soundEffectsEnabled = preferences['soundEffects'] is bool
                    ? preferences['soundEffects'] as bool
                    : true;
                darkModeEnabled = preferences['darkMode'] is bool
                    ? preferences['darkMode'] as bool
                    : false;
            });
            AppTheme.themeMode.value = darkModeEnabled ? ThemeMode.dark : ThemeMode.light;
        } catch (error) {
            debugPrint('Failed to load user preferences: $error');
        } finally {
            if (mounted) setState(() => isLoadingPreferences = false);
        }
    }

    bool _preferenceValue(String field) {
        if (field == 'backgroundMusic') return musicEnabled;
        if (field == 'soundEffects') return soundEffectsEnabled;
        if (field == 'darkMode') return darkModeEnabled;
        return false;
    }

    void _applyPreferenceLocally(String field, bool value) {
        if (field == 'backgroundMusic') {
            musicEnabled = value;
        } else if (field == 'soundEffects') {
            soundEffectsEnabled = value;
        } else if (field == 'darkMode') {
            darkModeEnabled = value;
            AppTheme.themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
        }
    }

    Future<void> _updatePreference(String field, bool value) async {
        final user = FirebaseAuth.instance.currentUser;
        final previousValue = _preferenceValue(field);

        setState(() {
            _applyPreferenceLocally(field, value);
            isSavingPreference = user != null;
        });
        if (user == null) return;

        try {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .set({field: value}, SetOptions(merge: true));
        } catch (error) {
            debugPrint('Failed to save $field preference: $error');
            if (mounted) {
                setState(() => _applyPreferenceLocally(field, previousValue));
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Could not save that preference. Please try again.')),
                );
            }
        } finally {
            if (mounted) setState(() => isSavingPreference = false);
        }
    }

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
                                                onChanged: isLoadingPreferences || isSavingPreference
                                                    ? null
                                                    : (value) => _updatePreference('backgroundMusic', value),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Sound Effects Switch
                                            SwitchListTile(
                                                title: const Text('Sound Effects'),
                                                value: soundEffectsEnabled,
                                                activeTrackColor: colours.foreground,
                                                activeThumbColor: colours.primaryText,
                                                onChanged: isLoadingPreferences || isSavingPreference
                                                    ? null
                                                    : (value) => _updatePreference('soundEffects', value),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 20),
                                            // Dark Mode Switch
                                            SwitchListTile(
                                                title: const Text('Dark Mode'),
                                                value: darkModeEnabled,
                                                activeTrackColor: colours.foreground,
                                                activeThumbColor: colours.primaryText,
                                                onChanged: isLoadingPreferences || isSavingPreference
                                                    ? null
                                                    : (value) => _updatePreference('darkMode', value),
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
